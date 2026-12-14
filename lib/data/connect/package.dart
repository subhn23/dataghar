import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart';

import '../../core/ids.dart';
import '../dashboard/dashboard.dart';
import '../data_repository.dart';
import '../db/database.dart';
import '../search/search.dart';

/// What one device sends another: a dataset with its data, or only its layout,
/// saved views and dashboards.
///
/// Views and dashboards refer to sheets and columns by name, so that they can
/// be added to any dataset with matching headings.
class Package {
  Package(this.json);

  final Map<String, dynamic> json;

  bool get data => json['data'] as bool;
  Dataset get dataset =>
      Dataset.fromJson(json['dataset'] as Map<String, dynamic>);

  List<Map<String, dynamic>> list(String name) =>
      (json[name] as List).cast<Map<String, dynamic>>();

  static Package decode(Uint8List bytes) {
    try {
      final json = jsonDecode(utf8.decode(ZLibDecoder().decodeBytes(bytes)));
      final package = Package(json as Map<String, dynamic>);
      if (json['format'] != 1) {
        throw const FormatException('Made by a different version of DataGhar.');
      }
      package.data;
      package.dataset;
      return package;
    } on FormatException {
      rethrow;
    } catch (_) {
      throw const FormatException('The package could not be read.');
    }
  }
}

/// With [data] false, no cell value leaves the device: rows and history are
/// left out, and so are search text and filter values in views and dashboards.
Future<Uint8List> buildPackage(
  DataRepository repository,
  String datasetId, {
  required bool data,
}) async {
  final db = repository.db;
  final dataset = await (db.select(
    db.datasets,
  )..where((d) => d.id.equals(datasetId))).getSingle();
  final sheets = await repository.sheets(datasetId);
  final columns = {
    for (final s in sheets) s.id: await repository.columns(s.id),
  };
  // Column id to [sheet name, column name].
  final names = {
    for (final s in sheets)
      for (final c in columns[s.id]!) c.id: [s.name, c.name],
  };

  final views = <Map<String, Object?>>[];
  for (final sheet in sheets) {
    for (final view in await repository.savedViews(sheet.id)) {
      final config = ViewConfig.fromJson(
        jsonDecode(view.configJson) as Map<String, dynamic>,
      );
      views.add({
        'sheet': sheet.name,
        'name': view.name,
        'linkedSheet': sheets
            .where((s) => s.id == config.linkedSheetId)
            .firstOrNull
            ?.name,
        'query': data ? config.query : '',
        'queryColumns': [for (final id in config.queryColumns) ?names[id]],
        'filters': [
          if (data)
            for (final f in config.filters.entries)
              if (names[f.key] case final name?) [name, f.value],
        ],
      });
    }
  }

  final dashboards = <Map<String, Object?>>[];
  for (final dashboard in await repository.dashboards(datasetId)) {
    var config = DashboardConfig.fromJson(
      jsonDecode(dashboard.configJson) as Map<String, dynamic>,
    );
    if (!data) {
      config = config.copyWith(
        widgets: [for (final w in config.widgets) w.copyWith(filters: {})],
      );
    }
    dashboards.add({'name': dashboard.name, 'config': config.toJson()});
  }

  final records = !data
      ? <Record>[]
      : await (db.select(
          db.records,
        )..where((r) => r.sheetId.isIn([for (final s in sheets) s.id]))).get();
  final changes = !data
      ? <Change>[]
      : await (db.select(
          db.changes,
        )..where((c) => c.datasetId.equals(datasetId))).get();

  final json = {
    'format': 1,
    'data': data,
    'dataset': dataset.toJson(),
    'sheets': [for (final s in sheets) s.toJson()],
    'columns': [
      for (final s in sheets)
        for (final c in columns[s.id]!) c.toJson(),
    ],
    'records': [for (final r in records) r.toJson()],
    'changes': [for (final c in changes) c.toJson()],
    'views': views,
    'dashboards': dashboards,
  };
  return Uint8List.fromList(
    ZLibEncoder().encodeBytes(utf8.encode(jsonEncode(json))),
  );
}

/// Saves a package that carries data, keeping its ids so that the two copies
/// can later be synced. With [replace], an existing copy is removed first.
Future<String> addDataset(
  DataRepository repository,
  Package package, {
  bool replace = false,
}) {
  final db = repository.db;
  return db.transaction(() async {
    final dataset = package.dataset;
    final sheets = package.list('sheets').map(Sheet.fromJson).toList();
    final columns = package.list('columns').map(SheetColumn.fromJson).toList();
    final records = package.list('records').map(Record.fromJson).toList();
    final changes = package.list('changes').map(Change.fromJson).toList();

    // A package may only write inside its own dataset.
    final sheetIds = {for (final s in sheets) s.id};
    if (sheets.any((s) => s.datasetId != dataset.id) ||
        columns.any((c) => !sheetIds.contains(c.sheetId)) ||
        records.any((r) => !sheetIds.contains(r.sheetId)) ||
        changes.any((c) => c.datasetId != dataset.id)) {
      throw const FormatException('The package is not consistent.');
    }

    if (replace) await repository.deleteDataset(dataset.id);
    await db.into(db.datasets).insert(dataset);
    await db.batch((batch) {
      batch.insertAll(db.sheets, sheets);
      batch.insertAll(db.sheetColumns, columns);
      batch.insertAll(db.records, records);
      batch.insertAll(db.changes, changes);
    });
    if (changes.isNotEmpty) {
      await repository.advanceClock(
        changes.map((c) => c.hlc).reduce((a, b) => a.compareTo(b) > 0 ? a : b),
      );
    }
    final added = await _addConfigs(repository, package, dataset.id);
    return '${dataset.name}: ${records.length} rows, $added';
  });
}

/// Adds only the views and dashboards to [datasetId], or, without one, makes an
/// empty dataset with the package's sheets and columns to hold them.
Future<String> addConfigs(
  DataRepository repository,
  Package package, {
  String? datasetId,
}) {
  final db = repository.db;
  return db.transaction(() async {
    var target = datasetId;
    if (target == null) {
      target = newId();
      await db.into(db.datasets).insert(package.dataset.copyWith(id: target));
      final columns = package.list('columns').map(SheetColumn.fromJson);
      for (final sheet in package.list('sheets').map(Sheet.fromJson)) {
        final sheetId = newId();
        final own = columns.where((c) => c.sheetId == sheet.id).toList();
        final ids = {for (final c in own) c.id: newColumnId()};
        await db
            .into(db.sheets)
            .insert(
              sheet.copyWith(
                id: sheetId,
                datasetId: target,
                keyColumnId: Value(ids[sheet.keyColumnId]),
              ),
            );
        await db.batch(
          (batch) => batch.insertAll(db.sheetColumns, [
            for (final c in own) c.copyWith(id: ids[c.id], sheetId: sheetId),
          ]),
        );
      }
    }
    return _addConfigs(repository, package, target);
  });
}

Future<String> _addConfigs(
  DataRepository repository,
  Package package,
  String datasetId,
) async {
  final sheets = await repository.sheets(datasetId);
  final columns = {
    for (final s in sheets) s.id: await repository.columns(s.id),
  };
  Sheet? sheetNamed(Object? name) => sheets
      .where((s) => s.name.toLowerCase() == '$name'.toLowerCase())
      .firstOrNull;
  String? columnId(Object? pair) {
    final [sheet, column] = pair as List;
    return columns[sheetNamed(sheet)?.id]
        ?.where((c) => c.name.toLowerCase() == '$column'.toLowerCase())
        .firstOrNull
        ?.id;
  }

  var views = 0;
  var dashboards = 0;
  var skipped = 0;
  for (final view in package.list('views')) {
    final sheet = sheetNamed(view['sheet']);
    if (sheet == null) {
      skipped++;
      continue;
    }
    final config = ViewConfig(
      linkedSheetId: sheetNamed(view['linkedSheet'])?.id,
      query: view['query'] as String,
      queryColumns: [
        for (final pair in view['queryColumns'] as List) ?columnId(pair),
      ],
      filters: {
        for (final [pair, values] in (view['filters'] as List).cast<List>())
          ?columnId(pair): (values as List).cast<String>(),
      },
    );
    final name = view['name'] as String;
    final existing = await repository.savedViews(sheet.id);
    if (existing.any(
      (v) => v.name == name && v.configJson == jsonEncode(config.toJson()),
    )) {
      continue;
    }
    await repository.saveView(sheet.id, name, config);
    views++;
  }

  final existing = await repository.dashboards(datasetId);
  for (final dashboard in package.list('dashboards')) {
    final name = dashboard['name'] as String;
    final config = DashboardConfig.fromJson(
      dashboard['config'] as Map<String, dynamic>,
    );
    if (existing.any(
      (d) => d.name == name && d.configJson == jsonEncode(config.toJson()),
    )) {
      continue;
    }
    await repository.createDashboard(datasetId, name, config);
    dashboards++;
  }
  return [
    '$dashboards dashboards',
    '$views saved views',
    if (skipped > 0) '$skipped views skipped (no matching sheet)',
  ].join(', ');
}
