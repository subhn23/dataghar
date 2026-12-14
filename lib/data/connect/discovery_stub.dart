import 'dart:async';

import 'discovery.dart';

const canDiscover = false;

class DiscoveryService {
  Stream<List<NearbyDevice>> get devices => const Stream.empty();

  Future<void> start({required String id, required String url}) async {}

  Future<void> stop() async {}
}
