import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';

/// The text two devices exchange by hand to find each other: a WebRTC session
/// description, compressed so it is practical to copy or show as a QR code.
const _prefix = 'DG1:';

String encodeSignal(String type, String sdp) {
  final json = utf8.encode(jsonEncode({'t': type, 's': sdp}));
  return _prefix + base64Url.encode(ZLibEncoder().encodeBytes(json));
}

/// Returns (type, sdp). Throws [FormatException] for anything else.
(String, String) decodeSignal(String code) {
  // Chat apps and terminals like to wrap long lines.
  final text = code.replaceAll(RegExp(r'\s'), '');
  if (RegExp(r'^\d{6}$').hasMatch(text)) {
    throw const FormatException(
      'That is the 6-digit security number. Scan or paste the DG1: code '
      'from the other device instead.',
    );
  }
  if (!text.startsWith(_prefix) || text.length > 20000) {
    throw const FormatException('This is not a DataGhar code.');
  }
  try {
    final bytes = base64Url.decode(text.substring(_prefix.length));
    final json = jsonDecode(utf8.decode(ZLibDecoder().decodeBytes(bytes)));
    return (json['t'] as String, json['s'] as String);
  } catch (_) {
    throw const FormatException('The code is incomplete or damaged.');
  }
}

/// Six digits derived from both devices' certificates. Both screens show the
/// same number unless something sits between the two devices.
String confirmationCode(String sdpA, String sdpB) {
  String fingerprint(String sdp) =>
      RegExp(r'a=fingerprint:(\S+ [0-9A-Fa-f:]+)')
          .firstMatch(sdp)
          ?.group(1)
          ?.toUpperCase() ??
      (throw const FormatException('The code has no certificate.'));
  final both = [fingerprint(sdpA), fingerprint(sdpB)]..sort();
  final hash = sha256.convert(utf8.encode(both.join('|'))).bytes;
  final number = hash.take(4).fold(0, (n, byte) => n * 256 + byte);
  return (number % 1000000).toString().padLeft(6, '0');
}
