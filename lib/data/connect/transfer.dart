import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Something that carries text (String) and binary (Uint8List) messages.
abstract class Channel {
  /// Ends when the connection does.
  Stream<Object> get messages;
  Future<void> send(Object message);
}

sealed class TransferEvent {
  const TransferEvent();
}

/// The other side wants to send something; answer with [Transfer.accept] or
/// [Transfer.decline].
class Offered extends TransferEvent {
  const Offered(this.name, {required this.data, required this.bytes});
  final String name;
  final bool data;
  final int bytes;
}

class Progress extends TransferEvent {
  const Progress(this.fraction, {required this.sending});
  final double fraction;
  final bool sending;
}

/// Everything arrived intact. Answer with [Transfer.complete] once it is saved,
/// or [Transfer.fail].
class Received extends TransferEvent {
  const Received(this.payload);
  final Uint8List payload;
}

class Finished extends TransferEvent {
  const Finished(this.message);
  final String message;
}

class Failed extends TransferEvent {
  const Failed(this.message);
  final String message;
}

const chunkSize = 16 * 1024;

/// The receiver acknowledges this many chunks at a time, which keeps the
/// sender from filling the connection's buffer.
const _window = 16;
const maxPayload = 200 * 1024 * 1024;

/// One-time copies over a [Channel], one at a time.
class Transfer {
  Transfer(this.channel) {
    channel.messages.listen(_onMessage, onDone: _onClosed);
  }

  final Channel channel;
  final _events = StreamController<TransferEvent>();
  Stream<TransferEvent> get events => _events.stream;

  // Sending
  Uint8List? _outgoing;
  Completer<void>? _ack;

  // Receiving
  Map<String, dynamic>? _incoming;
  BytesBuilder? _buffer;
  int _chunks = 0;

  bool get busy => _outgoing != null || _incoming != null;

  Future<void> offer(
    Uint8List payload, {
    required String name,
    required bool data,
  }) async {
    if (busy) throw StateError('A transfer is already running.');
    if (payload.length > maxPayload) {
      throw StateError('This is too large to send.');
    }
    _outgoing = payload;
    await _say({
      'type': 'offer',
      'name': name,
      'data': data,
      'bytes': payload.length,
      'sha256': sha256.convert(payload).toString(),
    });
  }

  Future<void> accept() async {
    if (_incoming == null) return;
    _buffer = BytesBuilder(copy: false);
    _chunks = 0;
    await _say({'type': 'accept'});
  }

  Future<void> decline() async {
    _incoming = null;
    await _say({'type': 'decline'});
  }

  Future<void> complete(String message) async {
    _incoming = null;
    await _say({'type': 'done', 'text': message});
  }

  Future<void> fail(String message) async {
    _incoming = null;
    _buffer = null;
    await _say({'type': 'error', 'text': message});
  }

  Future<void> _say(Map<String, Object> message) =>
      channel.send(jsonEncode(message));

  void _emit(TransferEvent event) {
    if (!_events.isClosed) _events.add(event);
  }

  Future<void> _onMessage(Object message) async {
    try {
      if (message is Uint8List) return await _onChunk(message);
      final json = jsonDecode(message as String) as Map<String, dynamic>;
      switch (json['type']) {
        case 'offer':
          if (busy) return await _say({'type': 'decline'});
          final bytes = json['bytes'] as int;
          if (bytes <= 0 || bytes > maxPayload) return await decline();
          _incoming = json;
          _emit(
            Offered(
              json['name'] as String,
              data: json['data'] as bool,
              bytes: bytes,
            ),
          );
        case 'accept':
          await _stream();
        case 'ack':
          _release();
        case 'decline':
          _outgoing = null;
          _release();
          _emit(const Failed('The other device declined.'));
        case 'done':
          _outgoing = null;
          _emit(Finished('Sent. ${json['text']}'));
        case 'error':
          _outgoing = null;
          _release();
          _emit(Failed('The other device: ${json['text']}'));
      }
    } catch (e) {
      _outgoing = null;
      _incoming = null;
      _buffer = null;
      _release();
      _emit(Failed('Transfer failed: $e'));
    }
  }

  Future<void> _stream() async {
    final payload = _outgoing;
    if (payload == null) return;
    var sent = 0;
    for (var at = 0; at < payload.length; at += chunkSize) {
      if (_outgoing != payload) return; // Failed or disconnected.
      final end = at + chunkSize < payload.length
          ? at + chunkSize
          : payload.length;
      final wait = ++sent % _window == 0 ? (_ack = Completer<void>()) : null;
      await channel.send(Uint8List.sublistView(payload, at, end));
      if (wait != null) {
        await wait.future;
        _emit(Progress(end / payload.length, sending: true));
      }
    }
  }

  Future<void> _onChunk(Uint8List chunk) async {
    final offer = _incoming;
    final buffer = _buffer;
    if (offer == null || buffer == null) return;
    buffer.add(chunk);
    final total = offer['bytes'] as int;
    if (buffer.length > total) return _reject('More arrived than announced.');
    if (++_chunks % _window == 0) {
      await _say({'type': 'ack'});
      _emit(Progress(buffer.length / total, sending: false));
    }
    if (buffer.length < total) return;
    final payload = buffer.takeBytes();
    _buffer = null;
    if (sha256.convert(payload).toString() != offer['sha256']) {
      return _reject('The data was damaged on the way.');
    }
    _emit(Received(payload));
  }

  /// Refuses what is arriving, and says so on both sides.
  Future<void> _reject(String message) async {
    _emit(Failed(message));
    await fail(message);
  }

  /// Wakes a sender waiting for an acknowledgement.
  void _release() {
    final ack = _ack;
    _ack = null;
    if (ack != null && !ack.isCompleted) ack.complete();
  }

  void _onClosed() {
    if (busy) _emit(const Failed('The connection closed during the transfer.'));
    _outgoing = null;
    _incoming = null;
    _release();
    _events.close();
  }
}
