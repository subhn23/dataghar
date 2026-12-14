import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/dashboard/dashboard.dart';
import '../../data/data_repository.dart';
import '../../data/db/database.dart';
import '../search/dialogs.dart';
import 'dashboard_cubit.dart';
import 'dashboard_page.dart';

/// The dashboards of one dataset.
class DashboardsPage extends StatefulWidget {
  const DashboardsPage({super.key, required this.dataset});

  final Dataset dataset;

  @override
  State<DashboardsPage> createState() => _DashboardsPageState();
}

class _DashboardsPageState extends State<DashboardsPage> {
  late final _repository = context.read<DataRepository>();
  late Future<List<Dashboard>> _dashboards = _load();

  Future<List<Dashboard>> _load() => _repository.dashboards(widget.dataset.id);

  void _reload() => setState(() {
    _dashboards = _load();
  });

  Future<void> _open(Dashboard dashboard) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) => DashboardCubit(_repository, dashboard),
          child: const DashboardPage(),
        ),
      ),
    );
    // The list holds each dashboard's configuration, which may have changed.
    if (mounted) _reload();
  }

  Future<void> _create({
    DashboardConfig? template,
    String initialName = '',
  }) async {
    final name = await askName(context, 'New dashboard', initial: initialName);
    if (name == null) return;
    final dashboard = await _repository.createDashboard(
      widget.dataset.id,
      name,
      template ?? const DashboardConfig(),
    );
    if (mounted) await _open(dashboard);
  }

  Future<void> _autoGenerate() async {
    final data = await _repository.sheetData(widget.dataset.id);
    if (!mounted) return;
    final config = generateDashboard(data);
    if (config.widgets.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No data to build a dashboard from.')),
      );
      return;
    }
    await _create(template: config, initialName: 'Overview');
  }

  /// Copies the widgets, not the data, of an existing dashboard.
  Future<void> _copy() async {
    final all = await _repository.dashboards();
    if (!mounted) return;
    if (all.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('There is no dashboard to copy yet.')),
      );
      return;
    }
    final picked = await showDialog<Dashboard>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Use as template'),
        children: [
          for (final d in all)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, d),
              child: Text(d.name),
            ),
        ],
      ),
    );
    if (picked == null || !mounted) return;
    await _create(
      template: DashboardConfig.fromJson(
        jsonDecode(picked.configJson) as Map<String, dynamic>,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final wide = MediaQuery.sizeOf(context).width >= 720;
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.dataset.name} · dashboards'),
        actions: [
          if (wide) ...[
            FilledButton.icon(
              onPressed: () => _create(),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('New dashboard'),
            ),
            const SizedBox(width: 8),
          ],
          FilledButton.tonalIcon(
            onPressed: _autoGenerate,
            icon: const Icon(Icons.auto_awesome, size: 18),
            label: const Text('Auto-generate'),
          ),
          IconButton(
            tooltip: 'New from template',
            icon: const Icon(Icons.copy),
            onPressed: _copy,
          ),
        ],
      ),
      floatingActionButton: wide
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _create(),
              icon: const Icon(Icons.add),
              label: const Text('New dashboard'),
            ),
      body: FutureBuilder(
        future: _dashboards,
        builder: (context, snapshot) {
          final dashboards = snapshot.data;
          if (dashboards == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (dashboards.isEmpty) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 380),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: scheme.tertiaryContainer,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.dashboard_customize_outlined,
                              size: 36,
                              color: scheme.onTertiaryContainer,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text('No dashboards yet', style: text.titleMedium),
                          const SizedBox(height: 6),
                          Text(
                            'Auto-generate an overview from your data or build '
                            'a custom dashboard.',
                            style: text.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: _autoGenerate,
                            icon: const Icon(Icons.auto_awesome),
                            label: const Text('Auto-generate'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                itemCount: dashboards.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
              final d = dashboards[i];
              final widgets = DashboardConfig.fromJson(
                jsonDecode(d.configJson) as Map<String, dynamic>,
              ).widgets.length;
              return Card(
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  contentPadding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
                  leading: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: scheme.tertiaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.dashboard_outlined,
                      color: scheme.onTertiaryContainer,
                    ),
                  ),
                  title: Text(
                    d.name,
                    style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    '$widgets ${widgets == 1 ? 'widget' : 'widgets'}',
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  onTap: () => _open(d),
                  trailing: IconButton(
                    tooltip: 'Delete',
                    icon: Icon(Icons.delete_outline, color: scheme.error),
                    onPressed: () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: Text('Delete ${d.name}?'),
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
                      if (!(confirmed ?? false)) return;
                      await _repository.deleteDashboard(d.id);
                      if (mounted) _reload();
                    },
                  ),
                ),
              );
            },
              ),
            ),
          );
        },
      ),
    );
  }
}
