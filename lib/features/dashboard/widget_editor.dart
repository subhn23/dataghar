import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/normalize.dart';
import '../../data/dashboard/dashboard.dart';
import '../search/dialogs.dart';
import 'dashboard_cubit.dart';

/// Opens the editor for a new widget, or for the one at [index].
Future<void> editWidget(BuildContext context, {int? index}) async {
  final cubit = context.read<DashboardCubit>();
  final state = cubit.state!;
  if (state.data.isEmpty) return;
  final spec = await Navigator.of(context).push<WidgetSpec>(
    MaterialPageRoute(
      builder: (_) => WidgetEditor(
        data: state.data,
        initial: index == null ? null : state.config.widgets[index],
      ),
    ),
  );
  if (spec != null) await cubit.put(spec, index: index);
}

class WidgetEditor extends StatefulWidget {
  const WidgetEditor({super.key, required this.data, this.initial});

  final Map<String, SheetData> data;
  final WidgetSpec? initial;

  @override
  State<WidgetEditor> createState() => _WidgetEditorState();
}

class _WidgetEditorState extends State<WidgetEditor> {
  late WidgetSpec _spec =
      widget.initial ??
      WidgetSpec(
        title: '',
        type: WidgetType.bar,
        sheet: widget.data.keys.first,
      );
  late final _title = TextEditingController(text: _spec.title);

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  /// The title used when the user leaves it blank.
  String get _suggested {
    final measure = switch (_spec.measure) {
      Measure.count => 'Rows',
      Measure.sum => 'Total ${_spec.measureColumn ?? ''}',
      Measure.average => 'Average ${_spec.measureColumn ?? ''}',
    };
    return switch (_spec.type) {
      WidgetType.tile => measure,
      WidgetType.table => _spec.sheet,
      _ => [
        '$measure by ${_spec.groupBy ?? ''}',
        if (_spec.splitBy != null && _spec.type == WidgetType.bar)
          'and ${_spec.splitBy}',
      ].join(' '),
    };
  }

  Widget _choose<T>(
    String label,
    T value,
    Map<T, String> options,
    void Function(T) onChanged,
  ) => InputDecorator(
    decoration: InputDecoration(labelText: label),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<T>(
        isExpanded: true,
        isDense: true,
        value: options.containsKey(value) ? value : null,
        items: [
          for (final o in options.entries)
            DropdownMenuItem(value: o.key, child: Text(o.value)),
        ],
        onChanged: (v) => setState(() => onChanged(v as T)),
      ),
    ),
  );

  Future<void> _filter(String column) async {
    final data = widget.data[_spec.sheet]!;
    final values = <String, String>{};
    for (final row in data.rows) {
      values.putIfAbsent(
        normalize(row[column], data.columns[column]!),
        () => displayValue(row[column]).trim(),
      );
    }
    final picked = await pickMany(
      context,
      title: column,
      options: Map.fromEntries(
        values.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
      ),
      selected: {...?_spec.filters[column]},
    );
    if (picked == null || !mounted) return;
    final filters = {..._spec.filters};
    picked.isEmpty ? filters.remove(column) : filters[column] = picked.toList();
    setState(() => _spec = _spec.copyWith(filters: filters));
  }

  @override
  Widget build(BuildContext context) {
    final columns = widget.data[_spec.sheet]?.columns.keys.toList() ?? const [];
    final options = {for (final c in columns) c: c};
    final type = _spec.type;
    final grouped = type == WidgetType.bar || type == WidgetType.pie;
    final measured = type != WidgetType.table;
    final complete =
        (!grouped || columns.contains(_spec.groupBy)) &&
        (!measured ||
            _spec.measure == Measure.count ||
            columns.contains(_spec.measureColumn));
    return Scaffold(
      appBar: AppBar(title: const Text('Widget')),
      floatingActionButton: complete
          ? FloatingActionButton.extended(
              onPressed: () {
                final title = _title.text.trim();
                Navigator.pop(
                  context,
                  _spec.copyWith(title: title.isEmpty ? _suggested : title),
                );
              },
              icon: const Icon(Icons.check),
              label: const Text('Done'),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
          _choose<WidgetType>(
            'Type',
            type,
            const {
              WidgetType.tile: 'Count tile',
              WidgetType.bar: 'Bar chart',
              WidgetType.pie: 'Pie chart',
              WidgetType.table: 'Filtered table',
            },
            // An average is not a share of anything, so it has no pie.
            (v) => _spec = _spec.copyWith(
              type: v,
              measure: v == WidgetType.pie && _spec.measure == Measure.average
                  ? Measure.count
                  : _spec.measure,
            ),
          ),
          if (widget.data.length > 1)
            _choose<String>(
              'Sheet',
              _spec.sheet,
              {for (final s in widget.data.keys) s: s},
              // Columns belong to the sheet, so start over.
              (v) => _spec = WidgetSpec(title: '', type: type, sheet: v),
            ),
          if (grouped)
            _choose<String?>('Group by', _spec.groupBy, options, (v) {
              _spec = _spec.copyWith(
                groupBy: v,
                splitBy: v == _spec.splitBy ? null : _spec.splitBy,
              );
            }),
          if (measured)
            _choose<Measure>('Measure', _spec.measure, {
              Measure.count: 'Count rows',
              Measure.sum: 'Sum',
              if (type != WidgetType.pie) Measure.average: 'Average',
            }, (v) => _spec = _spec.copyWith(measure: v)),
          if (measured && _spec.measure != Measure.count)
            _choose<String?>(
              'Of column',
              _spec.measureColumn,
              options,
              (v) => _spec = _spec.copyWith(measureColumn: v),
            ),
          if (type == WidgetType.bar && _spec.measure != Measure.average)
            _choose<String?>('Split by', _spec.splitBy, {
              null: 'Nothing',
              for (final c in columns)
                if (c != _spec.groupBy) c: c,
            }, (v) => _spec = _spec.copyWith(splitBy: v)),
          TextField(
            controller: _title,
            decoration: InputDecoration(
              labelText: 'Title',
              hintText: _suggested,
            ),
          ),
          const SizedBox(height: 16),
          const Text('Only include rows where'),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final entry in _spec.filters.entries)
                InputChip(
                  label: Text('${entry.key}: ${entry.value.length}'),
                  onPressed: () => _filter(entry.key),
                  onDeleted: () => setState(
                    () => _spec = _spec.copyWith(
                      filters: {..._spec.filters}..remove(entry.key),
                    ),
                  ),
                ),
              PopupMenuButton<String>(
                tooltip: 'Add filter',
                onSelected: _filter,
                itemBuilder: (_) => [
                  for (final c in columns)
                    PopupMenuItem(value: c, child: Text(c)),
                ],
                child: const Chip(
                  avatar: Icon(Icons.filter_list),
                  label: Text('Filter'),
                ),
              ),
            ],
          ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
