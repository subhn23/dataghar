import 'package:freezed_annotation/freezed_annotation.dart';

import '../../core/normalize.dart';
import '../spreadsheet/workbook.dart';

part 'dashboard.freezed.dart';
part 'dashboard.g.dart';

enum WidgetType { tile, bar, pie, table }

enum Measure { count, sum, average }

/// One widget. Sheets and columns are referred to by name, not id, so that a
/// dashboard can be copied to any dataset with the same headings.
@freezed
abstract class WidgetSpec with _$WidgetSpec {
  const factory WidgetSpec({
    required String title,
    required WidgetType type,
    required String sheet,
    String? groupBy,

    /// Divides each bar by a second column.
    String? splitBy,
    @Default(Measure.count) Measure measure,
    String? measureColumn,

    /// Column name to accepted normalized values.
    @Default(<String, List<String>>{}) Map<String, List<String>> filters,
  }) = _WidgetSpec;

  factory WidgetSpec.fromJson(Map<String, dynamic> json) =>
      _$WidgetSpecFromJson(json);
}

@freezed
abstract class DashboardConfig with _$DashboardConfig {
  const factory DashboardConfig({
    @Default(<WidgetSpec>[]) List<WidgetSpec> widgets,
  }) = _DashboardConfig;

  factory DashboardConfig.fromJson(Map<String, dynamic> json) =>
      _$DashboardConfigFromJson(json);
}

/// A sheet's contents, keyed by column name.
class SheetData {
  const SheetData(this.name, this.columns, this.rows);

  final String name;
  final Map<String, ColumnKind> columns;
  final List<Map<String, Object?>> rows;
}

/// One part of a group: a value of the split column.
class Series {
  const Series(this.key, this.label);

  /// Normalized value; null for the "Other" series.
  final String? key;
  final String label;
}

class Group {
  const Group(this.label, this.value, this.parts, {this.slot});

  final String label;
  final double value;

  /// Value per entry of [WidgetResult.series]; empty without a split.
  final List<double> parts;

  /// For a pie: the colour this value has in every chart. Null for "Other".
  final int? slot;
}

class WidgetResult {
  const WidgetResult({
    this.error,
    this.total,
    this.groups = const [],
    this.series = const [],
    this.rows = const [],
    this.columns = const [],
    this.matched = 0,
    this.ignored = 0,
  });

  /// Why the widget cannot be drawn from this data.
  final String? error;

  /// The measure over all matching rows.
  final double? total;
  final List<Group> groups;
  final List<Series> series;

  /// For tables: the matching rows and their column names.
  final List<Map<String, Object?>> rows;
  final List<String> columns;
  final int matched;

  /// Rows without a number in the measured column.
  final int ignored;
}

const otherLabel = 'Other';

num? _number(Object? value) {
  final n = value is num ? value : num.tryParse('${value ?? ''}'.trim());
  return n != null && n.isFinite ? n : null;
}

/// Accumulates one group.
class _Sum {
  double total = 0;
  int count = 0;

  void add(num value) {
    total += value;
    count++;
  }

  void merge(_Sum other) {
    total += other.total;
    count += other.count;
  }

  double value(Measure measure) => switch (measure) {
    Measure.count => count.toDouble(),
    Measure.sum => total,
    Measure.average => count == 0 ? 0 : total / count,
  };
}

String _labelOf(Object? value) {
  final text = displayValue(value).trim();
  return text.isEmpty ? '(blank)' : text;
}

const _maxSeries = 7;

/// The values of a column that get a colour of their own, in an order fixed by
/// the unfiltered data, so that a filter never repaints them and a value looks
/// the same in every chart. With too many, the commonest are kept and the rest
/// share "Other".
List<Series> _seriesOf(SheetData data, String column) {
  final counts = <String, int>{};
  final labels = <String, String>{};
  for (final row in data.rows) {
    final key = normalize(row[column], data.columns[column]!);
    counts[key] = (counts[key] ?? 0) + 1;
    labels.putIfAbsent(key, () => _labelOf(row[column]));
  }
  var keys = counts.keys.toList()
    ..sort((a, b) => counts[b]!.compareTo(counts[a]!));
  final folded = keys.length > _maxSeries + 1;
  if (folded) keys = keys.sublist(0, _maxSeries);
  keys.sort();
  return [
    for (final k in keys) Series(k, labels[k]!),
    if (folded) const Series(null, otherLabel),
  ];
}

/// Computes what a widget shows. At most [maxGroups] groups and [maxSeries]
/// series are returned; the rest are combined into "Other".
WidgetResult evaluate(WidgetSpec spec, SheetData? data) {
  if (data == null) {
    return WidgetResult(error: 'There is no sheet named "${spec.sheet}".');
  }
  final needed = [
    if (spec.type != WidgetType.table) ?spec.groupBy,
    if (spec.type == WidgetType.bar) ?spec.splitBy,
    if (spec.measure != Measure.count && spec.type != WidgetType.table)
      ?spec.measureColumn,
    ...spec.filters.keys,
  ];
  for (final name in needed) {
    if (!data.columns.containsKey(name)) {
      return WidgetResult(error: 'There is no column named "$name".');
    }
  }
  if (spec.measure != Measure.count &&
      spec.type != WidgetType.table &&
      spec.measureColumn == null) {
    return const WidgetResult(error: 'Choose a column to measure.');
  }

  String clean(Map<String, Object?> row, String column) =>
      normalize(row[column], data.columns[column]!);
  final filters = {
    for (final f in spec.filters.entries) f.key: f.value.toSet(),
  };
  final rows = [
    for (final row in data.rows)
      if (filters.entries.every((f) => f.value.contains(clean(row, f.key))))
        row,
  ];
  if (spec.type == WidgetType.table) {
    return WidgetResult(
      rows: rows,
      columns: data.columns.keys.toList(),
      matched: rows.length,
    );
  }

  final groupBy = spec.type == WidgetType.tile ? null : spec.groupBy;
  if (spec.type != WidgetType.tile && groupBy == null) {
    return const WidgetResult(error: 'Choose a column to group by.');
  }
  final splitBy = spec.type == WidgetType.bar && spec.measure != Measure.average
      ? spec.splitBy
      : null;

  final series = splitBy == null ? <Series>[] : _seriesOf(data, splitBy);
  final seriesIndex = {
    for (var i = 0; i < series.length; i++) ?series[i].key: i,
  };

  final groups = <String, _Sum>{};
  final parts = <String, List<_Sum>>{};
  final labels = <String, String>{};
  final overall = _Sum();
  var ignored = 0;
  for (final row in rows) {
    final num value;
    if (spec.measure == Measure.count) {
      value = 1;
    } else {
      final number = _number(row[spec.measureColumn]);
      if (number == null) {
        ignored++;
        continue;
      }
      value = number;
    }
    overall.add(value);
    if (groupBy == null) continue;
    final key = clean(row, groupBy);
    labels.putIfAbsent(key, () => _labelOf(row[groupBy]));
    groups.putIfAbsent(key, _Sum.new).add(value);
    if (splitBy != null) {
      final index = seriesIndex[clean(row, splitBy)] ?? series.length - 1;
      parts
          .putIfAbsent(key, () => [for (final _ in series) _Sum()])[index]
          .add(value);
    }
  }

  final maxGroups = spec.type == WidgetType.pie ? 7 : 15;
  final ordered = groups.keys.toList()
    ..sort((a, b) {
      final by = groups[b]!
          .value(spec.measure)
          .compareTo(groups[a]!.value(spec.measure));
      return by != 0 ? by : a.compareTo(b);
    });
  final shown = ordered.length > maxGroups + 1
      ? ordered.sublist(0, maxGroups)
      : ordered;
  List<double> values(List<_Sum>? sums) => [
    for (final sum in sums ?? const <_Sum>[]) sum.value(spec.measure),
  ];
  final slots = <String, int>{};
  if (spec.type == WidgetType.pie) {
    final fixed = _seriesOf(data, groupBy!);
    for (var i = 0; i < fixed.length; i++) {
      if (fixed[i].key case final key? when shown.contains(key)) {
        slots[key] = i;
      }
    }
    // A shown value outside the commonest ones takes a colour left unused.
    var free = 0;
    for (final k in shown) {
      if (slots.containsKey(k)) continue;
      while (slots.containsValue(free)) {
        free++;
      }
      slots[k] = free;
    }
  }
  final result = [
    for (final k in shown)
      Group(
        labels[k]!,
        groups[k]!.value(spec.measure),
        values(parts[k]),
        slot: slots[k],
      ),
  ];
  if (shown.length < ordered.length) {
    final rest = _Sum();
    final restParts = [for (final _ in series) _Sum()];
    for (final k in ordered.skip(shown.length)) {
      rest.merge(groups[k]!);
      for (var i = 0; i < series.length; i++) {
        restParts[i].merge(parts[k]![i]);
      }
    }
    result.add(Group(otherLabel, rest.value(spec.measure), values(restParts)));
  }

  return WidgetResult(
    total: overall.value(spec.measure),
    groups: result,
    series: series,
    matched: rows.length,
    ignored: ignored,
  );
}

/// Builds an overview dashboard from the sheets and column kinds in [data].
DashboardConfig generateDashboard(Map<String, SheetData> data) {
  final widgets = <WidgetSpec>[];
  final multiSheet = data.length > 1;
  String prefix(String sheet) => multiSheet ? '$sheet · ' : '';

  for (final sheet in data.values) {
    if (sheet.columns.isEmpty) continue;
    widgets.add(
      WidgetSpec(
        title: multiSheet ? '${sheet.name} rows' : 'Total rows',
        type: WidgetType.tile,
        sheet: sheet.name,
      ),
    );

    final numeric = <String>[];
    final lowCard = <String>[];
    final medCard = <String>[];

    for (final entry in sheet.columns.entries) {
      final col = entry.key;
      final kind = entry.value;
      if (kind == ColumnKind.number) {
        var hasNum = false;
        for (final row in sheet.rows) {
          if (_number(row[col]) != null) {
            hasNum = true;
            break;
          }
        }
        if (hasNum) numeric.add(col);
        continue;
      }

      final distinct = <String>{};
      for (final row in sheet.rows) {
        final key = normalize(row[col], kind);
        if (key.isNotEmpty) distinct.add(key);
      }
      if (distinct.length < 2) continue;
      // Skip near-unique columns (e.g. IDs, names, phone numbers).
      if (sheet.rows.length > 5 &&
          distinct.length > sheet.rows.length * 0.8 &&
          distinct.length > 15) {
        continue;
      }
      if (distinct.length <= 7) {
        lowCard.add(col);
      } else if (distinct.length <= 30) {
        medCard.add(col);
      }
    }

    for (final col in numeric.take(2)) {
      widgets.add(
        WidgetSpec(
          title: '${prefix(sheet.name)}Total $col',
          type: WidgetType.tile,
          sheet: sheet.name,
          measure: Measure.sum,
          measureColumn: col,
        ),
      );
    }

    var charts = 0;
    for (final col in lowCard) {
      if (charts >= 4) break;
      widgets.add(
        WidgetSpec(
          title: '${prefix(sheet.name)}Rows by $col',
          type: WidgetType.pie,
          sheet: sheet.name,
          groupBy: col,
        ),
      );
      charts++;
    }
    for (final col in medCard) {
      if (charts >= 4) break;
      widgets.add(
        WidgetSpec(
          title: '${prefix(sheet.name)}Rows by $col',
          type: WidgetType.bar,
          sheet: sheet.name,
          groupBy: col,
        ),
      );
      charts++;
    }

    final primaryCategory = [...medCard, ...lowCard].firstOrNull;
    if (numeric.isNotEmpty && primaryCategory != null) {
      final numCol = numeric.first;
      widgets.add(
        WidgetSpec(
          title: '${prefix(sheet.name)}Total $numCol by $primaryCategory',
          type: WidgetType.bar,
          sheet: sheet.name,
          groupBy: primaryCategory,
          measure: Measure.sum,
          measureColumn: numCol,
        ),
      );
    }

    if (lowCard.length >= 2 || (medCard.isNotEmpty && lowCard.isNotEmpty)) {
      final group = medCard.isNotEmpty ? medCard.first : lowCard.first;
      final split = medCard.isNotEmpty ? lowCard.first : lowCard[1];
      widgets.add(
        WidgetSpec(
          title: '${prefix(sheet.name)}Rows by $group and $split',
          type: WidgetType.bar,
          sheet: sheet.name,
          groupBy: group,
          splitBy: split,
        ),
      );
    }

    widgets.add(
      WidgetSpec(
        title: sheet.name,
        type: WidgetType.table,
        sheet: sheet.name,
      ),
    );
  }

  return DashboardConfig(widgets: widgets);
}
