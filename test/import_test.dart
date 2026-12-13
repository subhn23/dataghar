import 'dart:convert';

import 'package:dataghar/core/normalize.dart';
import 'package:dataghar/data/data_repository.dart';
import 'package:dataghar/data/db/database.dart';
import 'package:dataghar/data/spreadsheet/workbook.dart';
import 'package:dataghar/data/spreadsheet/workbook_parser.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:excel_plus/excel_plus.dart';
import 'package:flutter_test/flutter_test.dart';

// All data here is made up.
ParsedWorkbook csv(String text) =>
    parseWorkbook(('fleet.csv', Uint8List.fromList(utf8.encode(text))));

const original = '''
SL NO,Vehicle Number,Driver
1,"XX01AB 0001 ",Asha
2,XX01AB 0002,Ravi
3,XX01AB 0003,Meena
''';

void main() {
  late AppDatabase db;
  late DataRepository repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = DataRepository(db);
  });
  tearDown(() => db.close());

  group('parsing', () {
    test('keeps original values and detects kinds and key', () {
      final sheet = csv(original).sheets.single;
      expect(sheet.columns.map((c) => c.kind), [
        ColumnKind.number,
        ColumnKind.code,
        ColumnKind.text,
      ]);
      expect(sheet.keyColumn, 1);
      expect(sheet.rows.first[1], 'XX01AB 0001 ');
      expect(normalize(sheet.rows.first[1], ColumnKind.code), 'XX01AB0001');
    });

    test('names blank and repeated headers, skips empty rows and columns', () {
      final sheet = csv('Name,,Name,\nA,b,c,\n,,,\nD,e,f,\n').sheets.single;
      expect(sheet.columns.map((c) => c.name), [
        'Name',
        'Column 2',
        'Name (2)',
      ]);
      expect(sheet.rows, hasLength(2));
    });

    test('keeps leading zeros as text', () {
      final sheet = csv('Code\n007\n010\n').sheets.single;
      expect(sheet.columns.single.kind, ColumnKind.text);
      expect(sheet.rows.first.single, '007');
    });

    test('reads every sheet of an xlsx file', () {
      final excel = Excel.createExcel();
      for (final name in ['Sheet1', 'Second']) {
        excel[name]
          ..appendRow([TextCellValue('Id'), TextCellValue('Seen')])
          ..appendRow([
            IntCellValue(1),
            DateCellValue(year: 2026, month: 3, day: 9),
          ]);
      }
      final workbook = parseWorkbook((
        'two.xlsx',
        Uint8List.fromList(excel.encode()!),
      ));
      expect(workbook.sheets.map((s) => s.name), ['Sheet1', 'Second']);
      expect(workbook.sheets.last.rows.single, [1, '2026-03-09']);
      expect(workbook.sheets.last.columns.last.kind, ColumnKind.date);
    });

    test('rejects unsupported and oversized files', () {
      expect(
        () => parseWorkbook(('a.ods', Uint8List(1))),
        throwsA(isA<WorkbookException>()),
      );
      expect(
        () => parseWorkbook(('a.csv', Uint8List(maxFileBytes + 1))),
        throwsA(isA<WorkbookException>()),
      );
    });
  });

  group('storage', () {
    test('import stores rows and logs one insert per row', () async {
      final id = await repository.importWorkbook(csv(original), 'fleet');
      final sheet = (await repository.sheets(id)).single;
      expect(await repository.rowCount(sheet.id), 3);
      final changes = await db.select(db.changes).get();
      expect(changes, hasLength(3));
      expect(changes.every((c) => c.op == ChangeOp.insert), isTrue);
    });

    test(
      'update matches by key, logs cell changes, keeps missing rows',
      () async {
        final id = await repository.importWorkbook(csv(original), 'fleet');
        final summary = await repository.updateDataset(
          id,
          csv('''
SL NO,Vehicle Number,Driver,Depot
1,XX01AB0001,Asha,North
2,XX01AB 0002,Kiran,
9,XX01AB 0009,Noor,South
'''),
        );
        expect(summary.added, 1);
        // Row 1: spacing of the number and a new depot. Row 2: the driver.
        expect(summary.changedCells, 3);
        expect(summary.notInFile, 1);
        final sheet = (await repository.sheets(id)).single;
        expect(await repository.rowCount(sheet.id), 4);
        expect(await repository.columns(sheet.id), hasLength(4));
        final updates = await (db.select(
          db.changes,
        )..where((c) => c.op.equalsValue(ChangeOp.update))).get();
        expect(updates.map((c) => c.newValue), contains('"Kiran"'));
      },
    );

    test('updating with the same file changes nothing', () async {
      final id = await repository.importWorkbook(csv(original), 'fleet');
      final summary = await repository.updateDataset(id, csv(original));
      expect([summary.added, summary.changedCells], [0, 0]);
    });

    test('later changes get later clock stamps', () async {
      final id = await repository.importWorkbook(csv(original), 'fleet');
      await repository.updateDataset(
        id,
        csv(original.replaceFirst('Ravi', 'Kiran')),
      );
      final stamps = [
        for (final c in await (db.select(
          db.changes,
        )..orderBy([(c) => OrderingTerm.asc(c.hlc)])).get())
          c.op,
      ];
      expect(stamps.last, ChangeOp.update);
    });

    test('deleting a dataset removes its rows and history', () async {
      final id = await repository.importWorkbook(csv(original), 'fleet');
      await repository.deleteDataset(id);
      expect(await db.select(db.records).get(), isEmpty);
      expect(await db.select(db.changes).get(), isEmpty);
    });
  });
}
