import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/persistence.dart';
import '../../data/data_repository.dart';
import '../../data/db/database.dart';
import '../../data/db/open.dart';
import '../connect/connect_cubit.dart';
import '../connect/connect_page.dart';
import '../dashboard/dashboards_page.dart';
import '../import/import_page.dart';
import 'cubits.dart';
import 'dataset_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final datasets = context.watch<DatasetsCubit>().state;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final wide = MediaQuery.sizeOf(context).width >= 720;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.bar_chart_rounded,
                color: scheme.onPrimaryContainer,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Text('DataGhar'),
          ],
        ),
        actions: [
          if (wide && datasets != null && datasets.isNotEmpty) ...[
            FilledButton.icon(
              onPressed: () => pickAndImport(context),
              icon: const Icon(Icons.upload_file, size: 18),
              label: const Text('Import file'),
            ),
            const SizedBox(width: 8),
          ],
          FilledButton.tonalIcon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => BlocProvider(
                  create: (_) => ConnectCubit(context.read<DataRepository>()),
                  child: const ConnectPage(),
                ),
              ),
            ),
            icon: const Icon(Icons.devices, size: 18),
            label: const Text('Connect'),
          ),
          const SizedBox(width: 8),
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
      floatingActionButton: wide || datasets == null || datasets.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () => pickAndImport(context),
              icon: const Icon(Icons.upload_file),
              label: const Text('Import file'),
            ),
      bottomNavigationBar: databaseIsEncrypted
          ? null
          : SafeArea(
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: scheme.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Data in this browser is not encrypted.',
                  textAlign: TextAlign.center,
                  style: text.bodySmall?.copyWith(
                    color: scheme.onErrorContainer,
                  ),
                ),
              ),
            ),
      body: switch (datasets) {
        null => const Center(child: CircularProgressIndicator()),
        [] => Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.table_chart_outlined,
                          size: 40,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Your offline data home',
                        style: text.titleLarge,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Import an Excel or CSV file to search, filter, edit, '
                        'and view auto-generated dashboards on your device.',
                        style: text.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        onPressed: () => pickAndImport(context),
                        icon: const Icon(Icons.upload_file),
                        label: const Text('Import spreadsheet'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        _ => Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: wide
                ? GridView.builder(
                    padding: const EdgeInsets.all(24),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 420,
                          mainAxisExtent: 108,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                        ),
                    itemCount: datasets.length,
                    itemBuilder: (context, i) =>
                        _datasetCard(context, datasets[i], scheme, text),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                    itemCount: datasets.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, i) =>
                        _datasetCard(context, datasets[i], scheme, text),
                  ),
          ),
        ),
      },
    );
  }

  Widget _datasetCard(
    BuildContext context,
    Dataset dataset,
    ColorScheme scheme,
    TextTheme text,
  ) => Card(
    clipBehavior: Clip.antiAlias,
    child: Center(
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.table_view_rounded,
            color: scheme.onPrimaryContainer,
          ),
        ),
        title: Text(
          dataset.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          'Updated ${dataset.updatedAt.toString().substring(0, 16)}',
          style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => DatasetPage(dataset: dataset),
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Dashboards',
              icon: Icon(Icons.dashboard_outlined, color: scheme.secondary),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => DashboardsPage(dataset: dataset),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Delete',
              icon: Icon(Icons.delete_outline, color: scheme.error),
              onPressed: () => _confirmDelete(context, dataset),
            ),
          ],
        ),
      ),
    ),
  );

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
