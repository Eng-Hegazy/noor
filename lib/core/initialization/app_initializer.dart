import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/database/database_installer.dart';
import '../../data/database/drift/migrations/legacy_preferences_migrator.dart';
import '../../data/database/drift/noor_database.dart';
import '../../data/database/seed_content_updater.dart';
import '../../data/repositories/hadeethenc_repository.dart';
import '../../data/repositories/hadeethenc_supplications_repository.dart';
import '../../services/backup/backup_restore_service.dart';

/// Result object returned by the centralized application initialization sequence.
class AppInitializationResult {
  const AppInitializationResult({
    required this.db,
    required this.backupService,
    required this.recoveryResult,
    required this.seedUpdateStatus,
  });

  final NoorDatabase db;
  final BackupRestoreService backupService;
  final RestoreRecoveryResult recoveryResult;
  final SeedContentUpdateStatus seedUpdateStatus;

  /// Whether the app is safe to launch with normal repositories and user data.
  bool get isSuccess => recoveryResult.isSuccess;
}

/// Central application startup and content update coordinator (WP-1.2 & WP-1.3).
///
/// Ensures deterministic startup order:
/// 1. Awaits startup recovery gate ([BackupRestoreService.ensureInitialized]).
/// 2. If recovery fails or journal is corrupt, halts immediately (fail-closed).
/// 3. If recovery is successful:
///    - Checks and synchronizes bundled seed content updates via [SeedContentUpdater].
///      User bookmarks, reading progress, settings, and worship records are preserved.
///    - Runs legacy preference migration via [LegacyPreferencesMigrator].
class AppInitializer {
  const AppInitializer({
    this.seedUpdater = const SeedContentUpdater(),
    this.legacyMigrator = const LegacyPreferencesMigrator(),
  });

  final SeedContentUpdater seedUpdater;
  final LegacyPreferencesMigrator legacyMigrator;

  /// Executes application initialization sequence.
  Future<AppInitializationResult> initialize({
    NoorDatabase? database,
    BackupRestoreService? backupService,
    AssetBundle? assetBundle,
    SharedPreferences? preferences,
    String assetPath = DatabaseInstaller.defaultAssetPath,
  }) async {
    final db = database ?? NoorDatabase();
    final backup = backupService ?? BackupRestoreService(db, prefs: preferences);

    // Warm up database connection and run schema migrations (e.g. V1 -> V2) deterministically
    // before any batch operations or legacy preference migrations run.
    await db.customSelect('SELECT 1').get();

    final recoveryResult = await backup.ensureInitialized();

    SeedContentUpdateStatus seedStatus = SeedContentUpdateStatus.alreadyUpToDate;

    if (recoveryResult.isSuccess) {
      // 1. Synchronize seed content updates if bundled asset has changed (WP-1.2)
      try {
        seedStatus = await seedUpdater.syncBundledSeedAsset(
          destinationDb: db,
          assetPath: assetPath,
          assetBundle: assetBundle,
          preferences: preferences,
        );
      } catch (e) {
        // Non-fatal if asset cannot be read; existing content in SQLite remains available
      }

      // 2. Migrate legacy preferences into SQLite if needed (WP-1.1)
      await legacyMigrator.migrateIfNeeded(db);

      // 3. Preload HadeethEnc repositories in memory to guarantee immediate zero-flicker English translations
      try {
        await HadeethEncRepository(bundle: assetBundle).initialize();
        await HadeethEncSupplicationsRepository(bundle: assetBundle).initialize();
      } catch (_) {
        // Non-fatal if bundle cannot be read during headless tests
      }
    }

    return AppInitializationResult(
      db: db,
      backupService: backup,
      recoveryResult: recoveryResult,
      seedUpdateStatus: seedStatus,
    );
  }
}
