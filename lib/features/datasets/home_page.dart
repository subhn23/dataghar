import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/persistence.dart';
import '../../data/data_repository.dart';
import '../../data/db/database.dart';
import '../../data/db/open.dart';
import '../connect/connect_cubit.dart';
import '../connect/connect_page.dart';
import '../import/import_page.dart';
import 'cubits.dart';
import 'dataset_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final datasets = context.watch<DatasetsCubit>().state;
    return Scaffold(
      appBar: AppBar(
        title: const Text('DataGhar'),
        actions: [
          IconButton(
            tooltip: 'Send to another device',
            icon: const Icon(Icons.devices),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => BlocProvider(
                  create: (_) => ConnectCubit(context.read<DataRepository>()),
                  child: const ConnectPage(),
                ),
              ),
            ),
          ),
          if (kIsWeb)
            IconButton(
              tooltip: 'Keep data in this browser',
              icon: const Icon(Icons.save),
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                final granted = await requestPersistentStorage();
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      granted
                          ? 'This browser will keep your data.'
                          : 'The browser refused. It may clear data when '
                                'space runs low.',
                    ),
                  ),
                );
              },
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => pickAndImport(context),
        icon: const Icon(Icons.upload_file),
        label: const Text('Import file'),
      ),
      bottomNavigationBar: databaseIsEncrypted
          ? null
          : const SafeArea(
              child: Padding(
                padding: EdgeInsets.all(8),
                child: Text(
                  'Data in this browser is not encrypted.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
      body: switch (datasets) {
        null => const Center(child: CircularProgressIndicator()),
        [] => const Center(child: Text('Import a spreadsheet to begin.')),
        _ => ListView(
          children: [
            for (final dataset in datasets)
              ListTile(
                title: Text(dataset.name),
                subtitle: Text(
                  'Updated ${dataset.updatedAt.toString().substring(0, 16)}',
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => DatasetPage(dataset: dataset),
                  ),
                ),
                trailing: IconButton(
                  tooltip: 'Delete',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _confirmDelete(context, dataset),
                ),
              ),
          ],
        ),
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, Dataset dataset) async {
    final repository = context.read<DataRepository>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${dataset.name}?'),
        content: const Text(
          'Its rows and history are removed from this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await repository.deleteDataset(dataset.id);
  }
}
