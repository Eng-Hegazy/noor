import 'package:drift/drift.dart';

import 'tables/content_provenance_tables.dart';
import 'tables/quran_tables.dart';
import 'tables/user_data_tables.dart';
import 'connection/connection.dart' as impl;

part 'noor_database.g.dart';

/// The single local database for NOOR. All religious content and all
/// user data live here — there is no other persistence layer in V1.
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
  ],
)
class NoorDatabase extends _$NoorDatabase {
  NoorDatabase() : super(impl.openConnection());

  /// Exposed for tests, which construct the database against an
  /// in-memory executor instead of the platform-specific file-backed one.
  NoorDatabase.forTesting(super.executor);

  /// Schema version 1 is the initial pre-production baseline. All foundational
  /// table constraints (including composite unique keys for QuranAyahs and
  /// DownloadedAudio) are defined directly in v1 before first production release.
  /// Once v1 ships to users, all subsequent schema modifications must increment
  /// [schemaVersion] and be applied additively in [onUpgrade].
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (migrator) async {
          await migrator.createAll();
        },
        onUpgrade: (migrator, from, to) async {
          // migration_001 -> migration_002 etc. go here as the schema
          // grows. Each step must be additive (new tables/columns with
          // safe defaults) — see migrations/README.md. There is
          // intentionally no destructive path here yet since this is
          // schema version 1; the first real upgrade step lands with
          // schema version 2.
        },

        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
