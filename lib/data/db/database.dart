import 'package:drift/drift.dart';

part 'database.g.dart';

class Datasets extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class Sheets extends Table {
  TextColumn get id => text()();
  TextColumn get datasetId =>
      text().references(Datasets, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();
  IntColumn get position => integer()();
  TextColumn get keyColumnId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class SheetColumns extends Table {
  TextColumn get id => text()();
  TextColumn get sheetId =>
      text().references(Sheets, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();
  IntColumn get kind => integer()();
  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'records_by_sheet', columns: {#sheetId, #position})
class Records extends Table {
  TextColumn get id => text()();
  TextColumn get sheetId =>
      text().references(Sheets, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();

  /// Normalized value of the key column, if the sheet has one.
  TextColumn get key => text().nullable()();

  /// JSON object: column id to original value.
  TextColumn get valuesJson => text()();

  /// Normalized values of all columns, newline separated.
  TextColumn get searchText => text()();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

enum ChangeOp { insert, update }

/// Append-only log that sync will read. An insert only names the row, whose
/// values are in [Records]; updates carry one cell with its old and new value.
@TableIndex(name: 'changes_by_dataset', columns: {#datasetId, #hlc})
class Changes extends Table {
  TextColumn get hlc => text()();
  TextColumn get datasetId =>
      text().references(Datasets, #id, onDelete: KeyAction.cascade)();
  TextColumn get sheetId => text()();
  TextColumn get recordId => text()();
  TextColumn get columnId => text().nullable()();
  IntColumn get op => intEnum<ChangeOp>()();
  TextColumn get oldValue => text().nullable()();
  TextColumn get newValue => text().nullable()();

  /// True when the user edited the cell in the app, not through a file.
  BoolColumn get fromEdit => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {hlc};
}

/// A saved search on one sheet.
class SavedViews extends Table {
  TextColumn get id => text()();
  TextColumn get sheetId =>
      text().references(Sheets, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();
  TextColumn get configJson => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Kept apart from the data, so that it can be shared as a template.
class Dashboards extends Table {
  TextColumn get id => text()();
  TextColumn get datasetId =>
      text().references(Datasets, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();
  TextColumn get configJson => text()();

  @override
  Set<Column> get primaryKey => {id};
}

class Meta extends Table {
  TextColumn get name => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {name};
}

@DriftDatabase(
  tables: [
    Datasets,
    Sheets,
    SheetColumns,
    Records,
    Changes,
    SavedViews,
    Dashboards,
    Meta,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.createTable(savedViews);
        await migrator.addColumn(changes, changes.fromEdit);
      }
      if (from < 3) await migrator.createTable(dashboards);
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
