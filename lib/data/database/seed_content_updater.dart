import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'database_installer.dart';
import 'drift/noor_database.dart';

/// Result status of a seed content synchronization attempt.
enum SeedContentUpdateStatus {
  /// The seed content was successfully updated/synchronized.
  updated,

  /// Seed content is already up-to-date (checksum/version matches).
  alreadyUpToDate,

  /// No update was performed because target database was fresh.
  freshInstall,
}

/// Thrown when an error occurs during seed content synchronization.
class SeedContentUpdateException implements Exception {
  const SeedContentUpdateException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() {
    if (cause != null) {
      return 'SeedContentUpdateException: $message (Caused by: $cause)';
    }
    return 'SeedContentUpdateException: $message';
  }
}

/// Service providing non-destructive, transactional separation of seed content
/// updates from user-generated data (WP-1.2).
///
/// Guarantees:
/// 1. **User Data Invariance**: Tables containing user records ([Bookmarks], [KhatmahProgress],
///    [TasbeehCounters], [AppSettings], [NotificationPreferences], [DownloadedAudio],
///    [DailyWorshipRecords], [KhatmahPlans]) are NEVER cleared, dropped, or modified.
/// 2. **Transactional Atomicity**: All seed table updates execute inside a single
///    database transaction. If any failure occurs, the entire update is rolled back.
/// 3. **Foreign Key Safety**: Existing foreign key references from [Bookmarks] to
///    [ReligiousContentItems] remain valid because items are updated via upsert
///    ([insertAllOnConflictUpdate]) without deleting existing keys.
/// 4. **Zero-Network / Offline**: Operates strictly on bundled assets or local seed files.
class SeedContentUpdater {
  const SeedContentUpdater({
    this.installedSeedHashKey = defaultInstalledSeedHashKey,
  });

  static const String defaultInstalledSeedHashKey = 'noor_installed_seed_sha256';

  final String installedSeedHashKey;

  /// Synchronizes seed content from [seedDb] into [destinationDb] in a single transaction.
  ///
  /// Only read-only religious content tables ([ContentSources], [Surahs],
  /// [ReligiousContentItems], [Translations], [QuranAyahs]) are updated.
  /// All user data tables are untouched.
  Future<void> updateFromDatabase({
    required NoorDatabase destinationDb,
    required NoorDatabase seedDb,
  }) async {
    // Read seed tables from the source database
    final sources = await seedDb.select(seedDb.contentSources).get();
    final surahs = await seedDb.select(seedDb.surahs).get();
    final contentItems = await seedDb.select(seedDb.religiousContentItems).get();
    final translations = await seedDb.select(seedDb.translations).get();
    final ayahs = await seedDb.select(seedDb.quranAyahs).get();

    // Execute atomic upsert on destination database
    await destinationDb.transaction(() async {
      await destinationDb.batch((batch) {
        if (sources.isNotEmpty) {
          batch.insertAllOnConflictUpdate(destinationDb.contentSources, sources);
        }
        if (surahs.isNotEmpty) {
          batch.insertAllOnConflictUpdate(destinationDb.surahs, surahs);
        }
        if (contentItems.isNotEmpty) {
          batch.insertAllOnConflictUpdate(
            destinationDb.religiousContentItems,
            contentItems,
          );
        }
        if (translations.isNotEmpty) {
          batch.insertAllOnConflictUpdate(
            destinationDb.translations,
            translations,
          );
        }
        if (ayahs.isNotEmpty) {
          batch.insertAllOnConflictUpdate(destinationDb.quranAyahs, ayahs);
        }
      });
    });
  }

  /// Synchronizes seed content from a SQLite [seedFile] into [destinationDb].
  Future<void> updateFromFile({
    required NoorDatabase destinationDb,
    required File seedFile,
  }) async {
    if (!await seedFile.exists()) {
      throw SeedContentUpdateException(
        'Seed file does not exist at "${seedFile.path}"',
      );
    }

    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final seedDb = NoorDatabase.forTesting(
      NativeDatabase(
        seedFile,
        setup: (rawDb) {
          rawDb.execute('PRAGMA busy_timeout = 5000;');
        },
      ),
    );

    try {
      await updateFromDatabase(
        destinationDb: destinationDb,
        seedDb: seedDb,
      );
    } catch (e) {
      throw SeedContentUpdateException(
        'Failed to synchronize seed content from file "${seedFile.path}"',
        e,
      );
    } finally {
      await seedDb.close();
    }
  }

  /// Checks if the bundled seed asset has changed compared to [installedSeedHashKey]
  /// and synchronizes seed content without disturbing existing user data.
  Future<SeedContentUpdateStatus> syncBundledSeedAsset({
    required NoorDatabase destinationDb,
    required String assetPath,
    AssetBundle? assetBundle,
    SharedPreferences? preferences,
    Directory? tempDirectory,
  }) async {
    final prefs = preferences ?? await SharedPreferences.getInstance();
    final installedHash = prefs.getString(installedSeedHashKey);

    // Fast-path: When checking the standard bundled seed database with default assetBundle,
    // if the installed hash already matches the canonical SHA-256, skip the expensive
    // asset bundle read and hashing on every cold start.
    if (assetBundle == null &&
        assetPath == DatabaseInstaller.defaultAssetPath &&
        installedHash != null &&
        installedHash.toLowerCase() == DatabaseInstaller.canonicalDatabaseSha256.toLowerCase()) {
      return SeedContentUpdateStatus.alreadyUpToDate;
    }

    final bundle = assetBundle ?? rootBundle;

    final ByteData assetData;
    try {
      assetData = await bundle.load(assetPath);
    } catch (e) {
      throw SeedContentUpdateException(
        'Failed to load bundled asset "$assetPath"',
        e,
      );
    }

    final bytes = assetData.buffer.asUint8List(
      assetData.offsetInBytes,
      assetData.lengthInBytes,
    );

    final assetSha256 = sha256.convert(bytes).toString().toLowerCase();

    if (installedHash != null && installedHash.toLowerCase() == assetSha256) {
      return SeedContentUpdateStatus.alreadyUpToDate;
    }

    // Write asset bytes to a temporary database file in app's cache directory
    Directory baseTempDir;
    if (tempDirectory != null) {
      baseTempDir = tempDirectory;
    } else {
      try {
        baseTempDir = await getTemporaryDirectory();
      } catch (_) {
        baseTempDir = Directory.systemTemp;
      }
    }

    final tempSeedFile = File(
      p.join(
        baseTempDir.path,
        'noor_seed_${DateTime.now().microsecondsSinceEpoch}.sqlite',
      ),
    );

    try {
      await tempSeedFile.writeAsBytes(bytes, flush: true);
      await updateFromFile(
        destinationDb: destinationDb,
        seedFile: tempSeedFile,
      );
      await prefs.setString(installedSeedHashKey, assetSha256);
      return SeedContentUpdateStatus.updated;
    } finally {
      if (await tempSeedFile.exists()) {
        await tempSeedFile.delete();
      }
    }
  }
}
