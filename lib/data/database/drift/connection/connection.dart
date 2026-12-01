import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:sqlite3/sqlite3.dart';

import '../../database_installer.dart';

/// Top-level setup callback for SQLite background isolate.
/// Sets a 5000ms busy timeout to prevent transient file locking contention
/// and enables WAL (Write-Ahead Logging) mode for concurrent reader/writer support.
@pragma('vm:entry-point')
void setupDatabaseConnection(Database database) {
  database.execute('PRAGMA busy_timeout = 5000;');
  database.execute('PRAGMA journal_mode = WAL;');
}

/// Opens the on-device SQLite file used by [NoorDatabase] in production.
/// Deliberately lazy (`LazyDatabase`) so path_provider's async lookup
/// doesn't block app startup.
///
/// On first launch, safely installs the verified bundled seed database
/// ([DatabaseInstaller.defaultAssetPath]) into the application's document
/// directory before returning the query executor. Subsequent launches
/// leave the existing database untouched to preserve user data.
QueryExecutor openConnection({
  DatabaseInstaller installer = const DatabaseInstaller(),
}) {
  return LazyDatabase(() async {
    final Directory dir = await getApplicationDocumentsDirectory();
    final File file = File(p.join(dir.path, DatabaseInstaller.defaultDatabaseFileName));
    await installer.ensureInstalled(targetFile: file);
    return NativeDatabase.createInBackground(
      file,
      setup: setupDatabaseConnection,
    );
  });
}
