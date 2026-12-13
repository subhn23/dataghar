import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../data/data_repository.dart';
import '../../data/db/database.dart';
import '../../data/search/search.dart';
import '../../data/spreadsheet/workbook.dart';

part 'search_cubit.freezed.dart';

/// A column of the results, from the sheet itself or the linked one.
class ViewColumn {
  const ViewColumn(this.column, this.label, {required this.linked});

  final SheetColumn column;
  final String label;
  final bool linked;

  ColumnKind get kind => ColumnKind.values[column.kind];
}

class ResultRow {
  const ResultRow(this.recordId, this.cells);

  final String recordId;
  final List<Object?> cells;
}

@freezed
abstract class SearchState with _$SearchState {
  const factory SearchState({
    required ViewConfig config,
    required List<ViewColumn> columns,
    required List<ResultRow> rows,
    required int matched,
    required int total,
    required int offset,

    /// Other sheets that have a key column, if this one has one too.
    required List<Sheet> linkable,
    required List<SavedView> views,
  }) = _SearchState;
}

/// Search over one sheet; null while loading.
class SearchCubit extends Cubit<SearchState?> {
  SearchCubit(this.repository, this.sheet) : super(null) {
    apply(const ViewConfig());
  }

  static const pageSize = 50;

  final DataRepository repository;
  final Sheet sheet;

  List<ViewColumn> _columns = [];
  List<IndexRow> _index = [];
  List<IndexRow> _matches = [];
  List<Sheet> _linkable = [];
  List<SavedView> _views = [];
  ViewConfig _config = const ViewConfig();
  String? _loadedLink;
  bool _loaded = false;

  /// Only the newest request may publish its result.
  int _request = 0;

  /// Shows the results for [config], reloading the index if the link changed
  /// or [reload] is set.
  Future<void> apply(
    ViewConfig config, {
    int offset = 0,
    bool reload = false,
  }) async {
    final request = ++_request;
    _config = config;
    if (reload || !_loaded || config.linkedSheetId != _loadedLink) {
      await _load(config.linkedSheetId, request);
      if (request != _request || isClosed) return;
    }
    _matches = search(_index, [
      for (final c in _columns) (c.column.id, c.kind),
    ], _config);
    // An edit can leave the current page past the end.
    final start = offset < _matches.length ? offset : 0;
    final page = _matches.skip(start).take(pageSize).toList();
    final values = await repository.valuesOf([
      for (final row in page) ...[row.id, ?row.linkedId],
    ]);
    if (request != _request || isClosed) return;
    emit(
      SearchState(
        config: _config,
        columns: _columns,
        rows: [
          for (final row in page)
            ResultRow(row.id, [
              for (final c in _columns)
                values[c.linked ? row.linkedId : row.id]?[c.column.id],
            ]),
        ],
        matched: _matches.length,
        total: _index.length,
        offset: start,
        linkable: _linkable,
        views: _views,
      ),
    );
  }

  Future<void> _load(String? linkedId, int request) async {
    final all = await repository.sheets(sheet.datasetId);
    final current = all.firstWhere((s) => s.id == sheet.id);
    final linkable = current.keyColumnId == null
        ? <Sheet>[]
        : all.where((s) => s.id != sheet.id && s.keyColumnId != null).toList();
    final linked = linkable.where((s) => s.id == linkedId).firstOrNull;
    final columns = [
      for (final c in await repository.columns(sheet.id))
        ViewColumn(c, c.name, linked: false),
      if (linked != null)
        for (final c in await repository.columns(linked.id))
          // Its key repeats this sheet's.
          ViewColumn(c, '${linked.name} · ${c.name}', linked: true),
    ];
    final index = await repository.searchIndex(
      sheet.id,
      linkedSheetId: linked?.id,
    );
    final views = await repository.savedViews(sheet.id);
    if (request != _request) return;
    _columns = columns;
    _index = index;
    _linkable = linkable;
    _views = views;
    _loadedLink = linkedId;
    _loaded = true;
  }

  Future<void> showPage(int offset) => apply(_config, offset: offset);

  Future<void> refresh() =>
      apply(_config, offset: state?.offset ?? 0, reload: true);

  Future<void> saveView(String name) async {
    await repository.saveView(sheet.id, name, _config);
    await refresh();
  }

  Future<void> deleteView(String id) async {
    await repository.deleteView(id);
    await refresh();
  }

  Future<void> openView(SavedView view) => apply(
    ViewConfig.fromJson(jsonDecode(view.configJson) as Map<String, dynamic>),
  );

  Future<void> setQuery(String query) => apply(_config.copyWith(query: query));
}
