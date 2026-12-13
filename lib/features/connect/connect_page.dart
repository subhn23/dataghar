import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'connect_cubit.dart';

/// Trial screen for the direct connection. It sends text only; datasets come
/// with the next milestone.
class ConnectPage extends StatelessWidget {
  const ConnectPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<ConnectCubit>();
    return Scaffold(
      appBar: AppBar(title: const Text('Connect devices (trial)')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: switch (cubit.state) {
            ConnectIdle(:final error) => [
              const Text(
                'Both devices must be on the same network. Press Start on one '
                'and Join on the other.',
              ),
              if (error != null) _Error(error),
              const SizedBox(height: 16),
              FilledButton(onPressed: cubit.start, child: const Text('Start')),
              const SizedBox(height: 8),
              OutlinedButton(onPressed: cubit.join, child: const Text('Join')),
            ],
            ConnectJoining(:final error) => [
              _Paste(
                label: 'Code from the other device',
                onSubmit: cubit.submitOffer,
              ),
              if (error != null) _Error(error),
            ],
            ConnectWorking() => const [
              Center(child: CircularProgressIndicator()),
            ],
            ConnectExchanging(
              :final code,
              :final needsReply,
              :final confirmation,
              :final error,
            ) =>
              [
                Text(
                  needsReply
                      ? '1. Copy this code to the other device.'
                      : 'Copy this reply back to the first device.',
                ),
                const SizedBox(height: 8),
                _Code(code),
                if (needsReply) ...[
                  const SizedBox(height: 24),
                  const Text('2. Paste the reply it gives you.'),
                  _Paste(label: 'Reply code', onSubmit: cubit.submitReply),
                ],
                if (confirmation != null)
                  Text('Waiting. Confirmation number: $confirmation'),
                if (error != null) _Error(error),
              ],
            ConnectConnected(:final confirmation, :final log) => [
              Text(
                'Connected. Check that both devices show $confirmation.',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              _Paste(label: 'Message', onSubmit: cubit.send, button: 'Send'),
              for (final line in log) Text(line),
            ],
            ConnectLost() => [
              const Text('The connection closed or could not be made.'),
              FilledButton(
                onPressed: cubit.start,
                child: const Text('Start again'),
              ),
              OutlinedButton(onPressed: cubit.join, child: const Text('Join')),
            ],
          },
        ),
      ),
    );
  }
}

class _Error extends StatelessWidget {
  const _Error(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Text(
    message,
    style: TextStyle(color: Theme.of(context).colorScheme.error),
  );
}

class _Code extends StatelessWidget {
  const _Code(this.code);

  final String code;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SelectableText(code, maxLines: 4),
      FilledButton.icon(
        icon: const Icon(Icons.copy),
        label: const Text('Copy'),
        onPressed: () => Clipboard.setData(ClipboardData(text: code)),
      ),
    ],
  );
}

class _Paste extends StatefulWidget {
  const _Paste({
    required this.label,
    required this.onSubmit,
    this.button = 'Continue',
  });

  final String label;
  final String button;
  final void Function(String) onSubmit;

  @override
  State<_Paste> createState() => _PasteState();
}

class _PasteState extends State<_Paste> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit() {
    widget.onSubmit(_text.text);
    if (widget.button == 'Send') _text.clear();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      TextField(
        controller: _text,
        decoration: InputDecoration(labelText: widget.label),
        onSubmitted: (_) => _submit(),
      ),
      const SizedBox(height: 8),
      FilledButton(onPressed: _submit, child: Text(widget.button)),
    ],
  );
}
