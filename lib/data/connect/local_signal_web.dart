import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

const canHostSignal = false;

String localDeviceName() => 'Web browser';

class LocalSignalServer {
  Future<String> start({
    required String pin,
    required Future<String> Function(String offerSdp) onOffer,
    Future<bool> Function(String peerName)? onAuthorize,
  }) {
    throw UnsupportedError('Browsers cannot host a local pairing server.');
  }

  Future<void> close() async {}
}

Future<String> sendOfferToSignal(
  String url,
  String? pin,
  String offerSdp, {
  String? name,
}) async {
  final headers = web.Headers();
  headers.append('Content-Type', 'application/json');
  final response = await web.window
      .fetch(
        '$url/pair'.toJS,
        web.RequestInit(
          method: 'POST',
          headers: headers,
          body: jsonEncode({
            'pin': ?pin,
            'name': ?name,
            'offer': offerSdp,
          }).toJS,
        ),
      )
      .toDart;
  final text = (await response.text().toDart).toDart;
  final json = jsonDecode(text) as Map<String, dynamic>;
  if (response.status == 403) {
    throw FormatException(json['error'] as String? ?? 'Wrong PIN.');
  }
  if (!response.ok) {
    throw FormatException(
      json['error'] as String? ?? 'Could not pair (${response.status}).',
    );
  }
  return json['answer'] as String;
}
