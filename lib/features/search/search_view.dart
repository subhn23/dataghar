import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/normalize.dart';
import '../../data/search/search.dart';
import 'dialogs.dart';
import 'edit_page.dart';
import 'search_cubit.dart';

class SearchView extends StatefulWidget {
  const SearchView({super.key});

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView>
    with AutomaticKeepAliveClientMixin {
  final _query = TextEditingController();
  Timer? _debounce;

  // Keeps the search when switching sheet tabs.
  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _typed(String text) {
    _debounce?.cancel();
    final cubit = context.read<SearchCubit>();
    _debounce = Timer(
      const Duration(milliseconds: 250),
      () => cubit.setQuery(text),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return BlocConsumer<SearchCubit, SearchState?>(
      // A saved view replaces the query text.
      listenWhen: (before, after) =>
          before?.config.query != after?.config.query,
      listener: (context, state) {
        if (_debounce?.isActive ?? false) return;
        if (_query.text != state!.config.query) {
          _query.text = state.config.query;
        }
      },
      builder: (context, state) {
        if (state == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: TextField(
                controller: _query,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  labelText: 'Search',
                ),
                onChanged: _typed,
              ),
            ),
            _Toolbar(state),
            Expanded(child: _Results(state)),
            _Pager(state),
          ],
        );
      },
    );
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar(this.state);

  final SearchState state;

  Future<void> _pickColumns(BuildContext context) async {
    final cubit = context.read<SearchCubit>();
    final picked = await pickMany(
      context,
      title: 'Search in (none ticked: all)',
      options: {for (final c in state.columns) c.column.id: c.label},
      selected: state.config.queryColumns.toSet(),
    );
    if (picked == null) return;
    await cubit.apply(state.config.copyWith(queryColumns: picked.toList()));
  }

  Future<void> _filter(BuildContext context, ViewColumn column) async {
    final cubit = context.read<SearchCubit>();
    final id = column.column.id;
    final values = await cubit.repository.distinctValues(column.column);
    if (!context.mounted) return;
    final sorted = values.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final picked = await pickMany(
      context,
      title: column.label,
      options: Map.fromEntries(sorted),
      selected: {...?state.config.filters[id]},
    );
    if (picked == null) return;
    final filters = {...state.config.filters};
    picked.isEmpty ? filters.remove(id) : filters[id] = picked.toList();
    await cubit.apply(state.config.copyWith(filters: filters));
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SearchCubit>();
    final config = state.config;
    final filtered = [
      for (final c in state.columns)
        if (config.filters.containsKey(c.column.id)) c,
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ActionChip(
            label: Text(
              config.queryColumns.isEmpty
                  ? 'All columns'
                  : '${config.queryColumns.length} columns',
            ),
            onPressed: () => _pickColumns(context),
          ),
          for (final column in filtered)
            InputChip(
              label: Text(
                '${column.label}: ${config.filters[column.column.id]!.length}',
              ),
              onPressed: () => _filter(context, column),
              onDeleted: () => cubit.apply(
                config.copyWith(
                  filters: {...config.filters}..remove(column.column.id),
                ),
              ),
            ),
          PopupMenuButton<ViewColumn>(
            tooltip: 'Add filter',
            onSelected: (column) => _filter(context, column),
            itemBuilder: (_) => [
              for (final c in state.columns)
                PopupMenuItem(value: c, child: Text(c.label)),
            ],
            child: const Chip(
              avatar: Icon(Icons.filter_list),
              label: Text('Filter'),
            ),
          ),
          if (state.linkable.isNotEmpty)
            PopupMenuButton<String>(
              tooltip: 'Show fields from another sheet',
              // Filters on the previous linked sheet no longer apply.
              onSelected: (id) => cubit.apply(
                ViewConfig(
                  linkedSheetId: id.isEmpty ? null : id,
                  query: config.query,
                ),
              ),
              itemBuilder: (_) => [
                const PopupMenuItem(value: '', child: Text('No linked sheet')),
                for (final s in state.linkable)
                  PopupMenuItem(value: s.id, child: Text(s.name)),
              ],
              child: Chip(
                avatar: const Icon(Icons.link),
                label: Text(
                  state.linkable
                          .where((s) => s.id == config.linkedSheetId)
                          .firstOrNull
                          ?.name ??
                      'Link sheet',
                ),
              ),
            ),
          ActionChip(
            avatar: const Icon(Icons.bookmark_add_outlined),
            label: const Text('Save view'),
            onPressed: () async {
              final name = await askName(context, 'Save view');
              if (name != null) await cubit.saveView(name);
            },
          ),
          for (final view in state.views)
            InputChip(
              avatar: const Icon(Icons.bookmark),
              label: Text(view.name),
              onPressed: () => cubit.openView(view),
              onDeleted: () => cubit.deleteView(view.id),
              deleteButtonTooltipMessage: 'Delete view',
            ),
        ],
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results(this.state);

  final SearchState state;

  Future<void> _edit(BuildContext context, String recordId) async {
    final cubit = context.read<SearchCubit>();
    final navigator = Navigator.of(context);
    final values = (await cubit.repository.valuesOf([recordId]))[recordId]!;
    final sheets = await cubit.repository.sheets(cubit.sheet.datasetId);
    final saved = await navigator.push<bool>(
      MaterialPageRoute(
        builder: (_) => EditPage(
          repository: cubit.repository,
          recordId: recordId,
          columns: [
            for (final c in state.columns)
              if (!c.linked) c.column,
          ],
          keyColumnId: sheets
              .firstWhere((s) => s.id == cubit.sheet.id)
              .keyColumnId,
          values: values,
        ),
      ),
    );
    if (saved ?? false) await cubit.refresh();
  }

  @override
  Widget build(BuildContext context) {
    if (state.rows.isEmpty) return const Center(child: Text('No rows match.'));
    return SingleChildScrollView(
      key: ValueKey(state.offset),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          showCheckboxColumn: false,
          columns: [
            for (final c in state.columns) DataColumn(label: Text(c.label)),
          ],
          rows: [
            for (final row in state.rows)
              DataRow(
                onSelectChanged: (_) => _edit(context, row.recordId),
                cells: [
                  for (final value in row.cells)
                    DataCell(Text(displayValue(value))),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _Pager extends StatelessWidget {
  const _Pager(this.state);

  final SearchState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SearchCubit>();
    final end = state.offset + state.rows.length;
    final of = state.matched == state.total
        ? '${state.total}'
        : '${state.matched} (${state.total} rows)';
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          tooltip: 'Previous page',
          icon: const Icon(Icons.chevron_left),
          onPressed: state.offset == 0
              ? null
              : () => cubit.showPage(state.offset - SearchCubit.pageSize),
        ),
        Text('${state.matched == 0 ? 0 : state.offset + 1}–$end of $of'),
        IconButton(
          tooltip: 'Next page',
          icon: const Icon(Icons.chevron_right),
          onPressed: end >= state.matched ? null : () => cubit.showPage(end),
        ),
      ],
    );
  }
}
