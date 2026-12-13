import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'database.dart';
import 'encryption.dart';

const databaseIsEncrypted = true;

const _keyName = 'database-key';

Future<AppDatabase> openAppDatabase() async {
  final directory = await getApplicationSupportDirectory();
  final file = File(p.join(directory.path, 'dataghar.sqlite'));
  const storage = FlutterSecureStorage();

  var key = await storage.read(key: _keyName);
  if (key == null) {
    // Never replace a lost key: an encrypted file would become unreadable.
    if (file.existsSync() && !isPlaintextDatabase(file)) {
      throw StateError(
        'The database is encrypted but its key is not in the system keyring.',
      );
    }
    key = newDatabaseKey();
    await storage.write(key: _keyName, value: key);
    if (await storage.read(key: _keyName) != key) {
      throw StateError('The system keyring did not keep the database key.');
    }
  }
  if (file.existsSync() && isPlaintextDatabase(file)) {
    encryptDatabaseFile(file, key);
  }
  return AppDatabase(
    NativeDatabase.createInBackground(file, setup: unlockWith(key)),
  );
}
