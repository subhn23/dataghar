import 'dart:async';
import 'dart:convert';
import 'dart:io';

const canHostSignal = true;

String localDeviceName() {
  final host = Platform.localHostname.trim();
  if (host.isNotEmpty && host != 'localhost') return host;
  return Platform.isAndroid ? 'Android device' : 'Desktop';
}

class LocalSignalServer {
  HttpServer? _server;

  Future<String> start({
    required String pin,
    required Future<String> Function(String offerSdp) onOffer,
    Future<bool> Function(String peerName)? onAuthorize,
  }) async {
    final ip = await _localIp();
    final server = _server = await HttpServer.bind(InternetAddress.anyIPv4, 0);
    server.listen((request) async {
      final response = request.response;
      response.headers
        ..set('Access-Control-Allow-Origin', '*')
        ..set('Access-Control-Allow-Methods', 'POST, OPTIONS')
        ..set('Access-Control-Allow-Headers', 'Content-Type')
        ..set('Access-Control-Allow-Private-Network', 'true')
        ..contentType = ContentType.json;

      if (request.method == 'OPTIONS') {
        response.statusCode = HttpStatus.noContent;
        await response.close();
        return;
      }

      if (request.method != 'POST' || request.uri.path != '/pair') {
        response.statusCode = HttpStatus.notFound;
        await response.close();
        return;
      }

      try {
        final body = await utf8.decoder.bind(request).join();
        final json = jsonDecode(body) as Map<String, dynamic>;
        final providedPin = json['pin'] as String?;
        if (providedPin != null) {
          if (providedPin != pin) {
            response.statusCode = HttpStatus.forbidden;
            response.write(jsonEncode({'error': 'Wrong PIN.'}));
            await response.close();
            return;
          }
        } else if (onAuthorize != null) {
          final peerName = (json['name'] as String?)?.trim();
          final allowed = await onAuthorize(
            peerName != null && peerName.isNotEmpty
                ? peerName
                : 'Another device',
          );
          if (!allowed) {
            response.statusCode = HttpStatus.forbidden;
            response.write(jsonEncode({'error': 'Connection declined.'}));
            await response.close();
            return;
          }
        } else {
          response.statusCode = HttpStatus.forbidden;
          response.write(jsonEncode({'error': 'PIN required.'}));
          await response.close();
          return;
        }
        final answer = await onOffer(json['offer'] as String);
        response.statusCode = HttpStatus.ok;
        response.write(jsonEncode({'answer': answer}));
      } catch (e) {
        response.statusCode = HttpStatus.badRequest;
        response.write(jsonEncode({'error': '$e'}));
      } finally {
        await response.close();
      }
    });
    return 'http://$ip:${server.port}';
  }

  Future<void> close() async {
    await _server?.close(force: true);
    _server = null;
  }

  Future<String> _localIp() async {
    final interfaces = await NetworkInterface.list(
      type: InternetAddressType.IPv4,
    );
    for (final iface in interfaces) {
      for (final addr in iface.addresses) {
        if (!addr.isLoopback) return addr.address;
      }
    }
    return InternetAddress.loopbackIPv4.address;
  }
}

Future<String> sendOfferToSignal(
  String url,
  String? pin,
  String offerSdp, {
  String? name,
}) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 5);
  try {
    final request = await client.postUrl(Uri.parse('$url/pair'));
    request.headers.contentType = ContentType.json;
    request.write(
      jsonEncode({
        'pin': ?pin,
        'name': ?name,
        'offer': offerSdp,
      }),
    );
    final response = await request.close();
    final body = await utf8.decoder.bind(response).join();
    final json = jsonDecode(body) as Map<String, dynamic>;
    if (response.statusCode == HttpStatus.forbidden) {
      throw FormatException(json['error'] as String? ?? 'Wrong PIN.');
    }
    if (response.statusCode != HttpStatus.ok) {
      throw FormatException(
        json['error'] as String? ?? 'Could not pair (${response.statusCode}).',
      );
    }
    return json['answer'] as String;
  } finally {
    client.close();
  }
}
