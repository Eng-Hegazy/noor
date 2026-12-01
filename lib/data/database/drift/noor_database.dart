import 'package:drift/drift.dart';

import 'migrations/migration_001_to_002.dart';
import 'tables/content_provenance_tables.dart';
import 'tables/quran_tables.dart';
import 'tables/user_data_tables.dart';
import 'connection/connection.dart' as impl;

part 'noor_database.g.dart';

/// The single local database for NOOR. All religious content and all
/// user data live here — there is no other persistence layer in V1/V2.
///
/// Migration policy: every schema change is a new numbered migration in
/// `migrations/`, applied via `onUpgrade` below. Migrations must be
/// additive/non-destructive — see migrations/README.md for the rule and
/// the process for the (expected, eventual) case where a column really
/// does need to be dropped.
@DriftDatabase(
  tables: [
    ContentSources,
    ReligiousContentItems,
    Translations,
    Surahs,
    QuranAyahs,
    Bookmarks,
    KhatmahProgress,
    TasbeehCounters,
    AppSettings,
    NotificationPreferences,
    DownloadedAudio,
    DailyWorshipRecords,
    KhatmahPlans,
  ],
)
class NoorDatabase extends _$NoorDatabase {
  NoorDatabase() : super(impl.openConnection());

  /// Exposed for tests, which construct the database against an
  /// in-memory executor instead of the platform-specific file-backed one.
  NoorDatabase.forTesting(super.executor);

  /// Schema version 2 consolidates worship habit tracking and Khatmah plan
  /// configuration into SQLite with additive migration from v1.
  @override
  int get schemaVersion => 2;

  /// Global flag indicating auxiliary user feature tables have been created,
  /// allowing individual repositories to bypass redundant DDL queries.
  static bool auxiliaryTablesCreated = false;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (migrator) async {
          await migrator.createAll();
        },
        onUpgrade: (migrator, from, to) async {
          if (from < 2) {
            await migrateFrom1To2(migrator, this);
          }
        },

        beforeOpen: (details) async {
          await customStatement('PRAGMA busy_timeout = 5000');
          await customStatement('PRAGMA foreign_keys = ON');
          // High-performance mobile SQLite pragmas:
          // WAL mode allows non-blocking concurrent reads during writes.
          // Synchronous NORMAL reduces I/O stalls while preserving data durability.
          try {
            await customStatement('PRAGMA journal_mode = WAL');
            await customStatement('PRAGMA synchronous = NORMAL');
            await customStatement('PRAGMA cache_size = -64000');
            await customStatement('PRAGMA temp_store = MEMORY');
          } catch (_) {
            // Ignore in environments where PRAGMA is restricted
          }

          // Pre-create auxiliary feature tables once at database startup
          // so individual repository queries never incur DDL schema lock stalls on the UI thread.
          try {
            await customStatement('''
              CREATE TABLE IF NOT EXISTS user_notes (
                id TEXT PRIMARY KEY,
                title TEXT NOT NULL,
                content TEXT NOT NULL,
                surah_number INTEGER,
                ayah_number INTEGER,
                tags TEXT,
                created_at TEXT NOT NULL,
                updated_at TEXT NOT NULL
              );
            ''');
            await customStatement('''
              CREATE TABLE IF NOT EXISTS personal_habits (
                id TEXT PRIMARY KEY,
                title TEXT NOT NULL,
                title_arabic TEXT NOT NULL,
                category TEXT NOT NULL,
                target_days INTEGER NOT NULL DEFAULT 7,
                is_archived INTEGER NOT NULL DEFAULT 0,
                created_at TEXT NOT NULL,
                icon_name TEXT NOT NULL DEFAULT 'star_outline'
              );
            ''');
            await customStatement('''
              CREATE TABLE IF NOT EXISTS habit_completions (
                id TEXT PRIMARY KEY,
                habit_id TEXT NOT NULL,
                date_string TEXT NOT NULL,
                is_completed INTEGER NOT NULL DEFAULT 1
              );
            ''');
            await customStatement('''
              CREATE TABLE IF NOT EXISTS fasting_records (
                date_string TEXT PRIMARY KEY,
                fast_type TEXT NOT NULL,
                is_completed INTEGER NOT NULL DEFAULT 1,
                note TEXT
              );
            ''');
            await customStatement('''
              CREATE TABLE IF NOT EXISTS qada_counters (
                counter_key TEXT PRIMARY KEY,
                count INTEGER NOT NULL DEFAULT 0
              );
            ''');
            await customStatement('''
              CREATE TABLE IF NOT EXISTS saved_places (
                id TEXT PRIMARY KEY,
                name TEXT NOT NULL,
                name_arabic TEXT NOT NULL,
                latitude REAL NOT NULL,
                longitude REAL NOT NULL,
                timezone_id TEXT NOT NULL,
                is_default INTEGER NOT NULL DEFAULT 0,
                place_type TEXT NOT NULL DEFAULT 'custom'
              );
            ''');
            await customStatement('''
              CREATE TABLE IF NOT EXISTS mosque_profiles (
                id TEXT PRIMARY KEY,
                name TEXT NOT NULL,
                fajr_iqama TEXT,
                dhuhr_iqama TEXT,
                asr_iqama TEXT,
                maghrib_iqama TEXT,
                isha_iqama TEXT,
                jummah_time TEXT,
                reminder_minutes INTEGER DEFAULT 15,
                notes TEXT,
                updated_at TEXT NOT NULL
              );
            ''');
            await customStatement('''
              CREATE TABLE IF NOT EXISTS home_card_configs (
                type TEXT PRIMARY KEY,
                display_order INTEGER NOT NULL,
                is_visible INTEGER NOT NULL DEFAULT 1
              );
            ''');
            auxiliaryTablesCreated = true;
          } catch (_) {
            // Ignore in environments where customStatement batch is mocked
          }
        },
      );
}
