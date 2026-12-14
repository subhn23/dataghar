import 'dart:io';
import 'dart:math';

import 'package:sqlite3/sqlite3.dart';

/// 256 random bits as hex, so it needs no quoting in a pragma.
String newDatabaseKey() {
  final random = Random.secure();
  return List.generate(
    32,
    (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}

/// Sets up a connection to the encrypted database. A function returning a
/// closure, so that it can be sent to the database isolate.
void Function(Database) unlockWith(String key) => (db) {
  // Plain SQLite ignores `PRAGMA key`, which would silently store plaintext.
  if (db.select('PRAGMA cipher').isEmpty) {
    throw StateError('This build of SQLite cannot encrypt.');
  }
  db.execute("PRAGMA key = '$key'");
  db.select('SELECT count(*) FROM sqlite_master'); // Fails on a wrong key.
};

bool isPlaintextDatabase(File file) {
  final handle = file.openSync();
  try {
    final header = handle.readSync(16);
    return String.fromCharCodes(header) == 'SQLite format 3\u0000';
  } finally {
    handle.closeSync();
  }
}

/// Encrypts an unencrypted database from an earlier version. Works on a copy
/// and swaps it in only once it opens with the key.
void encryptDatabaseFile(File file, String key) {
  // Fold any write-ahead log into the main file before copying it.
  final original = sqlite3.open(file.path);
  original.select('PRAGMA journal_mode = DELETE');
  original.close();

  final copy = file.copySync('${file.path}.encrypting');
  try {
    final db = sqlite3.open(copy.path);
    try {
      if (db.select('PRAGMA cipher').isEmpty) {
        throw StateError('This build of SQLite cannot encrypt.');
      }
      db.execute("PRAGMA rekey = '$key'");
    } finally {
      db.close();
    }
    final check = sqlite3.open(copy.path);
    try {
      unlockWith(key)(check);
    } finally {
      check.close();
    }
    copy.renameSync(file.path);
  } catch (_) {
    if (copy.existsSync()) copy.deleteSync();
    rethrow;
  }
}
