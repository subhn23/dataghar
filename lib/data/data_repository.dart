import 'dart:convert';

import 'package:drift/drift.dart';

import '../core/hlc.dart';
import '../core/ids.dart';
import '../core/normalize.dart';
import 'dashboard/dashboard.dart';
import 'db/database.dart';
import 'search/search.dart';
import 'spreadsheet/workbook.dart';

/// A cell the user edited in the app that a newer file would overwrite.
class Conflict {
  const Conflict({
    required this.id,
    required this.sheetName,
    required this.rowKey,
    required this.columnName,
    required this.mine,
    required this.theirs,
  });

  /// Identifies the cell when choosing to take the file's value.
  final String id;
  final String sheetName;
  final String rowKey;
  final String columnName;
  final Object? mine;
  final Object? theirs;
}

class _DryRun implements Exception {}

/// What re-importing a file did.
class UpdateSummary {
  int added = 0;
  int changedCells = 0;

  /// Rows already stored that the file no longer has. They are kept.
  int notInFile = 0;

  /// File rows with a blank or repeated key.
  int skippedRows = 0;

  /// Sheets without a key column, left as they were.
  final List<String> skippedSheets = [];

  @override
  String toString() => [
    '$added rows added',
    '$changedCells cells changed',
    if (notInFile > 0) '$notInFile rows not in the file were kept',
    if (skippedRows > 0)
      '$skippedRows rows with a blank or repeated key skipped',
    if (skippedSheets.isNotEmpty)
      'no key column, so not updated: ${skippedSheets.join(', ')}',
  ].join('\n');
}

class DataRepository {
  DataRepository(this.db);

  final AppDatabase db;

  Stream<List<Dataset>> watchDatasets() => (db.select(
    db.datasets,
  )..orderBy([(d) => OrderingTerm.desc(d.updatedAt)])).watch();

  Future<List<Sheet>> sheets(String datasetId) =>
      (db.select(db.sheets)
            ..where((s) => s.datasetId.equals(datasetId))
            ..orderBy([(s) => OrderingTerm.asc(s.position)]))
          .get();

  Future<List<SheetColumn>> columns(String sheetId) =>
      (db.select(db.sheetColumns)
            ..where((c) => c.sheetId.equals(sheetId))
            ..orderBy([(c) => OrderingTerm.asc(c.position)]))
          .get();

  Future<int> rowCount(String sheetId) async {
    final count = db.records.id.count();
    final query = db.selectOnly(db.records)
      ..addColumns([count])
      ..where(
        db.records.sheetId.equals(sheetId) & db.records.deleted.equals(false),
      );
    return (await query.getSingle()).read(count)!;
  }

  Future<void> deleteDataset(String id) =>
      (db.delete(db.datasets)..where((d) => d.id.equals(id))).go();

  Future<String> importWorkbook(ParsedWorkbook workbook, String name) {
    return db.transaction(() async {
      final clock = await _clock();
      final datasetId = newId();
      final now = DateTime.now();
      await db
          .into(db.datasets)
          .insert(
            DatasetsCompanion.insert(
              id: datasetId,
              name: name,
              createdAt: now,
              updatedAt: now,
            ),
          );
      for (var s = 0; s < workbook.sheets.length; s++) {
        await _insertSheet(clock, datasetId, s, workbook.sheets[s]);
      }
      final overview = generateDashboard({
        for (final sheet in workbook.sheets)
          sheet.name: SheetData(
            sheet.name,
            {for (final c in sheet.columns) c.name: c.kind},
            [
              for (final row in sheet.rows)
                {
                  for (var c = 0; c < sheet.columns.length; c++)
                    sheet.columns[c].name: row[c],
                },
            ],
          ),
      });
      if (overview.widgets.isNotEmpty) {
        await db
            .into(db.dashboards)
            .insert(
              DashboardsCompanion.insert(
                id: newId(),
                datasetId: datasetId,
                name: 'Overview',
                configJson: jsonEncode(overview.toJson()),
              ),
            );
      }
      await _saveClock(clock);
      return datasetId;
    });
  }

  /// The in-app edits that [updateDataset] would have to choose about.
  Future<List<Conflict>> findConflicts(
    String datasetId,
    ParsedWorkbook workbook,
  ) async {
    final conflicts = <Conflict>[];
    try {
      // Runs the real update and then rolls it back.
      await db.transaction(() async {
        await updateDataset(datasetId, workbook, conflicts: conflicts);
        throw _DryRun();
      });
    } on _DryRun {
      // Expected.
    }
    return conflicts;
  }

  /// Applies a newer copy of the file to an existing dataset, matching sheets
  /// and columns by name and rows by key. A cell edited in the app is kept
  /// unless its [Conflict.id] is in [useFile].
  Future<UpdateSummary> updateDataset(
    String datasetId,
    ParsedWorkbook workbook, {
    Set<String> useFile = const {},
    List<Conflict>? conflicts,
  }) {
    return db.transaction(() async {
      final clock = await _clock();
      final summary = UpdateSummary();
      final existing = await sheets(datasetId);
      var nextPosition = existing.length;
      for (final incoming in workbook.sheets) {
        final sheet = existing
            .where((s) => s.name.toLowerCase() == incoming.name.toLowerCase())
            .firstOrNull;
        if (sheet == null) {
          await _insertSheet(clock, datasetId, nextPosition++, incoming);
          summary.added += incoming.rows.length;
        } else {
          await _updateSheet(
            clock,
            sheet,
            incoming,
            summary,
            useFile,
            conflicts,
          );
        }
      }
      await (db.update(db.datasets)..where((d) => d.id.equals(datasetId)))
          .write(DatasetsCompanion(updatedAt: Value(DateTime.now())));
      await _saveClock(clock);
      return summary;
    });
  }

  Future<void> _insertSheet(
    Hlc clock,
    String datasetId,
    int position,
    ParsedSheet sheet,
  ) async {
    final sheetId = newId();
    final columnIds = [for (final _ in sheet.columns) newColumnId()];
    final key = sheet.keyColumn;
    await db
        .into(db.sheets)
        .insert(
          SheetsCompanion.insert(
            id: sheetId,
            datasetId: datasetId,
            name: sheet.name,
            position: position,
            keyColumnId: Value(key == null ? null : columnIds[key]),
          ),
        );
    await db.batch((batch) {
      batch.insertAll(db.sheetColumns, [
        for (var c = 0; c < sheet.columns.length; c++)
          SheetColumnsCompanion.insert(
            id: columnIds[c],
            sheetId: sheetId,
            name: sheet.columns[c].name,
            kind: sheet.columns[c].kind.index,
            position: c,
          ),
      ]);
      for (var r = 0; r < sheet.rows.length; r++) {
        final row = sheet.rows[r];
        final recordId = newId();
        final json = jsonEncode({
          for (var c = 0; c < columnIds.length; c++) columnIds[c]: row[c],
        });
        batch.insert(
          db.records,
          RecordsCompanion.insert(
            id: recordId,
            sheetId: sheetId,
            position: r,
            key: Value(
              key == null ? null : normalize(row[key], sheet.columns[key].kind),
            ),
            valuesJson: json,
            searchText: [
              for (var c = 0; c < columnIds.length; c++)
                normalize(row[c], sheet.columns[c].kind),
            ].join('\n'),
          ),
        );
        batch.insert(
          db.changes,
          ChangesCompanion.insert(
            hlc: clock.next(),
            datasetId: datasetId,
            sheetId: sheetId,
            recordId: recordId,
            op: ChangeOp.insert,
          ),
        );
      }
    });
  }

  Future<void> _updateSheet(
    Hlc clock,
    Sheet sheet,
    ParsedSheet incoming,
    UpdateSummary summary,
    Set<String> useFile,
    List<Conflict>? conflicts,
  ) async {
    final stored = await columns(sheet.id);
    final keyColumn = stored
        .where((c) => c.id == sheet.keyColumnId)
        .firstOrNull;
    final keyIndex = keyColumn == null
        ? -1
        : incoming.columns.indexWhere(
            (c) => c.name.toLowerCase() == keyColumn.name.toLowerCase(),
          );
    if (keyColumn == null || keyIndex < 0) {
      summary.skippedSheets.add(sheet.name);
      return;
    }

    // Match file columns to stored ones, adding any that are new.
    final ids = <String>[];
    final kinds = <String, ColumnKind>{
      for (final c in stored) c.id: ColumnKind.values[c.kind],
    };
    final order = [for (final c in stored) c.id];
    for (final column in incoming.columns) {
      var id = stored
          .where((c) => c.name.toLowerCase() == column.name.toLowerCase())
          .firstOrNull
          ?.id;
      if (id == null) {
        id = newColumnId();
        await db
            .into(db.sheetColumns)
            .insert(
              SheetColumnsCompanion.insert(
                id: id,
                sheetId: sheet.id,
                name: column.name,
                kind: column.kind.index,
                position: order.length,
              ),
            );
        kinds[id] = column.kind;
        order.add(id);
      }
      ids.add(id);
    }

    final records = await (db.select(
      db.records,
    )..where((r) => r.sheetId.equals(sheet.id))).get();
    final byKey = {
      for (final r in records)
        if (r.key != null && r.key!.isNotEmpty) r.key!: r,
    };
    var position = records.fold(
      0,
      (next, r) => r.position >= next ? r.position + 1 : next,
    );

    // Cells whose latest change was made in the app.
    final edited = <String>{};
    final history =
        await (db.select(db.changes)
              ..where(
                (c) => c.sheetId.equals(sheet.id) & c.columnId.isNotNull(),
              )
              ..orderBy([(c) => OrderingTerm.asc(c.hlc)]))
            .get();
    for (final c in history) {
      final cell = '${c.recordId}/${c.columnId}';
      c.fromEdit ? edited.add(cell) : edited.remove(cell);
    }
    final names = {
      for (var c = 0; c < ids.length; c++) ids[c]: incoming.columns[c].name,
    };

    final seen = <String>{};
    final updates = <RecordsCompanion>[];
    final inserts = <RecordsCompanion>[];
    final log = <ChangesCompanion>[];

    String searchText(Map<String, Object?> values) =>
        [for (final id in order) normalize(values[id], kinds[id]!)].join('\n');

    ChangesCompanion change(
      String recordId,
      ChangeOp op, {
      String? columnId,
      String? oldValue,
      String? newValue,
    }) => ChangesCompanion.insert(
      hlc: clock.next(),
      datasetId: sheet.datasetId,
      sheetId: sheet.id,
      recordId: recordId,
      columnId: Value(columnId),
      op: op,
      oldValue: Value(oldValue),
      newValue: Value(newValue),
    );

    for (final row in incoming.rows) {
      final key = normalize(row[keyIndex], kinds[keyColumn.id]!);
      if (key.isEmpty || !seen.add(key)) {
        summary.skippedRows++;
        continue;
      }
      final record = byKey[key];
      final values = record == null
          ? <String, Object?>{}
          : jsonDecode(record.valuesJson) as Map<String, Object?>;
      var changed = false;
      for (var c = 0; c < ids.length; c++) {
        final before = values[ids[c]];
        // A column that is absent and one that is blank are the same thing.
        if (before == row[c]) continue;
        if (record != null) {
          final cell = '${record.id}/${ids[c]}';
          if (edited.contains(cell)) {
            conflicts?.add(
              Conflict(
                id: cell,
                sheetName: sheet.name,
                rowKey: key,
                columnName: names[ids[c]]!,
                mine: before,
                theirs: row[c],
              ),
            );
            if (!useFile.contains(cell)) continue;
          }
        }
        values[ids[c]] = row[c];
        changed = true;
        if (record != null) {
          summary.changedCells++;
          log.add(
            change(
              record.id,
              ChangeOp.update,
              columnId: ids[c],
              oldValue: jsonEncode(before),
              newValue: jsonEncode(row[c]),
            ),
          );
        }
      }
      if (record == null) {
        final id = newId();
        final json = jsonEncode(values);
        inserts.add(
          RecordsCompanion.insert(
            id: id,
            sheetId: sheet.id,
            position: position++,
            key: Value(key),
            valuesJson: json,
            searchText: searchText(values),
          ),
        );
        log.add(change(id, ChangeOp.insert));
        summary.added++;
      } else if (changed) {
        updates.add(
          RecordsCompanion(
            id: Value(record.id),
            valuesJson: Value(jsonEncode(values)),
            searchText: Value(searchText(values)),
          ),
        );
      }
    }
    summary.notInFile += byKey.keys.where((k) => !seen.contains(k)).length;

    await db.batch((batch) {
      batch.insertAll(db.records, inserts);
      for (final update in updates) {
        batch.update(
          db.records,
          update,
          where: (r) => r.id.equals(update.id.value),
        );
      }
      batch.insertAll(db.changes, log);
    });
  }

  /// Saves an in-app edit of one row. [edits] maps column id to new value.
  /// The key column cannot be edited, since file updates match rows by it.
  Future<void> editRecord(String recordId, Map<String, Object?> edits) {
    return db.transaction(() async {
      final record = await (db.select(
        db.records,
      )..where((r) => r.id.equals(recordId))).getSingle();
      final sheet = await (db.select(
        db.sheets,
      )..where((s) => s.id.equals(record.sheetId))).getSingle();
      final stored = await columns(sheet.id);
      final values = jsonDecode(record.valuesJson) as Map<String, Object?>;
      final changed = <String, Object?>{
        for (final edit in edits.entries)
          if (values[edit.key] != edit.value) edit.key: edit.value,
      };
      if (changed.containsKey(sheet.keyColumnId)) {
        throw ArgumentError('The key column cannot be edited.');
      }
      if (changed.isEmpty) return;

      final clock = await _clock();
      final log = [
        for (final edit in changed.entries)
          ChangesCompanion.insert(
            hlc: clock.next(),
            datasetId: sheet.datasetId,
            sheetId: sheet.id,
            recordId: recordId,
            columnId: Value(edit.key),
            op: ChangeOp.update,
            oldValue: Value(jsonEncode(values[edit.key])),
            newValue: Value(jsonEncode(edit.value)),
            fromEdit: const Value(true),
          ),
      ];
      values.addAll(changed);
      await (db.update(db.records)..where((r) => r.id.equals(recordId))).write(
        RecordsCompanion(
          valuesJson: Value(jsonEncode(values)),
          searchText: Value(
            [
              for (final c in stored)
                normalize(values[c.id], ColumnKind.values[c.kind]),
            ].join('\n'),
          ),
        ),
      );
      await db.batch((batch) => batch.insertAll(db.changes, log));
      await (db.update(db.datasets)..where((d) => d.id.equals(sheet.datasetId)))
          .write(DatasetsCompanion(updatedAt: Value(DateTime.now())));
      await _saveClock(clock);
    });
  }

  /// Every row of a sheet in searchable form. With [linkedSheetId], each row
  /// also carries the columns of the row in that sheet with the same key.
  Future<List<IndexRow>> searchIndex(
    String sheetId, {
    String? linkedSheetId,
  }) async {
    Future<List<(String, String?, String)>> load(String id) async {
      final query = db.selectOnly(db.records)
        ..addColumns([db.records.id, db.records.key, db.records.searchText])
        ..where(
          db.records.sheetId.equals(id) & db.records.deleted.equals(false),
        )
        ..orderBy([OrderingTerm.asc(db.records.position)]);
      return [
        for (final row in await query.get())
          (
            row.read(db.records.id)!,
            row.read(db.records.key),
            row.read(db.records.searchText)!,
          ),
      ];
    }

    // Rows written before a column was added have fewer parts.
    List<String> parts(String text, int length) {
      final split = text.split('\n');
      return [
        for (var i = 0; i < length; i++) i < split.length ? split[i] : '',
      ];
    }

    final width = (await columns(sheetId)).length;
    final linked = <String, (String, List<String>)>{};
    var linkedWidth = 0;
    if (linkedSheetId != null) {
      linkedWidth = (await columns(linkedSheetId)).length;
      for (final (id, key, text) in await load(linkedSheetId)) {
        if (key != null && key.isNotEmpty) {
          linked[key] = (id, parts(text, linkedWidth));
        }
      }
    }

    return [
      for (final (id, key, text) in await load(sheetId))
        IndexRow(id, linked[key]?.$1, [
          ...parts(text, width),
          ...linked[key]?.$2 ?? List.filled(linkedWidth, ''),
        ]),
    ];
  }

  /// Stored values of the given rows, keyed by row id.
  Future<Map<String, Map<String, Object?>>> valuesOf(List<String> ids) async {
    const chunkSize = 500;
    final result = <String, Map<String, Object?>>{};
    for (var i = 0; i < ids.length; i += chunkSize) {
      final chunk = ids.sublist(
        i,
        i + chunkSize < ids.length ? i + chunkSize : ids.length,
      );
      final records = await (db.select(
        db.records,
      )..where((r) => r.id.isIn(chunk))).get();
      for (final r in records) {
        result[r.id] = jsonDecode(r.valuesJson) as Map<String, Object?>;
      }
    }
    return result;
  }

  /// The different values of a column: normalized form to how it is written.
  Future<Map<String, String>> distinctValues(SheetColumn column) async {
    final records =
        await (db.select(db.records)..where(
              (r) => r.sheetId.equals(column.sheetId) & r.deleted.equals(false),
            ))
            .get();
    final result = <String, String>{};
    for (final r in records) {
      final value = (jsonDecode(r.valuesJson) as Map)[column.id];
      result.putIfAbsent(
        normalize(value, ColumnKind.values[column.kind]),
        () => displayValue(value).trim(),
      );
    }
    return result;
  }

  Future<List<SavedView>> savedViews(String sheetId) =>
      (db.select(db.savedViews)
            ..where((v) => v.sheetId.equals(sheetId))
            ..orderBy([(v) => OrderingTerm.asc(v.name)]))
          .get();

  Future<void> saveView(String sheetId, String name, ViewConfig config) => db
      .into(db.savedViews)
      .insert(
        SavedViewsCompanion.insert(
          id: newId(),
          sheetId: sheetId,
          name: name,
          configJson: jsonEncode(config.toJson()),
        ),
      );

  Future<void> deleteView(String id) =>
      (db.delete(db.savedViews)..where((v) => v.id.equals(id))).go();

  Future<List<Dashboard>> dashboards([String? datasetId]) {
    final query = db.select(db.dashboards)
      ..orderBy([(d) => OrderingTerm.asc(d.name)]);
    if (datasetId != null) {
      query.where((d) => d.datasetId.equals(datasetId));
    }
    return query.get();
  }

  Future<Dashboard> createDashboard(
    String datasetId,
    String name, [
    DashboardConfig config = const DashboardConfig(),
  ]) => db
      .into(db.dashboards)
      .insertReturning(
        DashboardsCompanion.insert(
          id: newId(),
          datasetId: datasetId,
          name: name,
          configJson: jsonEncode(config.toJson()),
        ),
      );

  Future<void> saveDashboard(String id, DashboardConfig config) =>
      (db.update(db.dashboards)..where((d) => d.id.equals(id))).write(
        DashboardsCompanion(configJson: Value(jsonEncode(config.toJson()))),
      );

  Future<void> deleteDashboard(String id) =>
      (db.delete(db.dashboards)..where((d) => d.id.equals(id))).go();

  /// Every sheet of a dataset with its rows, keyed by sheet name.
  Future<Map<String, SheetData>> sheetData(String datasetId) async {
    final result = <String, SheetData>{};
    for (final sheet in await sheets(datasetId)) {
      final stored = await columns(sheet.id);
      final records =
          await (db.select(db.records)
                ..where(
                  (r) => r.sheetId.equals(sheet.id) & r.deleted.equals(false),
                )
                ..orderBy([(r) => OrderingTerm.asc(r.position)]))
              .get();
      result[sheet.name] = SheetData(
        sheet.name,
        {for (final c in stored) c.name: ColumnKind.values[c.kind]},
        [
          for (final r in records)
            () {
              final values = jsonDecode(r.valuesJson) as Map<String, Object?>;
              return {for (final c in stored) c.name: values[c.id]};
            }(),
        ],
      );
    }
    return result;
  }

  /// After taking in changes from another device, later local changes must be
  /// stamped after them.
  Future<void> advanceClock(String seen) async {
    final stored = await (db.select(
      db.meta,
    )..where((m) => m.name.equals('hlc'))).getSingleOrNull();
    if (stored == null || stored.value.compareTo(seen) < 0) {
      await db
          .into(db.meta)
          .insertOnConflictUpdate(
            MetaCompanion.insert(name: 'hlc', value: seen),
          );
    }
  }

  Future<Hlc> _clock() async {
    final values = {
      for (final row in await db.select(db.meta).get()) row.name: row.value,
    };
    var deviceId = values['deviceId'];
    if (deviceId == null) {
      deviceId = newId();
      await db
          .into(db.meta)
          .insert(MetaCompanion.insert(name: 'deviceId', value: deviceId));
    }
    return Hlc(deviceId, last: values['hlc']);
  }

  Future<void> _saveClock(Hlc clock) => db
      .into(db.meta)
      .insertOnConflictUpdate(
        MetaCompanion.insert(name: 'hlc', value: clock.next()),
      );
}
