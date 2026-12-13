import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dataghar/data/data_repository.dart';
import 'package:dataghar/data/db/database.dart';
import 'package:dataghar/data/db/encryption.dart';
import 'package:dataghar/data/search/search.dart';
import 'package:dataghar/data/spreadsheet/workbook.dart';
import 'package:dataghar/data/spreadsheet/workbook_parser.dart';
import 'package:dataghar/features/search/edit_page.dart';
import 'package:dataghar/features/search/search_cubit.dart';
import 'package:drift/native.dart';
import 'package:excel_plus/excel_plus.dart' hide Sheet;
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

// All data here is made up.
ParsedWorkbook workbook({String driver = 'Asha'}) {
  final excel = Excel.createExcel();
  void fill(String name, List<List<String>> rows) {
    for (final row in rows) {
      excel[name].appendRow([for (final cell in row) TextCellValue(cell)]);
    }
  }

  fill('Sheet1', [
    ['Vehicle Number', 'Driver', 'Firm'],
    ['XX01AB 0001', driver, 'North Co'],
    ['XX01AB 0002', 'Ravi', 'North Co'],
    ['XX01AB 0003', 'Meena', 'South Co'],
  ]);
  fill('Depots', [
    ['Vehicle Number', 'Depot'],
    ['XX01AB0001', 'Hill'],
    ['XX01AB0003', 'Lake'],
  ]);
  return parseWorkbook(('fleet.xlsx', Uint8List.fromList(excel.encode()!)));
}

void main() {
  late AppDatabase db;
  late DataRepository repository;
  late String datasetId;
  late List<Sheet> sheets;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repository = DataRepository(db);
    datasetId = await repository.importWorkbook(workbook(), 'fleet');
    sheets = await repository.sheets(datasetId);
  });
  tearDown(() => db.close());

  Future<SearchCubit> open() async {
    final cubit = SearchCubit(repository, sheets.first);
    if (cubit.state == null) await cubit.stream.first;
    addTearDown(cubit.close);
    return cubit;
  }

  Future<String> columnId(int sheet, String name) async =>
      (await repository.columns(sheets[sheet].id))
          .firstWhere((c) => c.name == name)
          .id;

  List<Object?> drivers(SearchCubit cubit) => [
    for (final row in cubit.state!.rows) row.cells[1],
  ];

  test('a code is found whatever its spacing', () async {
    final cubit = await open();
    await cubit.setQuery('xx01ab0002');
    expect(drivers(cubit), ['Ravi']);
  });

  test('query limited to chosen columns, combined with filters', () async {
    final cubit = await open();
    final driver = await columnId(0, 'Driver');
    final firm = await columnId(0, 'Firm');
    await cubit.apply(const ViewConfig(query: 'north'));
    expect(cubit.state!.matched, 2);
    await cubit.apply(ViewConfig(query: 'north', queryColumns: [driver]));
    expect(cubit.state!.matched, 0);
    await cubit.apply(
      ViewConfig(
        filters: {
          firm: ['NORTH CO'],
          driver: ['RAVI', 'MEENA'],
        },
      ),
    );
    expect(drivers(cubit), ['Ravi']);
  });

  test('a linked sheet is shown and searched by key', () async {
    final cubit = await open();
    await cubit.apply(ViewConfig(linkedSheetId: sheets.last.id, query: 'lake'));
    expect(drivers(cubit), ['Meena']);
    expect(cubit.state!.rows.single.cells.last, 'Lake');
    expect(cubit.state!.columns.last.label, 'Depots · Depot');
  });

  test('a saved view restores the search', () async {
    final cubit = await open();
    final firm = await columnId(0, 'Firm');
    await cubit.apply(
      ViewConfig(
        filters: {
          firm: ['SOUTH CO'],
        },
      ),
    );
    await cubit.saveView('South');
    await cubit.apply(const ViewConfig());
    await cubit.openView(cubit.state!.views.single);
    expect(drivers(cubit), ['Meena']);
  });

  test('an edit is saved, logged and searchable', () async {
    final cubit = await open();
    final id = cubit.state!.rows.first.recordId;
    await repository.editRecord(id, {await columnId(0, 'Driver'): 'Kiran'});
    await cubit.refresh();
    await cubit.setQuery('kiran');
    expect(drivers(cubit), ['Kiran']);
    final log = (await db.select(db.changes).get()).where((c) => c.fromEdit);
    expect(log.single.oldValue, jsonEncode('Asha'));
  });

  test('the key column cannot be edited', () async {
    final cubit = await open();
    expect(
      repository.editRecord(cubit.state!.rows.first.recordId, {
        await columnId(0, 'Vehicle Number'): 'XX',
      }),
      throwsArgumentError,
    );
  });

  test('re-import keeps an edit unless the file value is chosen', () async {
    final cubit = await open();
    final driver = await columnId(0, 'Driver');
    final id = cubit.state!.rows.first.recordId;
    await repository.editRecord(id, {driver: 'Kiran'});
    final newer = workbook(driver: 'Noor');

    final conflicts = await repository.findConflicts(datasetId, newer);
    expect([conflicts.single.mine, conflicts.single.theirs], ['Kiran', 'Noor']);
    Future<Object?> stored() async =>
        (await repository.valuesOf([id]))[id]![driver];
    expect(await stored(), 'Kiran', reason: 'looking must not change anything');

    await repository.updateDataset(datasetId, newer);
    expect(await stored(), 'Kiran');
    await repository.updateDataset(
      datasetId,
      newer,
      useFile: {conflicts.single.id},
    );
    expect(await stored(), 'Noor');
    // The cell now comes from the file, so later files update it freely.
    expect(await repository.findConflicts(datasetId, workbook()), isEmpty);
  });

  test('typed values must fit the column kind', () {
    expect(parseInput('12.5', ColumnKind.number), 12.5);
    expect(parseInput(' ', ColumnKind.number), isNull);
    expect(parseInput('2026-02-28', ColumnKind.date), '2026-02-28');
    for (final (text, kind) in [
      ('twelve', ColumnKind.number),
      ('2026-02-31', ColumnKind.date),
      ('maybe', ColumnKind.boolean),
    ]) {
      expect(() => parseInput(text, kind), throwsFormatException);
    }
  });

  group('encryption', () {
    late Directory directory;
    setUp(() => directory = Directory.systemTemp.createTempSync('dataghar'));
    tearDown(() => directory.deleteSync(recursive: true));

    test('an earlier plaintext database is encrypted with its data', () async {
      final file = File('${directory.path}/a.sqlite');
      // The M1 layout: schema 1, without what version 2 added.
      final old = AppDatabase(NativeDatabase(file));
      await DataRepository(old).importWorkbook(workbook(), 'kept');
      await old.customStatement('DROP TABLE saved_views');
      await old.customStatement('DROP TABLE dashboards');
      await old.customStatement('ALTER TABLE changes DROP COLUMN from_edit');
      await old.customStatement('PRAGMA user_version = 1');
      await old.close();
      expect(isPlaintextDatabase(file), isTrue);

      final key = newDatabaseKey();
      encryptDatabaseFile(file, key);
      expect(isPlaintextDatabase(file), isFalse);
      expect(
        String.fromCharCodes(file.readAsBytesSync()),
        isNot(contains('North Co')),
      );

      final upgraded = AppDatabase(
        NativeDatabase(file, setup: unlockWith(key)),
      );
      final names = await upgraded.select(upgraded.datasets).get();
      expect(names.single.name, 'kept');
      expect(await upgraded.select(upgraded.savedViews).get(), isEmpty);
      expect(await upgraded.select(upgraded.changes).get(), isNotEmpty);
      await upgraded.close();

      final wrong = sqlite3.open(file.path);
      expect(
        () => unlockWith(newDatabaseKey())(wrong),
        throwsA(isA<SqliteException>()),
      );
      wrong.close();
    });
  });
}
