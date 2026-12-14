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
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text('${widget.dataset.name} · dashboards'),
      actions: [
        IconButton(
          tooltip: 'Auto-generate',
          icon: const Icon(Icons.auto_awesome),
          onPressed: _autoGenerate,
        ),
        IconButton(
          tooltip: 'New from template',
          icon: const Icon(Icons.copy),
          onPressed: _copy,
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton.extended(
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
          return const Center(child: Text('No dashboards yet.'));
        }
        return ListView(
          children: [
            for (final d in dashboards)
              ListTile(
                leading: const Icon(Icons.dashboard_outlined),
                title: Text(d.name),
                onTap: () => _open(d),
                trailing: IconButton(
                  tooltip: 'Delete',
                  icon: const Icon(Icons.delete_outline),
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
          ],
        );
      },
    ),
  );
}
