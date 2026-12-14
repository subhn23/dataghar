import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../core/ids.dart';
import '../../data/connect/discovery.dart';
import '../../data/connect/local_signal.dart';
import '../../data/connect/package.dart';
import '../../data/connect/peer_link.dart';
import '../../data/connect/transfer.dart';
import '../../data/data_repository.dart';
import '../../data/db/database.dart';

part 'connect_cubit.freezed.dart';

@freezed
sealed class TransferStatus with _$TransferStatus {
  const factory TransferStatus.idle() = TransferIdle;
  const factory TransferStatus.working(String label, [double? fraction]) =
      TransferWorking;
  const factory TransferStatus.incoming(Offered offer) = TransferIncoming;

  /// The incoming dataset is already on this device.
  const factory TransferStatus.replace(String name) = TransferReplace;

  /// Which dataset the incoming views and dashboards are for.
  const factory TransferStatus.target(String name) = TransferTarget;
  const factory TransferStatus.done(String message) = TransferDone;
  const factory TransferStatus.failed(String message) = TransferFailed;
}

@freezed
sealed class ConnectState with _$ConnectState {
  const factory ConnectState.idle({
    String? error,
    @Default(<NearbyDevice>[]) List<NearbyDevice> nearby,
  }) = ConnectIdle;
  const factory ConnectState.incomingPair(String peerName) = ConnectIncomingPair;
  const factory ConnectState.joining({String? error}) = ConnectJoining;
  const factory ConnectState.working() = ConnectWorking;

  const factory ConnectState.hosting(String code, String pin) = ConnectHosting;
  const factory ConnectState.pinRequired(String url, {String? error}) =
      ConnectPinRequired;

  /// [code] is to be taken to the other device. [needsReply] on the side that
  /// started, which then needs the other device's code.
  const factory ConnectState.exchanging(
    String code, {
    required bool needsReply,
    String? confirmation,
    String? error,
  }) = ConnectExchanging;

  /// Nothing can be sent or accepted until the user says the numbers match.
  const factory ConnectState.connected(
    String confirmation, {
    required List<Dataset> datasets,
    @Default(false) bool verified,
    @Default(TransferStatus.idle()) TransferStatus transfer,
  }) = ConnectConnected;
  const factory ConnectState.lost(String? message) = ConnectLost;
}

class ConnectCubit extends Cubit<ConnectState> {
  ConnectCubit(
    this.repository, {
    PeerLink Function()? createLink,
    bool? useLocalSignal,
    Future<String> Function(
      String url,
      String? pin,
      String offerSdp, {
      String? name,
    })?
    sendOffer,
  }) : _createLink = createLink ?? PeerLink.new,
       _useLocalSignal = useLocalSignal ?? (createLink == null && canHostSignal),
       _sendOffer = sendOffer ?? sendOfferToSignal,
       super(const ConnectState.idle()) {
    if (_useLocalSignal) {
      _startDiscovery();
    }
  }

  final DataRepository repository;
  final PeerLink Function() _createLink;
  final bool _useLocalSignal;
  final Future<String> Function(
    String url,
    String? pin,
    String offerSdp, {
    String? name,
  })
  _sendOffer;
  PeerLink? _link;
  Transfer? _transfer;
  Package? _package;
  LocalSignalServer? _server;
  DiscoveryService? _discovery;
  StreamSubscription<List<NearbyDevice>>? _nearbySub;
  List<NearbyDevice> _nearby = const [];
  String? _hostingUrl;
  String? _hostingPin;
  Completer<bool>? _pendingAuth;
  bool _autoVerified = false;

  Future<void> _startDiscovery() async {
    try {
      await _server?.close();
      await _discovery?.stop();
      final server = _server = LocalSignalServer();
      final pin = _hostingPin = Random.secure()
          .nextInt(10000)
          .toString()
          .padLeft(4, '0');
      final url = _hostingUrl = await server.start(
        pin: pin,
        onAuthorize: _authorizePeer,
        onOffer: (offerSdp) async {
          _autoVerified = true;
          final link = _attach();
          return link.acceptOfferSdp(offerSdp);
        },
      );
      if (canDiscover) {
        final discovery = _discovery = DiscoveryService();
        _nearbySub = discovery.devices.listen((devices) {
          _nearby = devices;
          final current = state;
          if (current is ConnectIdle) {
            _emit(current.copyWith(nearby: devices));
          }
        });
        await discovery.start(id: newId(), url: url);
      }
    } catch (_) {
      // Discovery is best-effort; manual QR pairing still works.
    }
  }

  Future<bool> _authorizePeer(String peerName) {
    _pendingAuth?.complete(false);
    final auth = _pendingAuth = Completer<bool>();
    _emit(ConnectState.incomingPair(peerName));
    return auth.future.timeout(
      const Duration(seconds: 30),
      onTimeout: () {
        if (!auth.isCompleted) auth.complete(false);
        if (state is ConnectIncomingPair) {
          _emit(ConnectState.idle(nearby: _nearby));
        }
        return false;
      },
    );
  }

  void answerPair(bool accept) {
    final auth = _pendingAuth;
    _pendingAuth = null;
    if (auth != null && !auth.isCompleted) auth.complete(accept);
    if (accept) {
      _emit(const ConnectState.working());
    } else {
      _emit(ConnectState.idle(nearby: _nearby));
    }
  }

  Future<void> connectTo(NearbyDevice device) async {
    emit(const ConnectState.working());
    try {
      _autoVerified = true;
      final link = _attach();
      final offerSdp = await link.createOfferSdp();
      final answerSdp = await _sendOffer(
        device.url,
        null,
        offerSdp,
        name: localDeviceName(),
      );
      await link.acceptAnswerSdp(answerSdp);
    } catch (e) {
      _emit(ConnectState.idle(error: _explain(e), nearby: _nearby));
    }
  }

  Future<void> start() async {
    emit(const ConnectState.working());
    try {
      if (_useLocalSignal) {
        if (_hostingUrl == null || _hostingPin == null) {
          await _startDiscovery();
        }
        if (_hostingUrl != null && _hostingPin != null) {
          _emit(ConnectState.hosting('DG2:$_hostingUrl', _hostingPin!));
          return;
        }
      }
      _autoVerified = false;
      final link = _attach();
      final code = await link.createOffer();
      _emit(ConnectState.exchanging(code, needsReply: true));
    } catch (e) {
      _emit(ConnectState.idle(error: _explain(e), nearby: _nearby));
    }
  }

  void join() => emit(const ConnectState.joining());

  Future<void> submitOffer(String code) async {
    final trimmed = code.trim();
    if (trimmed.startsWith('DG2:')) {
      _emit(ConnectState.pinRequired(trimmed.substring(4)));
      return;
    }
    emit(const ConnectState.working());
    try {
      _autoVerified = false;
      final link = _attach();
      final reply = await link.acceptOffer(trimmed);
      // The channel can open before this line on a fast network.
      if (state is! ConnectConnected) {
        _emit(
          ConnectState.exchanging(
            reply,
            needsReply: false,
            confirmation: link.confirmation,
          ),
        );
      }
    } catch (e) {
      _emit(ConnectState.joining(error: _explain(e)));
    }
  }

  Future<void> submitPin(String pin) async {
    final current = state;
    if (current is! ConnectPinRequired) return;
    emit(const ConnectState.working());
    try {
      _autoVerified = true;
      final link = _attach();
      final offerSdp = await link.createOfferSdp();
      final answerSdp = await _sendOffer(current.url, pin.trim(), offerSdp);
      await link.acceptAnswerSdp(answerSdp);
    } catch (e) {
      _emit(ConnectState.pinRequired(current.url, error: _explain(e)));
    }
  }

  Future<void> submitReply(String code) async {
    final current = state;
    if (current is! ConnectExchanging) return;
    try {
      await _link!.acceptAnswer(code);
    } catch (e) {
      _emit(current.copyWith(error: _explain(e)));
    }
  }

  void verify(bool matches) {
    final current = state;
    if (current is ConnectConnected) {
      _emit(current.copyWith(verified: matches));
    }
  }

  Future<void> send(Dataset dataset, {required bool data}) async {
    final current = state;
    if (current is! ConnectConnected || !current.verified) return;
    _status(const TransferStatus.working('Preparing…'));
    try {
      final payload = await buildPackage(repository, dataset.id, data: data);
      _status(const TransferStatus.working('Waiting for the other device…'));
      await _transfer!.offer(payload, name: dataset.name, data: data);
    } catch (e) {
      _status(TransferStatus.failed(_explain(e)));
    }
  }

  Future<void> answerOffer(bool accept) async {
    final current = state;
    if (current is! ConnectConnected) return;
    if (accept && current.verified) {
      _status(const TransferStatus.working('Receiving…'));
      await _transfer!.accept();
    } else if (!accept) {
      await _transfer!.decline();
      _status(const TransferStatus.idle());
    }
  }

  Future<void> replaceExisting(bool replace) async {
    if (!replace) {
      await _transfer!.fail('the dataset was not replaced.');
      _status(const TransferStatus.idle());
      return;
    }
    await _save(() => addDataset(repository, _package!, replace: true));
  }

  /// [datasetId] null makes an empty dataset.
  Future<void> addTo(String? datasetId) =>
      _save(() => addConfigs(repository, _package!, datasetId: datasetId));

  Future<void> _received(Uint8List payload) async {
    try {
      final package = _package = Package.decode(payload);
      final dataset = package.dataset;
      if (!package.data) {
        _status(TransferStatus.target(dataset.name));
      } else if ((await repository.watchDatasets().first).any(
        (d) => d.id == dataset.id,
      )) {
        _status(TransferStatus.replace(dataset.name));
      } else {
        await _save(() => addDataset(repository, package));
      }
    } catch (e) {
      await _transfer!.fail(_explain(e));
      _status(TransferStatus.failed(_explain(e)));
    }
  }

  Future<void> _save(Future<String> Function() save) async {
    _status(const TransferStatus.working('Saving…'));
    final String summary;
    try {
      summary = await save();
    } catch (e) {
      await _transfer!.fail('could not save it.');
      _status(TransferStatus.failed('Could not save: ${_explain(e)}'));
      return;
    }
    _package = null;
    await _transfer!.complete('Saved $summary.');
    final datasets = await repository.watchDatasets().first;
    final current = state;
    if (current is ConnectConnected) {
      _emit(
        current.copyWith(
          datasets: datasets,
          transfer: TransferStatus.done('Received $summary.'),
        ),
      );
    }
  }

  void _status(TransferStatus status) {
    final current = state;
    if (current is ConnectConnected) {
      _emit(current.copyWith(transfer: status));
    }
  }

  void _onTransfer(TransferEvent event) {
    switch (event) {
      case Offered():
        _status(TransferStatus.incoming(event));
      case Progress(:final fraction, :final sending):
        _status(
          TransferStatus.working(sending ? 'Sending…' : 'Receiving…', fraction),
        );
      case Received(:final payload):
        _received(payload);
      case Finished(:final message):
        _status(TransferStatus.done(message));
      case Failed(:final message):
        _status(TransferStatus.failed(message));
    }
  }

  PeerLink _attach() {
    _link?.close();
    final link = _link = _createLink();
    final transfer = _transfer = Transfer(link);
    transfer.events.listen((event) {
      if (link == _link) _onTransfer(event);
    });
    link.opened.then((_) async {
      await _nearbySub?.cancel();
      _nearbySub = null;
      await _discovery?.stop();
      _discovery = null;
      await _server?.close();
      _server = null;
      _hostingUrl = null;
      _hostingPin = null;
      final datasets = await repository.watchDatasets().first;
      if (link != _link) return;
      _emit(
        ConnectState.connected(
          link.confirmation ?? '',
          datasets: datasets,
          verified: _autoVerified,
        ),
      );
    });
    link.closed.then((_) {
      if (link != _link) return;
      // Keep the outcome of a transfer on screen after the other side leaves.
      final current = state;
      final transferMessage = current is ConnectConnected
          ? switch (current.transfer) {
              TransferDone(:final message) => message,
              TransferFailed(:final message) => message,
              _ => null,
            }
          : null;
      _emit(ConnectState.lost(transferMessage ?? link.failureReason));
    });
    return link;
  }

  String _explain(Object error) =>
      error is FormatException ? error.message : '$error';

  void _emit(ConnectState next) {
    if (!isClosed) emit(next);
  }

  @override
  Future<void> close() async {
    _pendingAuth?.complete(false);
    await _nearbySub?.cancel();
    await _discovery?.stop();
    await _server?.close();
    _server = null;
    final link = _link;
    _link = null;
    await link?.close();
    return super.close();
  }
}
