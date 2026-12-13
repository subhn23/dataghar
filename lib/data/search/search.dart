import 'package:freezed_annotation/freezed_annotation.dart';

import '../../core/normalize.dart';
import '../spreadsheet/workbook.dart';

part 'search.freezed.dart';
part 'search.g.dart';

/// What the user is searching for. Saved as a named view.
@freezed
abstract class ViewConfig with _$ViewConfig {
  const factory ViewConfig({
    String? linkedSheetId,
    @Default('') String query,

    /// Column ids the query looks in; empty means all of them.
    @Default(<String>[]) List<String> queryColumns,

    /// Column id to accepted normalized values.
    @Default(<String, List<String>>{}) Map<String, List<String>> filters,
  }) = _ViewConfig;

  factory ViewConfig.fromJson(Map<String, dynamic> json) =>
      _$ViewConfigFromJson(json);
}

class IndexRow {
  const IndexRow(this.id, this.linkedId, this.cells);

  final String id;
  final String? linkedId;

  /// Normalized values, in the order of the searched columns.
  final List<String> cells;
}

/// Rows matching the query (in any chosen column) and every filter.
/// [columns] gives id and kind for each entry of [IndexRow.cells].
List<IndexRow> search(
  List<IndexRow> rows,
  List<(String, ColumnKind)> columns,
  ViewConfig config,
) {
  // The query is cleaned per column: codes ignore spaces, text does not.
  final needles = [
    for (var i = 0; i < columns.length; i++)
      if (config.queryColumns.isEmpty ||
          config.queryColumns.contains(columns[i].$1))
        (i, normalize(config.query, columns[i].$2)),
  ];
  final filters = [
    for (var i = 0; i < columns.length; i++)
      if (config.filters[columns[i].$1] case final accepted?)
        (i, accepted.toSet()),
  ];
  final hasQuery = config.query.trim().isNotEmpty;
  return [
    for (final row in rows)
      if ((!hasQuery || needles.any((n) => row.cells[n.$1].contains(n.$2))) &&
          filters.every((f) => f.$2.contains(row.cells[f.$1])))
        row,
  ];
}
