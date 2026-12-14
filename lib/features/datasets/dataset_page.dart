import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/data_repository.dart';
import '../../data/db/database.dart';
import '../dashboard/dashboards_page.dart';
import '../import/import_page.dart';
import '../search/search_cubit.dart';
import '../search/search_view.dart';

class DatasetPage extends StatefulWidget {
  const DatasetPage({super.key, required this.dataset});

  final Dataset dataset;

  @override
  State<DatasetPage> createState() => _DatasetPageState();
}

class _DatasetPageState extends State<DatasetPage> {
  late Future<List<Sheet>> _sheets = _load();

  /// Bumped after an update so that the sheet views reload.
  int _revision = 0;

  Future<List<Sheet>> _load() =>
      context.read<DataRepository>().sheets(widget.dataset.id);

  Future<void> _update() async {
    await pickAndImport(context, datasetId: widget.dataset.id);
    if (!mounted) return;
    setState(() {
      _revision++;
      _sheets = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _sheets,
      builder: (context, snapshot) {
        final sheets = snapshot.data ?? const <Sheet>[];
        return DefaultTabController(
          key: ValueKey(sheets.length),
          length: sheets.length,
          child: Scaffold(
            appBar: AppBar(
              title: Text(widget.dataset.name),
              actions: [
                FilledButton.tonalIcon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => DashboardsPage(dataset: widget.dataset),
                    ),
                  ),
                  icon: const Icon(Icons.dashboard_outlined, size: 18),
                  label: const Text('Dashboards'),
                ),
                IconButton(
                  tooltip: 'Update from file',
                  icon: const Icon(Icons.sync),
                  onPressed: _update,
                ),
              ],
              bottom: TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: [for (final sheet in sheets) Tab(text: sheet.name)],
              ),
            ),
            body: TabBarView(
              children: [
                for (final sheet in sheets)
                  BlocProvider(
                    key: ValueKey('${sheet.id}-$_revision'),
                    create: (context) =>
                        SearchCubit(context.read<DataRepository>(), sheet),
                    child: const SearchView(),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
