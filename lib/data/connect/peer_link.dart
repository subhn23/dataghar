import 'dart:async';

import 'package:flutter_webrtc/flutter_webrtc.dart';

import 'signal_code.dart';

/// A direct, encrypted channel to one other device on the same network.
///
/// One side calls [createOffer] and later [acceptAnswer]; the other calls
/// [acceptOffer]. The codes travel by hand, so no server is involved.
class PeerLink {
  RTCPeerConnection? _connection;
  RTCDataChannel? _channel;
  final _open = Completer<void>();
  final _messages = StreamController<String>();
  final _closed = Completer<void>();

  /// Completes when messages can be sent.
  Future<void> get opened => _open.future;

  /// Completes when the other side goes away.
  Future<void> get closed => _closed.future;
  Stream<String> get messages => _messages.stream;

  /// Set once both codes are known.
  String? confirmation;
  String? _offerSdp;

  Future<String> createOffer() async {
    final connection = await _connect();
    _use(await connection.createDataChannel('data', RTCDataChannelInit()));
    await connection.setLocalDescription(await connection.createOffer());
    _offerSdp = await _gathered(connection);
    return encodeSignal('offer', _offerSdp!);
  }

  Future<String> acceptOffer(String code) async {
    final (type, sdp) = decodeSignal(code);
    if (type != 'offer') {
      throw const FormatException('This is a reply code, not a first code.');
    }
    final connection = await _connect();
    connection.onDataChannel = _use;
    await connection.setRemoteDescription(RTCSessionDescription(sdp, type));
    await connection.setLocalDescription(await connection.createAnswer());
    final answer = await _gathered(connection);
    confirmation = confirmationCode(sdp, answer);
    return encodeSignal('answer', answer);
  }

  Future<void> acceptAnswer(String code) async {
    final (type, sdp) = decodeSignal(code);
    if (type != 'answer' || _offerSdp == null) {
      throw const FormatException('Paste the reply from the other device.');
    }
    confirmation = confirmationCode(_offerSdp!, sdp);
    await _connection!.setRemoteDescription(RTCSessionDescription(sdp, type));
  }

  Future<void> send(String text) => _channel!.send(RTCDataChannelMessage(text));

  Future<void> close() async {
    await _channel?.close();
    await _connection?.close();
    _lost();
  }

  Future<RTCPeerConnection> _connect() async {
    // No STUN or TURN servers: only addresses on the local network are used.
    final connection = await createPeerConnection({'iceServers': <Object>[]});
    connection.onConnectionState = (state) {
      if (state == RTCPeerConnectionState.RTCPeerConnectionStateFailed ||
          state == RTCPeerConnectionState.RTCPeerConnectionStateClosed) {
        _lost();
      }
    };
    return _connection = connection;
  }

  void _use(RTCDataChannel channel) {
    _channel = channel;
    channel.onMessage = (message) {
      if (!_messages.isClosed) _messages.add(message.text);
    };
    void check(RTCDataChannelState state) {
      if (state == RTCDataChannelState.RTCDataChannelOpen &&
          !_open.isCompleted) {
        _open.complete();
      }
      if (state == RTCDataChannelState.RTCDataChannelClosed) _lost();
    }

    channel.onDataChannelState = check;
    // It can already be open when it reaches us.
    if (channel.state case final state?) check(state);
  }

  void _lost() {
    if (!_closed.isCompleted) _closed.complete();
    if (!_messages.isClosed) _messages.close();
  }

  /// The local description once all network addresses are in it, so that one
  /// code is enough.
  Future<String> _gathered(RTCPeerConnection connection) async {
    final done = Completer<void>();
    void check(RTCIceGatheringState? state) {
      if (state == RTCIceGatheringState.RTCIceGatheringStateComplete &&
          !done.isCompleted) {
        done.complete();
      }
    }

    connection.onIceGatheringState = check;
    check(await connection.getIceGatheringState());
    // Some platforms never report completion; take what there is.
    await done.future.timeout(const Duration(seconds: 3), onTimeout: () {});
    return (await connection.getLocalDescription())!.sdp!;
  }
}
