import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../data/connect/discovery.dart';
import '../../data/db/database.dart';
import 'connect_cubit.dart';
import 'scan_page.dart';

class ConnectPage extends StatelessWidget {
  const ConnectPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<ConnectCubit>();
    return Scaffold(
      appBar: AppBar(title: const Text('Connect')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: switch (cubit.state) {
            ConnectIdle(:final error, :final nearby) => [
              if (canDiscover) ...[
                Text(
                  'Nearby devices',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                if (nearby.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Looking for DataGhar on your Wi-Fi…',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  for (final device in nearby)
                    Card(
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.primaryContainer,
                          child: Icon(
                            device.platform == 'android'
                                ? Icons.phone_android
                                : Icons.computer,
                            color: Theme.of(
                              context,
                            ).colorScheme.onPrimaryContainer,
                          ),
                        ),
                        title: Text(device.name),
                        subtitle: const Text('Tap to connect'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => cubit.connectTo(device),
                      ),
                    ),
                const Divider(height: 32),
              ],
              const Text(
                'Both devices must be on the same network. '
                'Show QR on one device and Scan QR on the other.',
              ),
              if (error != null) ...[const SizedBox(height: 12), _Error(error)],
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: cubit.start,
                icon: const Icon(Icons.qr_code_2),
                label: const Text('Show QR'),
              ),
              const SizedBox(height: 12),
              FilledButton.tonalIcon(
                onPressed: () async {
                  if (!canScan) {
                    cubit.join();
                    return;
                  }
                  final code = await Navigator.of(context).push<String>(
                    MaterialPageRoute(builder: (_) => const ScanPage()),
                  );
                  if (code == null) {
                    cubit.join();
                  } else {
                    cubit.submitOffer(code);
                  }
                },
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('Scan QR'),
              ),
            ],
            ConnectIncomingPair(:final peerName) => [
              Card(
                color: Theme.of(context).colorScheme.secondaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Icon(
                        Icons.devices,
                        size: 36,
                        color: Theme.of(
                          context,
                        ).colorScheme.onSecondaryContainer,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '$peerName wants to connect',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(
                            context,
                          ).colorScheme.onSecondaryContainer,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => cubit.answerPair(false),
                            child: const Text('Decline'),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            onPressed: () => cubit.answerPair(true),
                            child: const Text('Accept'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
            ConnectJoining(:final error) => [
              const Text('Scan or paste the DG1: code shown on the other device.'),
              _CodeInput(
                label: 'First code (starts with DG1:)',
                onCode: cubit.submitOffer,
              ),
              if (error != null) _Error(error),
            ],
            ConnectHosting(:final code, :final pin) => [
              Card(
                color: Theme.of(context).colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        'Scan this QR on the other device, then enter PIN:',
                        style: TextStyle(
                          color: Theme.of(
                            context,
                          ).colorScheme.onPrimaryContainer,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        pin,
                        style: Theme.of(context).textTheme.displayMedium
                            ?.copyWith(
                              color: Theme.of(
                                context,
                              ).colorScheme.onPrimaryContainer,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 8,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _Code(code),
            ],
            ConnectPinRequired(:final error) => [
              const Text('Enter the 4-digit PIN shown on the other device.'),
              const SizedBox(height: 12),
              _PinInput(onPin: cubit.submitPin),
              if (error != null) ...[const SizedBox(height: 12), _Error(error)],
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
                      ? '1. Show this QR (or copy the DG1: code) to the other device.'
                      : 'Show this reply QR (or copy the DG1: code) back to the first device.',
                ),
                _Code(code),
                if (needsReply) ...[
                  const SizedBox(height: 24),
                  const Text(
                    '2. Scan the reply QR from the other device (or paste its DG1: code).',
                  ),
                  _CodeInput(
                    label: 'Reply code (starts with DG1:)',
                    onCode: cubit.submitReply,
                  ),
                ],
                if (confirmation != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Waiting for the first device. Security number to compare '
                    'once connected: $confirmation',
                  ),
                ],
                if (error != null) _Error(error),
              ],
            ConnectConnected state => [_Connected(state)],
            ConnectLost(:final message) => [
              if (message != null)
                Card(
                  color: Theme.of(context).colorScheme.errorContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: Theme.of(context).colorScheme.onErrorContainer,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            message,
                            style: TextStyle(
                              color: Theme.of(
                                context,
                              ).colorScheme.onErrorContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                const Text('The connection closed or could not be made.'),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: cubit.start,
                icon: const Icon(Icons.qr_code_2),
                label: const Text('Show QR'),
              ),
              const SizedBox(height: 8),
              FilledButton.tonalIcon(
                onPressed: cubit.join,
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('Scan QR'),
              ),
            ],
          },
            ),
          ),
        ),
      ),
    );
  }
}

class _Connected extends StatefulWidget {
  const _Connected(this.state);

  final ConnectConnected state;

  @override
  State<_Connected> createState() => _ConnectedState();
}

class _ConnectedState extends State<_Connected> {
  String? _datasetId;
  bool _data = true;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ConnectCubit>();
    final state = widget.state;
    final transfer = state.transfer;
    final chosen = state.datasets.where((d) => d.id == _datasetId).firstOrNull;
    final busy = switch (transfer) {
      TransferIdle() || TransferDone() || TransferFailed() => false,
      _ => true,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Icon(
                Icons.verified_user_outlined,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Connected. Confirmation number: ${state.confirmation}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        CheckboxListTile(
          title: const Text('The other device shows the same number'),
          value: state.verified,
          onChanged: (v) => cubit.verify(v!),
        ),
        ..._status(context, cubit, state),
        if (state.verified && !busy) ...[
          const Divider(height: 32),
          if (state.datasets.isEmpty)
            const Text('There is nothing on this device to send yet.')
          else ...[
            DropdownButton<String>(
              isExpanded: true,
              hint: const Text('Choose a dataset to send'),
              value: chosen?.id,
              onChanged: (id) => setState(() => _datasetId = id),
              items: [
                for (final d in state.datasets)
                  DropdownMenuItem(value: d.id, child: Text(d.name)),
              ],
            ),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('With data')),
                ButtonSegment(value: false, label: Text('Setup only')),
              ],
              selected: {_data},
              onSelectionChanged: (s) => setState(() => _data = s.single),
            ),
            const SizedBox(height: 8),
            Text(
              _data
                  ? 'Rows, history, saved views and dashboards.'
                  : 'Sheet and column names, views and dashboards. No rows, '
                        'search text or filter values.',
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              icon: const Icon(Icons.send),
              label: const Text('Send'),
              onPressed: chosen == null
                  ? null
                  : () => cubit.send(chosen, data: _data),
            ),
          ],
        ],
      ],
    );
  }

  List<Widget> _status(
    BuildContext context,
    ConnectCubit cubit,
    ConnectConnected state,
  ) => switch (state.transfer) {
    TransferIdle() => const [],
    TransferWorking(:final label, :final fraction) => [
      Text(label),
      const SizedBox(height: 8),
      LinearProgressIndicator(value: fraction),
    ],
    TransferIncoming(:final offer) => [
      Text(
        'The other device wants to send "${offer.name}" '
        '(${offer.data ? 'with data' : 'setup only'}, ${_size(offer.bytes)}).',
      ),
      Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            onPressed: () => cubit.answerOffer(false),
            child: const Text('Decline'),
          ),
          FilledButton(
            onPressed: state.verified ? () => cubit.answerOffer(true) : null,
            child: const Text('Accept'),
          ),
        ],
      ),
    ],
    TransferReplace(:final name) => [
      Text(
        '"$name" is already on this device. Replacing it removes your edits, '
        'saved views and dashboards for it.',
      ),
      Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            onPressed: () => cubit.replaceExisting(false),
            child: const Text('Keep mine'),
          ),
          FilledButton(
            onPressed: () => cubit.replaceExisting(true),
            child: const Text('Replace'),
          ),
        ],
      ),
    ],
    TransferTarget(:final name) => [
      Text('Where should the views and dashboards of "$name" go?'),
      for (final Dataset d in state.datasets)
        ListTile(
          title: Text('Add to ${d.name}'),
          onTap: () => cubit.addTo(d.id),
        ),
      ListTile(
        leading: const Icon(Icons.add),
        title: const Text('Create an empty dataset'),
        onTap: () => cubit.addTo(null),
      ),
    ],
    TransferDone(:final message) => [Text(message)],
    TransferFailed(:final message) => [_Error(message)],
  };

  String _size(int bytes) => bytes < 1024 * 1024
      ? '${(bytes / 1024).ceil()} KB'
      : '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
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
    children: [
      const SizedBox(height: 8),
      // Black on white in either theme, so that cameras can read it.
      QrImageView(
        data: code,
        size: 300,
        padding: const EdgeInsets.all(20),
        backgroundColor: Colors.white,
        errorStateBuilder: (_, _) =>
            const Text('Too long for a QR code. Copy it instead.'),
      ),
      SelectableText(code, maxLines: 2),
      FilledButton.icon(
        icon: const Icon(Icons.copy),
        label: const Text('Copy'),
        onPressed: () => Clipboard.setData(ClipboardData(text: code)),
      ),
    ],
  );
}

class _CodeInput extends StatefulWidget {
  const _CodeInput({required this.label, required this.onCode});

  final String label;
  final void Function(String) onCode;

  @override
  State<_CodeInput> createState() => _CodeInputState();
}

class _CodeInputState extends State<_CodeInput> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      TextField(
        controller: _text,
        decoration: InputDecoration(labelText: widget.label),
        onSubmitted: widget.onCode,
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        children: [
          FilledButton(
            onPressed: () => widget.onCode(_text.text),
            child: const Text('Continue'),
          ),
          if (canScan)
            OutlinedButton.icon(
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text('Scan'),
              onPressed: () async {
                final code = await Navigator.of(context).push<String>(
                  MaterialPageRoute(builder: (_) => const ScanPage()),
                );
                if (code != null) widget.onCode(code);
              },
            ),
        ],
      ),
    ],
  );
}

class _PinInput extends StatefulWidget {
  const _PinInput({required this.onPin});

  final void Function(String) onPin;

  @override
  State<_PinInput> createState() => _PinInputState();
}

class _PinInputState extends State<_PinInput> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      TextField(
        controller: _text,
        autofocus: true,
        keyboardType: TextInputType.number,
        maxLength: 4,
        textAlign: TextAlign.center,
        style: Theme.of(
          context,
        ).textTheme.headlineMedium?.copyWith(letterSpacing: 8),
        decoration: const InputDecoration(labelText: '4-digit PIN'),
        onSubmitted: widget.onPin,
      ),
      const SizedBox(height: 12),
      FilledButton(
        onPressed: () => widget.onPin(_text.text),
        child: const Text('Connect'),
      ),
    ],
  );
}
