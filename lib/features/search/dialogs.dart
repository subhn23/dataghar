import 'package:material_ui/material_ui.dart';

/// Checkboxes over [options] (value to label). Returns null if cancelled.
Future<Set<String>?> pickMany(
  BuildContext context, {
  required String title,
  required Map<String, String> options,
  required Set<String> selected,
}) => showDialog<Set<String>>(
  context: context,
  builder: (_) =>
      _PickMany(title: title, options: options, selected: {...selected}),
);

class _PickMany extends StatefulWidget {
  const _PickMany({
    required this.title,
    required this.options,
    required this.selected,
  });

  final String title;
  final Map<String, String> options;
  final Set<String> selected;

  @override
  State<_PickMany> createState() => _PickManyState();
}

class _PickManyState extends State<_PickMany> {
  String _find = '';

  @override
  Widget build(BuildContext context) {
    final shown = widget.options.entries
        .where((o) => o.value.toLowerCase().contains(_find.toLowerCase()))
        .toList();
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 360,
        height: 400,
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(labelText: 'Find'),
              onChanged: (text) => setState(() => _find = text),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: shown.length,
                itemBuilder: (context, i) => CheckboxListTile(
                  title: Text(
                    shown[i].value.isEmpty ? '(blank)' : shown[i].value,
                  ),
                  value: widget.selected.contains(shown[i].key),
                  onChanged: (on) => setState(
                    () => on!
                        ? widget.selected.add(shown[i].key)
                        : widget.selected.remove(shown[i].key),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, <String>{}),
          child: const Text('Clear'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, widget.selected),
          child: const Text('Apply'),
        ),
      ],
    );
  }
}

Future<String?> askName(
  BuildContext context,
  String title, {
  String initial = '',
}) {
  return showDialog<String>(
    context: context,
    builder: (context) => _AskNameDialog(title: title, initial: initial),
  );
}

class _AskNameDialog extends StatefulWidget {
  const _AskNameDialog({required this.title, required this.initial});

  final String title;
  final String initial;

  @override
  State<_AskNameDialog> createState() => _AskNameDialogState();
}

class _AskNameDialogState extends State<_AskNameDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _done() {
    final name = _controller.text.trim();
    if (name.isNotEmpty) Navigator.pop(context, name);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: TextField(
      controller: _controller,
      autofocus: true,
      decoration: const InputDecoration(labelText: 'Name'),
      onSubmitted: (_) => _done(),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: _done, child: const Text('Save')),
    ],
  );
}
