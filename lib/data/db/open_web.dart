import 'package:drift_flutter/drift_flutter.dart';

import 'database.dart';

/// Browser storage is not encrypted; the app says so on the home screen.
const databaseIsEncrypted = false;

Future<AppDatabase> openAppDatabase() async => AppDatabase(
  driftDatabase(
    name: 'dataghar',
    web: DriftWebOptions(
      sqlite3Wasm: Uri.parse('sqlite3.wasm'),
      driftWorker: Uri.parse('drift_worker.js'),
    ),
  ),
);
