// Connection trial without a UI: `flutter build <target> -t tool/spike/main.dart`,
// then run both ends with tool/spike/run.mjs.
import 'dart:async';

import 'package:dataghar/data/connect/peer_link.dart';
import 'package:material_ui/material_ui.dart';

import 'io_native.dart' if (dart.library.js_interop) 'io_web.dart' as io;

const chunk = 16 * 1024;
const chunks = 320; // 5 MB
const ackEvery = 16;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const MaterialApp(
      home: Scaffold(body: Center(child: Text('trial'))),
    ),
  );
  try {
    await run().timeout(const Duration(seconds: 40));
  } catch (e) {
    io.log('failed $e');
  }
  await io.finish();
}

Future<void> run() async {
  final link = PeerLink();
  final offering = io.role == 'offer';
  final finished = Completer<void>();
  final watch = Stopwatch();
  var received = 0;
  Completer<void>? ack;

  link.messages.listen((text) async {
    if (offering) {
      if (text == 'ack') ack?.complete();
      if (text == 'done') finished.complete();
    } else if (text.length == chunk) {
      received++;
      if (received % ackEvery == 0) await link.send('ack');
      if (received == chunks) {
        await link.send('done');
        io.log('received $received chunks');
        finished.complete();
      }
    }
  });

  if (offering) {
    final offer = await link.createOffer();
    io.log('code length ${offer.length}');
    await io.publish('offer', offer);
    await link.acceptAnswer(await io.receive('answer'));
  } else {
    final answer = await link.acceptOffer(await io.receive('offer'));
    await io.publish('answer', answer);
  }
  await link.opened;
  io.log('open, confirmation ${link.confirmation}');

  if (offering) {
    final data = 'x' * chunk;
    watch.start();
    for (var i = 1; i <= chunks; i++) {
      if (i % ackEvery == 0) ack = Completer<void>();
      await link.send(data);
      // Wait for the receiver, so that the send buffer cannot overflow.
      if (i % ackEvery == 0) await ack!.future;
    }
    await finished.future;
    io.log('sent 5 MB in ${watch.elapsedMilliseconds} ms');
  } else {
    await finished.future;
  }
  io.log('ok');
  // Let the last message leave before the process ends.
  await Future<void>.delayed(const Duration(seconds: 1));
  await link.close();
}
