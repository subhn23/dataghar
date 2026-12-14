export 'discovery_stub.dart' if (dart.library.io) 'discovery_native.dart';

class NearbyDevice {
  const NearbyDevice({
    required this.id,
    required this.name,
    required this.url,
    required this.platform,
    required this.lastSeen,
  });

  final String id;
  final String name;
  final String url;
  final String platform;
  final DateTime lastSeen;
}
