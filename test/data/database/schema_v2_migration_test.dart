import 'dart:convert';
import 'dart:io';
import 'package:drift/drift.dart' hide isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/initialization/app_initializer.dart';
import 'package:noor/data/database/drift/connection/connection.dart' as conn;
import 'package:noor/data/database/drift/migrations/legacy_preferences_migrator.dart';
import 'package:noor/data/database/drift/noor_database.dart'
    hide DailyWorshipRecord, KhatmahPlan;
import 'package:noor/data/repositories/khatmah_repository.dart';
import 'package:noor/data/repositories/worship_tracking_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late NoorDatabase db;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = NoorDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('Drift Schema Version 2 Migration & Tables (WP-1.1 & WP-1.2)', () {
    test('Drift schemaVersion is 2 and v2 tables are functional', () async {
      expect(db.schemaVersion, equals(2));

      // Insert and query DailyWorshipRecords
      await db.into(db.dailyWorshipRecords).insert(
            DailyWorshipRecordsCompanion.insert(
              dateString: '2026-10-15',
              fajr: const Value(true),
              dhuhr: const Value(true),
              asr: const Value(true),
              maghrib: const Value(true),
              isha: const Value(true),
              quranPagesRead: const Value(20),
              morningAdhkar: const Value(true),
              eveningAdhkar: const Value(true),
              sleepAdhkar: const Value(false),
              isExcused: const Value(false),
            ),
          );

      final worshipRows = await db.select(db.dailyWorshipRecords).get();
      expect(worshipRows.length, equals(1));
      expect(worshipRows.first.dateString, equals('2026-10-15'));
      expect(worshipRows.first.fajr, isTrue);
      expect(worshipRows.first.quranPagesRead, equals(20));

      // Insert and query KhatmahPlans
      final now = DateTime.utc(2026, 10, 15);
      await db.into(db.khatmahPlans).insert(
            KhatmahPlansCompanion.insert(
              isActive: const Value(true),
              targetDays: const Value(30),
              startDate: now,
              startPage: const Value(1),
              currentPage: const Value(100),
              dailyPagesReadToday: const Value(10),
              lastReadDate: now,
            ),
          );

      final planRows = await db.select(db.khatmahPlans).get();
      expect(planRows.length, equals(1));
      expect(planRows.first.isActive, isTrue);
      expect(planRows.first.currentPage, equals(100));
      expect(planRows.first.targetDays, equals(30));
    });

    test('WorshipTrackingRepository persists and reads via Drift database', () async {
      final repo = WorshipTrackingRepository(db: db);
      final date = DateTime.utc(2026, 10, 15);

      await repo.saveRecord(
        const DailyWorshipRecord(
          dateString: '2026-10-15',
          fajr: true,
          dhuhr: true,
          quranPagesRead: 15,
        ),
      );

      final record = await repo.getRecordForDate(date);
      expect(record.dateString, equals('2026-10-15'));
      expect(record.fajr, isTrue);
      expect(record.dhuhr, isTrue);
      expect(record.asr, isFalse);
      expect(record.quranPagesRead, equals(15));
    });

    test('KhatmahRepository persists and reads via Drift database', () async {
      final repo = KhatmahRepository(db: db);
      final now = DateTime.now();

      final plan = KhatmahPlan(
        isActive: true,
        targetDays: 60,
        startDate: now,
        startPage: 1,
        currentPage: 50,
        dailyPagesReadToday: 5,
        lastReadDate: now,
      );

      await repo.savePlan(plan);

      final loaded = await repo.getPlan();
      expect(loaded.isActive, isTrue);
      expect(loaded.targetDays, equals(60));
      expect(loaded.currentPage, equals(50));
      expect(loaded.dailyPagesReadToday, equals(5));

      await repo.clearPlan();
      final cleared = await repo.getPlan();
      expect(cleared.isActive, isFalse);
    });
  });

  group('LegacyPreferencesMigrator (WP-1.1)', () {
    test('migrates legacy SharedPreferences worship and khatmah records to Drift', () async {
      SharedPreferences.setMockInitialValues({
        'worship_record_2026-10-10': jsonEncode({
          'date': '2026-10-10',
          'fajr': true,
          'dhuhr': true,
          'asr': false,
          'maghrib': true,
          'isha': false,
          'pages': 10,
          'morningAdhkar': true,
          'eveningAdhkar': false,
          'sleepAdhkar': false,
          'isExcused': false,
        }),
        'worship_record_2026-10-11': jsonEncode({
          'date': '2026-10-11',
          'fajr': false,
          'dhuhr': false,
          'asr': false,
          'maghrib': false,
          'isha': false,
          'pages': 2,
          'morningAdhkar': false,
          'eveningAdhkar': false,
          'sleepAdhkar': false,
          'isExcused': true,
        }),
        'khatmah_active': true,
        'khatmah_target_days': 45,
        'khatmah_start_date': 1760000000000,
        'khatmah_start_page': 1,
        'khatmah_current_page': 75,
        'khatmah_daily_pages': 8,
        'khatmah_last_read_date': 1760050000000,
      });

      final prefs = await SharedPreferences.getInstance();
      const migrator = LegacyPreferencesMigrator();

      final migrated = await migrator.migrateIfNeeded(db, preferences: prefs);
      expect(migrated, isTrue);
      expect(prefs.getBool(LegacyPreferencesMigrator.migrationMarkerKey), isTrue);

      // Verify Drift dailyWorshipRecords
      final worshipRecords = await db.select(db.dailyWorshipRecords).get();
      expect(worshipRecords.length, equals(2));

      final rec1 = worshipRecords.firstWhere((r) => r.dateString == '2026-10-10');
      expect(rec1.fajr, isTrue);
      expect(rec1.dhuhr, isTrue);
      expect(rec1.asr, isFalse);
      expect(rec1.quranPagesRead, equals(10));
      expect(rec1.isExcused, isFalse);

      final rec2 = worshipRecords.firstWhere((r) => r.dateString == '2026-10-11');
      expect(rec2.isExcused, isTrue);
      expect(rec2.quranPagesRead, equals(2));

      // Verify Drift khatmahPlans
      final plans = await db.select(db.khatmahPlans).get();
      expect(plans.length, equals(1));
      expect(plans.first.isActive, isTrue);
      expect(plans.first.targetDays, equals(45));
      expect(plans.first.currentPage, equals(75));
      expect(plans.first.dailyPagesReadToday, equals(8));

      // Second run is idempotent
      final secondRun = await migrator.migrateIfNeeded(db, preferences: prefs);
      expect(secondRun, isFalse);
    });

    test('safely skips malformed legacy entries without failing', () async {
      SharedPreferences.setMockInitialValues({
        'worship_record_bad_json': '{invalid json',
        'worship_record_2026-10-12': jsonEncode({
          'date': '2026-10-12',
          'fajr': true,
          'pages': 5,
        }),
      });

      final prefs = await SharedPreferences.getInstance();
      const migrator = LegacyPreferencesMigrator();

      final migrated = await migrator.migrateIfNeeded(db, preferences: prefs);
      expect(migrated, isTrue);

      final worshipRecords = await db.select(db.dailyWorshipRecords).get();
      expect(worshipRecords.length, equals(1));
      expect(worshipRecords.first.dateString, equals('2026-10-12'));
      expect(worshipRecords.first.fajr, isTrue);
    });
  });

  group('File-Backed V1 to V2 Migration & Concurrency Regression (WP-1.1 & WP-1.2)', () {
    test('upgrades real file-backed V1 SQLite database without locking and preserves user data', () async {
      final tempDir = Directory.systemTemp.createTempSync('noor_v1_migration_');
      final tempFile = File('${tempDir.path}/noor_v1.sqlite');

      // 1. Copy bundled asset to temp file
      final assetFile = File('assets/database/noor.sqlite');
      await assetFile.copy(tempFile.path);

      // 2. Prepare raw V1 state: set user_version = 1, journal_mode = delete, and insert pre-existing user records
      final rawDb = sqlite3.open(tempFile.path);
      rawDb.execute('PRAGMA user_version = 1;');
      rawDb.execute('PRAGMA journal_mode = DELETE;');
      rawDb.execute('''
        INSERT OR REPLACE INTO app_settings (id, language_code, theme_mode, calculation_method, madhhab, manual_adjustment_minutes)
        VALUES (1, 'ar', 'dark', 'muslim_world_league', 'shafi', 5.0);
      ''');
      rawDb.execute('''
        INSERT OR REPLACE INTO bookmarks (content_id, note)
        VALUES ('quran:ayah:1:1', 'Test bookmark before migration');
      ''');
      rawDb.close();

      // 3. Set up mock legacy SharedPreferences with worship records and khatmah plan
      SharedPreferences.setMockInitialValues({
        'worship_record_2026-10-10': jsonEncode({
          'date': '2026-10-10',
          'fajr': true,
          'dhuhr': true,
          'pages': 10,
        }),
        'worship_record_2026-10-11': jsonEncode({
          'date': '2026-10-11',
          'fajr': true,
          'maghrib': true,
          'pages': 5,
        }),
        'khatmah_active': true,
        'khatmah_target_days': 30,
        'khatmah_current_page': 42,
      });

      final prefs = await SharedPreferences.getInstance();

      // 4. Open with production-equivalent NativeDatabase.createInBackground with WAL setup
      final fileDb = NoorDatabase.forTesting(
        NativeDatabase.createInBackground(
          tempFile,
          setup: conn.setupDatabaseConnection,
        ),
      );

      try {
        const initializer = AppInitializer();
        final initResult = await initializer.initialize(
          database: fileDb,
          preferences: prefs,
        );

        expect(initResult.isSuccess, isTrue);

        // 5. Verify Drift schema version is 2
        expect(fileDb.schemaVersion, equals(2));

        // 6. Verify pre-existing data survived (settings and user bookmark)
        final setting = await (fileDb.select(fileDb.appSettings)
              ..where((tbl) => tbl.id.equals(1)))
            .getSingleOrNull();
        expect(setting, isNotNull);
        expect(setting?.languageCode, equals('ar'));
        expect(setting?.themeMode, equals('dark'));
        expect(setting?.manualAdjustmentMinutes, equals(5.0));

        final bookmark = await (fileDb.select(fileDb.bookmarks)
              ..where((tbl) => tbl.contentId.equals('quran:ayah:1:1')))
            .getSingleOrNull();
        expect(bookmark, isNotNull);
        expect(bookmark?.contentId, equals('quran:ayah:1:1'));
        expect(bookmark?.note, equals('Test bookmark before migration'));

        // 7. Verify Quran seed content survived
        final surahs = await fileDb.select(fileDb.surahs).get();
        expect(surahs, isNotEmpty);
        expect(surahs.first.number, equals(1));

        // 8. Verify V2 worship records table created and migrated
        final worshipRows = await fileDb.select(fileDb.dailyWorshipRecords).get();
        expect(worshipRows.length, equals(2));
        final rec1 = worshipRows.firstWhere((r) => r.dateString == '2026-10-10');
        expect(rec1.fajr, isTrue);
        expect(rec1.dhuhr, isTrue);
        expect(rec1.quranPagesRead, equals(10));

        // 9. Verify V2 khatmah plans table created and migrated
        final planRows = await fileDb.select(fileDb.khatmahPlans).get();
        expect(planRows.length, equals(1));
        expect(planRows.first.isActive, isTrue);
        expect(planRows.first.currentPage, equals(42));

        // 10. Verify idempotent second run
        final secondInit = await initializer.initialize(
          database: fileDb,
          preferences: prefs,
        );
        expect(secondInit.isSuccess, isTrue);
      } finally {
        await fileDb.close();
        if (tempDir.existsSync()) {
          tempDir.deleteSync(recursive: true);
        }
      }
    });
  });
}

