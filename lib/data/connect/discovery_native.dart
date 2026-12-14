import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'discovery.dart';

const canDiscover = true;
const _discoveryPort = 53318;

class DiscoveryService {
  RawDatagramSocket? _socket;
  Timer? _timer;
  final _devices = <String, NearbyDevice>{};
  final _controller = StreamController<List<NearbyDevice>>.broadcast();

  Stream<List<NearbyDevice>> get devices => _controller.stream;

  Future<void> start({required String id, required String url}) async {
    await stop();
    final socket = _socket = await RawDatagramSocket.bind(
      InternetAddress.anyIPv4,
      _discoveryPort,
      reuseAddress: true,
    );
    socket.broadcastEnabled = true;
    final payload = utf8.encode(
      jsonEncode({
        'id': id,
        'name': _deviceName(),
        'url': url,
        'platform': Platform.operatingSystem,
      }),
    );

    socket.listen((event) {
      if (event != RawSocketEvent.read) return;
      final datagram = socket.receive();
      if (datagram == null) return;
      try {
        final json =
            jsonDecode(utf8.decode(datagram.data)) as Map<String, dynamic>;
        final peerId = json['id'] as String?;
        final peerUrl = json['url'] as String?;
        final peerName = json['name'] as String?;
        final platform = json['platform'] as String? ?? 'unknown';
        if (peerId == null ||
            peerId == id ||
            peerUrl == null ||
            peerName == null) {
          return;
        }
        _devices[peerId] = NearbyDevice(
          id: peerId,
          name: peerName,
          url: peerUrl,
          platform: platform,
          lastSeen: DateTime.now(),
        );
        _emit();
      } catch (_) {
        // Ignore malformed packets on the port.
      }
    });

    Future<void> broadcast() async {
      final targets = await _broadcastTargets();
      for (final target in targets) {
        try {
          socket.send(payload, target, _discoveryPort);
        } catch (_) {}
      }
      _prune();
    }

    await broadcast();
    _timer = Timer.periodic(
      const Duration(milliseconds: 1500),
      (_) => broadcast(),
    );
  }

  void _prune() {
    final cutoff = DateTime.now().subtract(const Duration(seconds: 5));
    final before = _devices.length;
    _devices.removeWhere((_, d) => d.lastSeen.isBefore(cutoff));
    if (_devices.length != before) _emit();
  }

  void _emit() {
    if (_controller.isClosed) return;
    final list = _devices.values.toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    _controller.add(list);
  }

  Future<List<InternetAddress>> _broadcastTargets() async {
    final targets = <String>{'255.255.255.255'};
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
      );
      for (final iface in interfaces) {
        for (final addr in iface.addresses) {
          if (addr.isLoopback) continue;
          final parts = addr.address.split('.');
          if (parts.length == 4) {
            targets.add('${parts[0]}.${parts[1]}.${parts[2]}.255');
          }
        }
      }
    } catch (_) {}
    return [for (final t in targets) InternetAddress(t)];
  }

  static String _deviceName() {
    final host = Platform.localHostname.trim();
    if (host.isNotEmpty && host != 'localhost') return host;
    return Platform.isAndroid ? 'Android device' : 'Desktop';
  }

  Future<void> stop() async {
    _timer?.cancel();
    _timer = null;
    _socket?.close();
    _socket = null;
    _devices.clear();
  }
}
