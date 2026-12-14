import 'package:material_ui/material_ui.dart';

import '../../core/normalize.dart';
import '../../data/data_repository.dart';
import '../../data/db/database.dart';
import '../../data/spreadsheet/workbook.dart';

/// The value to store for what the user typed.
/// Throws [FormatException] if it does not fit the column's kind.
Object? parseInput(String text, ColumnKind kind) {
  if (text.trim().isEmpty) return null;
  switch (kind) {
    case ColumnKind.number:
      final number = num.tryParse(text.trim());
      if (number == null || !number.isFinite) {
        throw const FormatException('Enter a number');
      }
      return number;
    case ColumnKind.boolean:
      return switch (text.trim().toLowerCase()) {
        'true' || 'yes' => true,
        'false' || 'no' => false,
        _ => throw const FormatException('Enter true or false'),
      };
    case ColumnKind.date:
      final value = text.trim();
      final parsed = DateTime.tryParse(value);
      // tryParse rolls 2026-02-31 over to March, so compare the parts back.
      if (parsed == null ||
          !value.startsWith(parsed.toIso8601String().substring(0, 10))) {
        throw const FormatException('Enter a date as YYYY-MM-DD');
      }
      return value;
    case ColumnKind.text:
    case ColumnKind.code:
      return text;
  }
}

class EditPage extends StatefulWidget {
  const EditPage({
    super.key,
    required this.repository,
    required this.recordId,
    required this.columns,
    required this.keyColumnId,
    required this.values,
  });

  final DataRepository repository;
  final String recordId;
  final List<SheetColumn> columns;
  final String? keyColumnId;
  final Map<String, Object?> values;

  @override
  State<EditPage> createState() => _EditPageState();
}

class _EditPageState extends State<EditPage> {
  final _form = GlobalKey<FormState>();
  late final _text = {
    for (final c in widget.columns)
      c.id: TextEditingController(text: displayValue(widget.values[c.id])),
  };

  @override
  void dispose() {
    for (final controller in _text.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final edits = {
      for (final c in widget.columns)
        // Untouched fields keep their stored value and type.
        if (_text[c.id]!.text != displayValue(widget.values[c.id]))
          c.id: parseInput(_text[c.id]!.text, ColumnKind.values[c.kind]),
    };
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await widget.repository.editRecord(widget.recordId, edits);
      navigator.pop(true);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Could not save: $e')));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Edit row')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: _save,
      icon: const Icon(Icons.check),
      label: const Text('Save'),
    ),
    body: Form(
      key: _form,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              children: [
                for (final c in widget.columns)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TextFormField(
                      controller: _text[c.id],
                      readOnly: c.id == widget.keyColumnId,
                      decoration: InputDecoration(
                        labelText: c.name,
                        helperText: c.id == widget.keyColumnId
                            ? 'Key column: identifies the row, so it is fixed'
                            : null,
                      ),
                      validator: (text) {
                        if (text == displayValue(widget.values[c.id])) {
                          return null;
                        }
                        try {
                          parseInput(text!, ColumnKind.values[c.kind]);
                          return null;
                        } on FormatException catch (e) {
                          return e.message;
                        }
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
