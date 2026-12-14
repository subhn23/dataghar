import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/normalize.dart';
import '../../data/dashboard/dashboard.dart';
import 'charts.dart';
import 'dashboard_cubit.dart';
import 'widget_editor.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<DashboardCubit>();
    final state = cubit.state;
    return Scaffold(
      appBar: AppBar(title: Text(cubit.dashboard.name)),
      floatingActionButton: state == null
          ? null
          : FloatingActionButton.extended(
              onPressed: () => editWidget(context),
              icon: const Icon(Icons.add),
              label: const Text('Add widget'),
            ),
      body: state == null
          ? const Center(child: CircularProgressIndicator())
          : state.config.widgets.isEmpty
          ? const Center(child: Text('Add a widget to begin.'))
          : LayoutBuilder(
              builder: (context, box) {
                // As many columns of cards as fit at a readable width.
                final columns = (box.maxWidth / 420).floor().clamp(1, 4);
                final width =
                    (box.maxWidth - 32 - (columns - 1) * 12) / columns;
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      for (final (i, spec) in state.config.widgets.indexed)
                        SizedBox(
                          width: spec.type == WidgetType.table
                              ? box.maxWidth - 32
                              : width,
                          child: _WidgetCard(
                            key: ValueKey((i, spec)),
                            index: i,
                            spec: spec,
                            result: state.results[i],
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

class _WidgetCard extends StatefulWidget {
  const _WidgetCard({
    super.key,
    required this.index,
    required this.spec,
    required this.result,
  });

  final int index;
  final WidgetSpec spec;
  final WidgetResult result;

  @override
  State<_WidgetCard> createState() => _WidgetCardState();
}

class _WidgetCardState extends State<_WidgetCard> {
  bool _numbers = false;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DashboardCubit>();
    final spec = widget.spec;
    final result = widget.result;
    final scheme = Theme.of(context).colorScheme;
    final isTile = spec.type == WidgetType.tile;
    return Card(
      color: isTile ? scheme.primaryContainer : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    spec.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isTile ? scheme.onPrimaryContainer : null,
                    ),
                  ),
                ),
                if (result.series.isNotEmpty)
                  IconButton(
                    tooltip: _numbers ? 'Show chart' : 'Show numbers',
                    icon: Icon(_numbers ? Icons.bar_chart : Icons.table_rows),
                    onPressed: () => setState(() => _numbers = !_numbers),
                  ),
                PopupMenuButton<void Function()>(
                  tooltip: 'Widget options',
                  iconColor: isTile ? scheme.onPrimaryContainer : null,
                  onSelected: (action) => action(),
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: () => editWidget(context, index: widget.index),
                      child: const Text('Edit'),
                    ),
                    PopupMenuItem(
                      value: () => cubit.move(widget.index, -1),
                      child: const Text('Move earlier'),
                    ),
                    PopupMenuItem(
                      value: () => cubit.move(widget.index, 1),
                      child: const Text('Move later'),
                    ),
                    PopupMenuItem(
                      value: () => cubit.remove(widget.index),
                      child: const Text('Remove'),
                    ),
                  ],
                ),
              ],
            ),
            if (spec.filters.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    for (final entry in spec.filters.entries)
                      Chip(
                        visualDensity: VisualDensity.compact,
                        label: Text('${entry.key}: ${entry.value.length}'),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            _content(context),
            if (result.ignored > 0)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  '${result.ignored} rows without a number are left out.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isTile
                        ? scheme.onPrimaryContainer
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final result = widget.result;
    final scheme = Theme.of(context).colorScheme;
    if (result.error case final error?) return Text(error);
    switch (widget.spec.type) {
      case WidgetType.tile:
        return Text(
          formatNumber(result.total ?? 0),
          style: Theme.of(context).textTheme.displayMedium?.copyWith(
            color: scheme.onPrimaryContainer,
            fontWeight: FontWeight.w700,
          ),
        );
      case WidgetType.table:
        return _Table(result);
      case WidgetType.bar:
      case WidgetType.pie:
        if (result.groups.isEmpty) return const Text('No rows match.');
        if (widget.spec.type == WidgetType.pie) return Pie(result);
        return _numbers && result.series.isNotEmpty
            ? SplitTable(result)
            : Bars(result);
    }
  }
}

class _Table extends StatelessWidget {
  const _Table(this.result);

  static const limit = 25;

  final WidgetResult result;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: [for (final c in result.columns) DataColumn(label: Text(c))],
          rows: [
            for (final row in result.rows.take(limit))
              DataRow(
                cells: [
                  for (final c in result.columns)
                    DataCell(Text(displayValue(row[c]))),
                ],
              ),
          ],
        ),
      ),
      Text(
        result.matched > limit
            ? 'First $limit of ${result.matched} rows'
            : '${result.matched} rows',
      ),
    ],
  );
}
