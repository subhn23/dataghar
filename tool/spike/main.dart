// Sends a dataset between two builds over a real connection:
// `flutter build <target> -t tool/spike/main.dart`, then tool/spike/run.mjs.
import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:dataghar/data/connect/package.dart';
import 'package:dataghar/data/connect/peer_link.dart';
import 'package:dataghar/data/connect/transfer.dart';
import 'package:dataghar/data/data_repository.dart';
import 'package:dataghar/data/spreadsheet/workbook_parser.dart';
import 'package:material_ui/material_ui.dart';

import 'io_native.dart' if (dart.library.js_interop) 'io_web.dart' as io;

const rows = 20000;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const MaterialApp(
      home: Scaffold(body: Center(child: Text('trial'))),
    ),
  );
  try {
    await run().timeout(const Duration(seconds: 90));
  } catch (e) {
    io.log('failed $e');
  }
  await io.finish();
}

/// Made-up rows, random enough that they do not compress to nothing.
String sample() {
  final random = Random(7);
  String word() => List.generate(
    12,
    (_) => String.fromCharCode(97 + random.nextInt(26)),
  ).join();
  return [
    'Vehicle Number,Driver,Note',
    for (var i = 0; i < rows; i++) 'XX${100000 + i},${word()},${word()}',
  ].join('\n');
}

Future<void> run() async {
  final repository = DataRepository(await io.openDatabase());
  final link = PeerLink();
  final transfer = Transfer(link);
  final offering = io.role == 'offer';
  final finished = Completer<void>();
  final watch = Stopwatch();

  transfer.events.listen((event) async {
    switch (event) {
      case Offered(:final bytes):
        io.log('offered $bytes bytes');
        watch.start();
        await transfer.accept();
      case Received(:final payload):
        final package = Package.decode(payload);
        await addDataset(repository, package);
        final sheet = (await repository.sheets(package.dataset.id)).single;
        final count = await repository.rowCount(sheet.id);
        io.log('saved $count rows in ${watch.elapsedMilliseconds} ms');
        await transfer.complete('$count rows');
        if (count == rows) finished.complete();
      case Finished(:final message):
        io.log('$message (${watch.elapsedMilliseconds} ms)');
        finished.complete();
      case Failed(:final message):
        finished.completeError(message);
      case Progress():
        break;
    }
  });

  if (offering) {
    final offer = await link.createOffer();
    io.log('code length ${offer.length}');
    await io.publish('offer', offer);
    await link.acceptAnswer(await io.receive('answer'));
  } else {
    final answer = await link.acceptOffer(await io.receive('offer'));
    io.log('reply length ${answer.length}');
    await io.publish('answer', answer);
  }
  await link.opened;
  io.log('open, confirmation ${link.confirmation}');

  if (offering) {
    final id = await repository.importWorkbook(
      parseWorkbook(('trial.csv', utf8.encode(sample()))),
      'trial',
    );
    final payload = await buildPackage(repository, id, data: true);
    watch.start();
    await transfer.offer(payload, name: 'trial', data: true);
  }
  await finished.future;
  io.log('ok');
  // Let the last message leave before the process ends.
  await Future<void>.delayed(const Duration(seconds: 1));
  await link.close();
}
