import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/data_repository.dart';
import '../../core/normalize.dart';
import '../../data/spreadsheet/workbook.dart';
import '../../data/spreadsheet/workbook_parser.dart';
import 'import_bloc.dart';

/// Picks a file, then opens the import screen for it.
Future<void> pickAndImport(BuildContext context, {String? datasetId}) async {
  final repository = context.read<DataRepository>();
  final navigator = Navigator.of(context);
  final messenger = ScaffoldMessenger.of(context);
  void say(String text) =>
      messenger.showSnackBar(SnackBar(content: Text(text)));
  try {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: supportedExtensions,
    );
    if (file == null) return;
    // Check the size before loading the whole file into memory.
    if ((await file.length() ?? 0) > maxFileBytes) {
      return say('The file is larger than 20 MB.');
    }
    final bytes = await file.readAsBytes();
    await navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) =>
              ImportBloc(repository, datasetId: datasetId)
                ..add(ImportEvent.filePicked(file.name, bytes)),
          child: const ImportPage(),
        ),
      ),
    );
  } catch (e) {
    say('Could not open the file: $e');
  }
}

class ImportPage extends StatelessWidget {
  const ImportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ImportBloc, ImportState>(
      builder: (context, state) => Scaffold(
        appBar: AppBar(title: const Text('Import')),
        floatingActionButton: state is ImportReview || state is ImportConflicts
            ? FloatingActionButton.extended(
                onPressed: () => context.read<ImportBloc>().add(
                  const ImportEvent.confirmed(),
                ),
                icon: const Icon(Icons.check),
                label: Text(state is ImportReview ? 'Import' : 'Update'),
              )
            : null,
        body: switch (state) {
          ImportWorking(:final message) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(message),
              ],
            ),
          ),
          ImportReview(:final workbook) => _Review(workbook),
          ImportConflicts(:final conflicts, :final useFile) => _Conflicts(
            conflicts,
            useFile,
          ),
          ImportDone(:final message) => _Result(message),
          ImportFailure(:final message) => _Result(message),
        },
      ),
    );
  }
}

class _Result extends StatelessWidget {
  const _Result(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: SingleChildScrollView(child: Text(message))),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    ),
  );
}

class _Review extends StatefulWidget {
  const _Review(this.workbook);

  final ParsedWorkbook workbook;

  @override
  State<_Review> createState() => _ReviewState();
}

class _ReviewState extends State<_Review> {
  late List<List<bool>> _keyable = _computeAll(widget.workbook);

  List<List<bool>> _computeAll(ParsedWorkbook workbook) => [
    for (final sheet in workbook.sheets)
      [for (var c = 0; c < sheet.columns.length; c++) canBeKey(sheet, c)],
  ];

  @override
  void didUpdateWidget(_Review oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldSheets = oldWidget.workbook.sheets;
    final newSheets = widget.workbook.sheets;
    if (oldSheets.length != newSheets.length) {
      _keyable = _computeAll(widget.workbook);
      return;
    }
    for (var s = 0; s < newSheets.length; s++) {
      final oldSheet = oldSheets[s];
      final newSheet = newSheets[s];
      if (identical(oldSheet, newSheet)) continue;
      if (!identical(oldSheet.rows, newSheet.rows) ||
          oldSheet.columns.length != newSheet.columns.length) {
        _keyable[s] = [
          for (var c = 0; c < newSheet.columns.length; c++)
            canBeKey(newSheet, c),
        ];
      } else {
        for (var c = 0; c < newSheet.columns.length; c++) {
          if (oldSheet.columns[c].kind != newSheet.columns[c].kind) {
            _keyable[s][c] = canBeKey(newSheet, c);
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ImportBloc>();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        Text('Check the columns, then import.'),
        for (final (s, sheet) in widget.workbook.sheets.indexed)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${sheet.name} · ${sheet.rows.length} rows',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  for (final (c, column) in sheet.columns.indexed)
                    Row(
                      children: [
                        Expanded(child: Text(column.name)),
                        DropdownButton<ColumnKind>(
                          value: column.kind,
                          onChanged: (kind) =>
                              bloc.add(ImportEvent.kindChanged(s, c, kind!)),
                          items: [
                            for (final kind in ColumnKind.values)
                              DropdownMenuItem(
                                value: kind,
                                child: Text(kind.name),
                              ),
                          ],
                        ),
                      ],
                    ),
                  const SizedBox(height: 8),
                  const Text(
                    'Key column (identifies a row when you update from a file)',
                  ),
                  DropdownButton<int>(
                    isExpanded: true,
                    value: sheet.keyColumn ?? -1,
                    onChanged: (c) =>
                        bloc.add(ImportEvent.keyChanged(s, c == -1 ? null : c)),
                    items: [
                      const DropdownMenuItem(value: -1, child: Text('None')),
                      for (final (c, column) in sheet.columns.indexed)
                        if (_keyable[s][c])
                          DropdownMenuItem(value: c, child: Text(column.name)),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Conflicts extends StatelessWidget {
  const _Conflicts(this.conflicts, this.useFile);

  final List<Conflict> conflicts;
  final Set<String> useFile;

  String _show(Object? value) =>
      value == null ? '(blank)' : displayValue(value);

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ImportBloc>();
    final all = {for (final c in conflicts) c.id};
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'You edited these cells in the app, and the file differs. '
            'Tick a cell to take the value from the file.',
          ),
        ),
        CheckboxListTile(
          title: const Text('Take all from the file'),
          value: useFile.length == all.length,
          onChanged: (on) =>
              bloc.add(ImportEvent.conflictsChosen(all, useFile: on!)),
        ),
        const Divider(),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 96),
            itemCount: conflicts.length,
            itemBuilder: (context, i) {
              final c = conflicts[i];
              return CheckboxListTile(
                title: Text('${c.sheetName} · ${c.rowKey} · ${c.columnName}'),
                subtitle: Text(
                  'Yours: ${_show(c.mine)}\nFile: ${_show(c.theirs)}',
                ),
                value: useFile.contains(c.id),
                onChanged: (on) =>
                    bloc.add(ImportEvent.conflictsChosen({c.id}, useFile: on!)),
              );
            },
          ),
        ),
      ],
    );
  }
}
