import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../data/connect/peer_link.dart';

part 'connect_cubit.freezed.dart';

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
  const factory ConnectState.connected(String confirmation, List<String> log) =
      ConnectConnected;
  const factory ConnectState.lost() = ConnectLost;
}

class ConnectCubit extends Cubit<ConnectState> {
  ConnectCubit({PeerLink Function()? createLink})
    : _createLink = createLink ?? PeerLink.new,
      super(const ConnectState.idle());

  final PeerLink Function() _createLink;
  PeerLink? _link;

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

  Future<void> send(String text) async {
    final current = state;
    if (current is! ConnectConnected || text.isEmpty) return;
    await _link!.send(text);
    _emit(current.copyWith(log: [...current.log, 'You: $text']));
  }

  PeerLink _attach() {
    _link?.close();
    final link = _link = _createLink();
    link.opened.then((_) {
      if (link != _link) return;
      _emit(ConnectState.connected(link.confirmation ?? '', const []));
    });
    link.messages.listen((text) {
      final current = state;
      if (link == _link && current is ConnectConnected) {
        _emit(current.copyWith(log: [...current.log, 'Them: $text']));
      }
    });
    link.closed.then((_) {
      if (link == _link) _emit(const ConnectState.lost());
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
