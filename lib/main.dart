import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'data/data_repository.dart';
import 'data/db/open.dart';
import 'features/connect/scan_page.dart';
import 'features/datasets/cubits.dart';
import 'features/datasets/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  configureScanner();
  try {
    runApp(DataGharApp(repository: DataRepository(await openAppDatabase())));
  } catch (e) {
    // Never fall back to unencrypted storage, or start over with a new file.
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text('DataGhar could not open its database.\n\n$e'),
            ),
          ),
        ),
      ),
    );
  }
}

class DataGharApp extends StatelessWidget {
  const DataGharApp({super.key, required this.repository});

  final DataRepository repository;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider.value(
      value: repository,
      child: BlocProvider(
        create: (_) => DatasetsCubit(repository),
        child: MaterialApp(
          title: 'DataGhar',
          theme: ThemeData(colorSchemeSeed: Colors.teal),
          darkTheme: ThemeData(
            colorSchemeSeed: Colors.teal,
            brightness: Brightness.dark,
          ),
          home: const HomePage(),
        ),
      ),
    );
  }
}
