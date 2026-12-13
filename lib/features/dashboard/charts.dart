import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/dashboard/dashboard.dart';

// A categorical order checked for colour-blind separation, per theme.
const _light = [
  Color(0xff257de0),
  Color(0xfff47230),
  Color(0xff00b894),
  Color(0xfff2a600),
  Color(0xffee7fac),
  Color(0xff008a17),
  Color(0xff6a4ce2),
  Color(0xffec4647),
];
const _dark = [
  Color(0xff338ced),
  Color(0xffe76624),
  Color(0xff00a888),
  Color(0xffd28e05),
  Color(0xffe24d8b),
  Color(0xff0aac23),
  Color(0xff9887ef),
  Color(0xffeb6263),
];

/// "Other" is grey, so it never looks like one more value.
Color _colour(BuildContext context, int index, {bool other = false}) {
  final theme = Theme.of(context);
  if (other) return theme.colorScheme.outline;
  final colours = theme.brightness == Brightness.dark ? _dark : _light;
  return colours[index % colours.length];
}

String formatNumber(double value) {
  if (value == value.truncateToDouble()) return value.toStringAsFixed(0);
  return value.toStringAsFixed(2);
}

class _Legend extends StatelessWidget {
  const _Legend(this.entries);

  final List<(Color, String)> entries;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 12,
    runSpacing: 4,
    children: [
      for (final (colour, label) in entries)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 10, height: 10, color: colour),
            const SizedBox(width: 4),
            Flexible(child: Text(label)),
          ],
        ),
    ],
  );
}

/// Horizontal bars, so that long names stay readable.
class Bars extends StatelessWidget {
  const Bars(this.result, {super.key});

  final WidgetResult result;

  @override
  Widget build(BuildContext context) {
    final split = result.series.isNotEmpty;
    final largest = result.groups.fold(
      0.0,
      (max, g) => g.value.abs() > max ? g.value.abs() : max,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (split) ...[
          _Legend([
            for (final (i, s) in result.series.indexed)
              (_colour(context, i, other: s.key == null), s.label),
          ]),
          const SizedBox(height: 8),
        ],
        for (final group in result.groups) ...[
          Row(
            children: [
              Expanded(child: Text(group.label)),
              // Negative totals are drawn by size; the sign is in the number.
              Text(formatNumber(group.value)),
            ],
          ),
          const SizedBox(height: 2),
          LayoutBuilder(
            builder: (context, box) {
              final width = largest == 0
                  ? 0.0
                  : box.maxWidth * group.value.abs() / largest;
              return Align(
                alignment: Alignment.centerLeft,
                child: ClipRRect(
                  borderRadius: const BorderRadius.horizontal(
                    right: Radius.circular(4),
                  ),
                  child: SizedBox(
                    width: width,
                    height: 12,
                    child: split && group.value > 0
                        ? _Segments(group, result.series)
                        : ColoredBox(color: _colour(context, 0)),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _Segments extends StatelessWidget {
  const _Segments(this.group, this.series);

  final Group group;
  final List<Series> series;

  @override
  Widget build(BuildContext context) {
    final present = [
      for (final (i, value) in group.parts.indexed)
        if (value > 0) (i, value),
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (n, (i, value)) in present.indexed)
          Expanded(
            flex: (value / group.value * 10000).round().clamp(1, 10000),
            child: Tooltip(
              message:
                  '${group.label} · ${series[i].label}: ${formatNumber(value)}',
              child: Container(
                margin: EdgeInsets.only(left: n == 0 ? 0 : 2),
                color: _colour(context, i, other: series[i].key == null),
              ),
            ),
          ),
      ],
    );
  }
}

/// The numbers behind a split bar chart.
class SplitTable extends StatelessWidget {
  const SplitTable(this.result, {super.key});

  final WidgetResult result;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: DataTable(
      columns: [
        const DataColumn(label: Text('')),
        for (final s in result.series)
          DataColumn(label: Text(s.label), numeric: true),
        const DataColumn(label: Text('Total'), numeric: true),
      ],
      rows: [
        for (final g in result.groups)
          DataRow(
            cells: [
              DataCell(Text(g.label)),
              for (final part in g.parts) DataCell(Text(formatNumber(part))),
              DataCell(Text(formatNumber(g.value))),
            ],
          ),
      ],
    ),
  );
}

class Pie extends StatelessWidget {
  const Pie(this.result, {super.key});

  final WidgetResult result;

  @override
  Widget build(BuildContext context) {
    final groups = result.groups;
    if (groups.any((g) => g.value < 0)) {
      return const Text('A pie cannot show negative values. Use a bar chart.');
    }
    final total = groups.fold(0.0, (sum, g) => sum + g.value);
    if (total == 0) return const Text('Nothing to show.');
    Color colour(int i) =>
        _colour(context, groups[i].slot ?? 0, other: groups[i].slot == null);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 180,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 40,
              sections: [
                for (final (i, g) in groups.indexed)
                  PieChartSectionData(
                    value: g.value,
                    color: colour(i),
                    showTitle: false,
                    radius: 45,
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        _Legend([
          for (final (i, g) in groups.indexed)
            (
              colour(i),
              '${g.label}: ${formatNumber(g.value)} '
                  '(${(g.value / total * 100).round()}%)',
            ),
        ]),
      ],
    );
  }
}
