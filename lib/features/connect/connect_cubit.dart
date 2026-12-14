import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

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
  const factory ConnectState.idle({String? error}) = ConnectIdle;
  const factory ConnectState.joining({String? error}) = ConnectJoining;
  const factory ConnectState.working() = ConnectWorking;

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
  ConnectCubit(this.repository, {PeerLink Function()? createLink})
    : _createLink = createLink ?? PeerLink.new,
      super(const ConnectState.idle());

  final DataRepository repository;
  final PeerLink Function() _createLink;
  PeerLink? _link;
  Transfer? _transfer;
  Package? _package;

  Future<void> start() async {
    emit(const ConnectState.working());
    try {
      final link = _attach();
      final code = await link.createOffer();
      _emit(ConnectState.exchanging(code, needsReply: true));
    } catch (e) {
      _emit(ConnectState.idle(error: _explain(e)));
    }
  }

  void join() => emit(const ConnectState.joining());

  Future<void> submitOffer(String code) async {
    emit(const ConnectState.working());
    try {
      final link = _attach();
      final reply = await link.acceptOffer(code);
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
      final datasets = await repository.watchDatasets().first;
      if (link != _link) return;
      _emit(
        ConnectState.connected(link.confirmation ?? '', datasets: datasets),
      );
    });
    link.closed.then((_) {
      if (link != _link) return;
      // Keep the outcome of a transfer on screen after the other side leaves.
      final current = state;
      _emit(
        ConnectState.lost(
          current is ConnectConnected
              ? switch (current.transfer) {
                  TransferDone(:final message) => message,
                  TransferFailed(:final message) => message,
                  _ => null,
                }
              : null,
        ),
      );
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
    final link = _link;
    _link = null;
    await link?.close();
    return super.close();
  }
}
