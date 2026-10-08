import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../database_installer.dart';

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
    return NativeDatabase.createInBackground(file);
  });
}
