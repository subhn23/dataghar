import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:dataghar/data/connect/package.dart';
import 'package:dataghar/data/connect/transfer.dart';
import 'package:dataghar/data/dashboard/dashboard.dart';
import 'package:dataghar/data/data_repository.dart';
import 'package:dataghar/data/db/database.dart';
import 'package:dataghar/data/search/search.dart';
import 'package:dataghar/data/spreadsheet/workbook_parser.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Two connected ends, in memory. Messages arrive asynchronously, as over a
/// network.
class Pipe implements Channel {
  final _in = StreamController<Object>();
  late Pipe other;
  Uint8List Function(Uint8List)? corrupt;

  static (Pipe, Pipe) pair() {
    final a = Pipe(), b = Pipe();
    a.other = b;
    b.other = a;
    return (a, b);
  }

  @override
  Stream<Object> get messages => _in.stream;

  @override
  Future<void> send(Object message) async {
    final sent = message is Uint8List && corrupt != null
        ? corrupt!(message)
        : message;
    if (!other._in.isClosed) other._in.add(sent);
  }

  void close() {
    _in.close();
    other._in.close();
  }
}

// All data here is made up.
const csv = '''
Vehicle Number,Driver
XX01AB 0001,Zebedee
XX01AB 0002,Ottilie
''';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late DataRepository from;
  late DataRepository to;
  late String id;

  setUp(() async {
    from = DataRepository(AppDatabase(NativeDatabase.memory()));
    to = DataRepository(AppDatabase(NativeDatabase.memory()));
    id = await from.importWorkbook(
      parseWorkbook(('fleet.csv', utf8.encode(csv))),
      'fleet',
    );
    final sheet = (await from.sheets(id)).single;
    final driver = (await from.columns(sheet.id)).last;
    final first = (await from.searchIndex(sheet.id)).first.id;
    await from.editRecord(first, {driver.id: 'Quillon'});
    await from.saveView(
      sheet.id,
      'Mine',
      ViewConfig(
        query: 'ottilie',
        queryColumns: [driver.id],
        filters: {
          driver.id: ['OTTILIE'],
        },
      ),
    );
    await from.createDashboard(
      id,
      'Main',
      const DashboardConfig(
        widgets: [
          WidgetSpec(
            title: 'By driver',
            type: WidgetType.bar,
            sheet: 'fleet',
            groupBy: 'Driver',
            filters: {
              'Driver': ['OTTILIE'],
            },
          ),
        ],
      ),
    );
  });
  tearDown(() async {
    await from.db.close();
    await to.db.close();
  });

  Future<List<Object>> contents(DataRepository repo) async => [
    for (final r in await repo.db.select(repo.db.records).get()) r.toJson(),
    for (final c in await repo.db.select(repo.db.changes).get()) c.toJson(),
  ];

  test('a dataset arrives complete', () async {
    final package = Package.decode(await buildPackage(from, id, data: true));
    await addDataset(to, package);
    expect(await contents(to), await contents(from));
    final sheet = (await to.sheets(id)).single;
    final view = (await to.savedViews(sheet.id)).single;
    expect(
      view.configJson,
      (await from.savedViews(sheet.id)).single.configJson,
    );
    expect(
      (await to.dashboards(id)).map((d) => d.name),
      containsAll(['Main', 'Overview']),
    );
    // Later local changes are stamped after the ones received.
    final driver = (await to.columns(sheet.id)).last;
    final first = (await to.searchIndex(sheet.id)).first.id;
    final before = (await to.db.select(to.db.changes).get())
        .map((c) => c.hlc)
        .reduce((a, b) => a.compareTo(b) > 0 ? a : b);
    await to.editRecord(first, {driver.id: 'Later'});
    final newest = (await to.db.select(to.db.changes).get()).last.hlc;
    expect(newest.compareTo(before), greaterThan(0));
  });

  test('an existing dataset is only overwritten on request', () async {
    final package = Package.decode(await buildPackage(from, id, data: true));
    await addDataset(to, package);
    await expectLater(addDataset(to, package), throwsA(anything));
    await addDataset(to, package, replace: true);
    expect(await contents(to), await contents(from));
  });

  test('setup only carries no cell values', () async {
    final bytes = await buildPackage(from, id, data: false);
    final text = utf8.decode(ZLibDecoder().decodeBytes(bytes)).toLowerCase();
    for (final value in ['xx01ab', 'zebedee', 'ottilie', 'quillon']) {
      expect(text, isNot(contains(value)));
    }

    await addConfigs(to, Package.decode(bytes));
    final made = (await to.watchDatasets().first).single;
    expect(made.id, isNot(id));
    final sheet = (await to.sheets(made.id)).single;
    expect(sheet.keyColumnId, (await to.columns(sheet.id)).first.id);
    expect(await to.rowCount(sheet.id), 0);
    expect(await to.savedViews(sheet.id), hasLength(1));
    expect(await to.dashboards(made.id), hasLength(2));

    // Adding the same setup again does not duplicate it.
    await addConfigs(to, Package.decode(bytes), datasetId: made.id);
    expect(await to.savedViews(sheet.id), hasLength(1));
    expect(await to.dashboards(made.id), hasLength(2));
  });

  test('a package cannot write outside its own dataset', () async {
    final other = await to.importWorkbook(
      parseWorkbook(('other.csv', utf8.encode(csv))),
      'other',
    );
    final victim = (await to.sheets(other)).single;
    final package = Package.decode(await buildPackage(from, id, data: true));
    package.list('records').first['sheetId'] = victim.id;
    await expectLater(addDataset(to, package), throwsFormatException);
    expect(await to.rowCount(victim.id), 2);
    expect(await to.watchDatasets().first, hasLength(1));
  });

  test('nonsense is not a package', () {
    expect(
      () => Package.decode(Uint8List.fromList([1, 2, 3])),
      throwsFormatException,
    );
  });

  group('transfer', () {
    final payload = Uint8List.fromList(
      List.generate(2 * 1024 * 1024 + 7, (_) => Random(1).nextInt(256)),
    );

    /// Runs one offer and returns what each side saw last.
    Future<(TransferEvent, TransferEvent)> run({
      bool accept = true,
      Uint8List Function(Uint8List)? corrupt,
    }) async {
      final (a, b) = Pipe.pair();
      a.corrupt = corrupt;
      final sender = Transfer(a), receiver = Transfer(b);
      final received = Completer<TransferEvent>();
      final sent = Completer<TransferEvent>();
      receiver.events.listen((e) async {
        if (e is Offered) {
          accept ? await receiver.accept() : await receiver.decline();
          if (!accept) received.complete(e);
        }
        if (e is Received) {
          await receiver.complete('ok');
          received.complete(e);
        }
        if (e is Failed) received.complete(e);
      });
      sender.events.listen((e) {
        if (e is Finished || e is Failed) sent.complete(e);
      });
      await sender.offer(payload, name: 'x', data: true);
      final result = (await sent.future, await received.future);
      a.close();
      return result;
    }

    test('delivers every byte', () async {
      final (sent, received) = await run();
      expect(sent, isA<Finished>());
      expect((received as Received).payload, payload);
    });

    test('sends nothing when declined', () async {
      final (sent, _) = await run(accept: false);
      expect((sent as Failed).message, contains('declined'));
    });

    test('rejects damaged data', () async {
      final (sent, received) = await run(
        corrupt: (chunk) => Uint8List.fromList(chunk)..[0] ^= 1,
      );
      expect(sent, isA<Failed>());
      expect((received as Failed).message, contains('damaged'));
    });

    test('a dropped connection is reported to both sides', () async {
      final (a, b) = Pipe.pair();
      final sender = Transfer(a), receiver = Transfer(b);
      final sent = sender.events.first;
      final offered = receiver.events.first;
      await sender.offer(payload, name: 'x', data: true);
      await offered;
      a.close();
      expect(await sent, isA<Failed>());
    });
  });
}
