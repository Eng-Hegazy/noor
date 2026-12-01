import 'dart:async';
import 'dart:convert';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/data/database/drift/noor_database.dart';
import 'package:noor/data/database/drift/tables/content_provenance_tables.dart';
import 'package:noor/services/backup/backup_restore_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late NoorDatabase db;
  late BackupRestoreService service;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = NoorDatabase.forTesting(NativeDatabase.memory());
    service = BackupRestoreService(db);

    // Seed required content sources and items for foreign keys
    final sourceId = await db.into(db.contentSources).insert(
          ContentSourcesCompanion.insert(
            name: 'Tanzil Project',
            sourceUrl: 'https://tanzil.net',
            license: 'CC BY 3.0',
            attributionText: 'Arabic text: Tanzil Project',
            licenseDocUrl: 'https://tanzil.net/docs/text_license',
          ),
        );

    await db.into(db.surahs).insert(
          SurahsCompanion.insert(
            number: const Value(1),
            nameArabic: 'الفاتحة',
            nameTransliteration: 'Al-Fatihah',
            nameEnglish: 'The Opening',
            ayahCount: 7,
            revelationPlace: 'meccan',
          ),
        );

    await db.into(db.religiousContentItems).insert(
          ReligiousContentItemsCompanion.insert(
            contentId: 'quran:1:1',
            type: ReligiousContentType.quranAyah,
            reference: 'Q1:1',
            arabicText: const Value('بِسْمِ اللَّهِ'),
            sourceId: sourceId,
            contentVersion: 'v1.0',
            importedAt: DateTime.utc(2026, 1, 1),
            verificationStatus: const Value(VerificationStatus.verified),
          ),
        );

    await db.into(db.religiousContentItems).insert(
          ReligiousContentItemsCompanion.insert(
            contentId: 'quran:1:2',
            type: ReligiousContentType.quranAyah,
            reference: 'Q1:2',
            arabicText: const Value('الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ'),
            sourceId: sourceId,
            contentVersion: 'v1.0',
            importedAt: DateTime.utc(2026, 1, 1),
            verificationStatus: const Value(VerificationStatus.verified),
          ),
        );
  });

  tearDown(() async {
    await db.close();
  });

  group('BackupRestoreService - Safety, Validation & Atomicity (WP-1.3)', () {
    test('rejects malformed JSON syntax cleanly without throwing uncaught exceptions', () async {
      final result = await service.restoreBackupJson('{broken json:');
      expect(result.success, isFalse);
      expect(result.errorMessage, contains('Invalid JSON syntax'));
    });

    test('rejects non-object root JSON', () async {
      final result = await service.restoreBackupJson('["item1", "item2"]');
      expect(result.success, isFalse);
      expect(result.errorMessage, contains('root must be a JSON object'));
    });

    test('rejects non-NOOR backup format', () async {
      final result = await service.restoreBackupJson(
        jsonEncode({
          'format': 'other_app_backup',
          'version': 1,
        }),
      );
      expect(result.success, isFalse);
      expect(result.errorMessage, contains("Invalid format: 'other_app_backup'"));
    });

    test('rejects unsupported backup versions', () async {
      final resultFuture = await service.restoreBackupJson(
        jsonEncode({
          'format': 'noor_backup',
          'version': 3, // Unsupported future version (supported: 1 and 2)
        }),
      );
      expect(resultFuture.success, isFalse);
      expect(resultFuture.errorMessage, contains('Unsupported backup version: 3'));

      final resultZero = await service.restoreBackupJson(
        jsonEncode({
          'format': 'noor_backup',
          'version': 0,
        }),
      );
      expect(resultZero.success, isFalse);
      expect(resultZero.errorMessage, contains('Unsupported backup version: 0'));

      final resultNegative = await service.restoreBackupJson(
        jsonEncode({
          'format': 'noor_backup',
          'version': -1,
        }),
      );
      expect(resultNegative.success, isFalse);
      expect(resultNegative.errorMessage, contains('Unsupported backup version: -1'));
    });

    test('rejects payloads with invalid field types and out-of-range bounds', () async {
      // 1. Invalid Surah number (> 114)
      final invalidSurahResult = await service.restoreBackupJson(
        jsonEncode({
          'format': 'noor_backup',
          'version': 1,
          'khatmahProgress': [
            {
              'startedAt': DateTime.now().toIso8601String(),
              'lastReadSurah': 115, // Out of range
            },
          ],
        }),
      );
      expect(invalidSurahResult.success, isFalse);
      expect(invalidSurahResult.errorMessage, contains('lastReadSurah must be an integer between 1 and 114'));

      // 2. Negative tasbeeh counter
      final negativeTasbeehResult = await service.restoreBackupJson(
        jsonEncode({
          'format': 'noor_backup',
          'version': 1,
          'tasbeehCounters': [
            {
              'label': 'SubhanAllah',
              'count': -5,
            },
          ],
        }),
      );
      expect(negativeTasbeehResult.success, isFalse);
      expect(negativeTasbeehResult.errorMessage, contains('count must be an integer between 0 and 10,000,000'));

      // 3. Malformed date in worship records
      final badDateResult = await service.restoreBackupJson(
        jsonEncode({
          'format': 'noor_backup',
          'version': 1,
          'worshipRecords': [
            {
              'date': '15-10-2026', // Bad format (must be YYYY-MM-DD)
              'fajr': true,
            },
          ],
        }),
      );
      expect(badDateResult.success, isFalse);
      expect(badDateResult.errorMessage, contains("date must be a valid 'YYYY-MM-DD' date string"));
    });

    test('handles duplicate records inside backup gracefully', () async {
      final duplicatePayload = jsonEncode({
        'format': 'noor_backup',
        'version': 1,
        'bookmarks': [
          {
            'contentId': 'quran:1:1',
            'note': 'Initial Note',
            'createdAt': '2026-10-01T10:00:00Z',
          },
          {
            'contentId': 'quran:1:1', // Duplicate contentId
            'note': 'Updated Note',
            'createdAt': '2026-10-02T10:00:00Z',
          },
        ],
        'tasbeehCounters': [
          {
            'label': 'Astaghfirullah',
            'count': 10,
          },
          {
            'label': 'Astaghfirullah', // Duplicate label
            'count': 50,
          },
        ],
      });

      final result = await service.restoreBackupJson(duplicatePayload);
      expect(result.success, isTrue);

      // Bookmarks should be deduplicated
      final bookmarks = await db.select(db.bookmarks).get();
      expect(bookmarks.length, equals(1));
      expect(bookmarks.first.contentId, equals('quran:1:1'));
      expect(bookmarks.first.note, equals('Updated Note'));

      // Tasbeeh should have only 1 entry
      final tasbeeh = await db.select(db.tasbeehCounters).get();
      expect(tasbeeh.length, equals(1));
      expect(tasbeeh.first.label, equals('Astaghfirullah'));
      expect(tasbeeh.first.count, equals(50));
    });

    test('preserves existing user data during restore (non-destructive merge)', () async {
      // 1. Seed existing user data
      await db.into(db.bookmarks).insert(
            BookmarksCompanion.insert(
              contentId: 'quran:1:1',
              note: const Value('Original user note for 1:1'),
            ),
          );

      await db.into(db.tasbeehCounters).insert(
            TasbeehCountersCompanion.insert(
              label: 'existing_counter',
              count: const Value(77),
            ),
          );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'worship_record_2026-10-01',
        jsonEncode({'date': '2026-10-01', 'fajr': true}),
      );

      // 2. Prepare backup containing DIFFERENT items
      final backupJson = jsonEncode({
        'format': 'noor_backup',
        'version': 1,
        'bookmarks': [
          {
            'contentId': 'quran:1:2',
            'note': 'Restored note for 1:2',
          },
        ],
        'tasbeehCounters': [
          {
            'label': 'restored_counter',
            'count': 100,
          },
        ],
        'worshipRecords': [
          {
            'date': '2026-10-15',
            'dhuhr': true,
          },
        ],
      });

      final result = await service.restoreBackupJson(backupJson);
      expect(result.success, isTrue);

      // 3. Verify BOTH original and restored bookmarks exist
      final allBookmarks = await db.select(db.bookmarks).get();
      expect(allBookmarks.length, equals(2));
      expect(allBookmarks.any((b) => b.contentId == 'quran:1:1' && b.note == 'Original user note for 1:1'), isTrue);
      expect(allBookmarks.any((b) => b.contentId == 'quran:1:2' && b.note == 'Restored note for 1:2'), isTrue);

      // 4. Verify BOTH original and restored tasbeeh exist
      final allTasbeeh = await db.select(db.tasbeehCounters).get();
      expect(allTasbeeh.length, equals(2));
      expect(allTasbeeh.any((t) => t.label == 'existing_counter' && t.count == 77), isTrue);
      expect(allTasbeeh.any((t) => t.label == 'restored_counter' && t.count == 100), isTrue);

      // 5. Verify BOTH worship records in SharedPreferences exist
      expect(prefs.getString('worship_record_2026-10-01'), isNotNull);
      expect(prefs.getString('worship_record_2026-10-15'), isNotNull);
    });

    test('atomic rollback on mid-restore failure preserves original database and prefs state', () async {
      // 1. Initial user state
      await db.into(db.bookmarks).insert(
            BookmarksCompanion.insert(
              contentId: 'quran:1:1',
              note: const Value('Original untouched note'),
            ),
          );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'worship_record_2026-10-01',
        jsonEncode({'date': '2026-10-01', 'fajr': true}),
      );

      // 2. Backup payload has one valid bookmark and one INVALID contentId that triggers foreign key failure
      final failingBackupJson = jsonEncode({
        'format': 'noor_backup',
        'version': 1,
        'bookmarks': [
          {
            'contentId': 'quran:1:2', // Valid item
            'note': 'Should be rolled back',
          },
          {
            'contentId': 'non_existent_foreign_key_id', // Triggers FK constraint exception
            'note': 'Will fail foreign key',
          },
        ],
        'worshipRecords': [
          {
            'date': '2026-10-15',
            'maghrib': true,
          }
        ],
      });

      final result = await service.restoreBackupJson(failingBackupJson);
      expect(result.success, isFalse);
      expect(result.errorMessage, contains('Restore failed and changes were rolled back'));

      // 3. Verify SQLite rolled back completely: only original bookmark remains
      final bookmarksAfter = await db.select(db.bookmarks).get();
      expect(bookmarksAfter.length, equals(1));
      expect(bookmarksAfter.first.contentId, equals('quran:1:1'));
      expect(bookmarksAfter.first.note, equals('Original untouched note'));

      // 4. Verify SharedPreferences was NOT mutated
      expect(prefs.getString('worship_record_2026-10-01'), isNotNull);
      expect(prefs.getString('worship_record_2026-10-15'), isNull);
    });

    test('full roundtrip export and restore on clean install', () async {
      await db.into(db.bookmarks).insert(
            BookmarksCompanion.insert(
              contentId: 'quran:1:1',
              note: const Value('Exported note'),
            ),
          );

      await db.into(db.tasbeehCounters).insert(
            TasbeehCountersCompanion.insert(
              label: 'Tahmeed',
              count: const Value(33),
              targetCount: const Value(33),
            ),
          );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'worship_record_2026-10-15',
        jsonEncode({
          'date': '2026-10-15',
          'fajr': true,
          'dhuhr': true,
          'asr': true,
          'maghrib': true,
          'isha': true,
          'pages': 20,
          'isExcused': false,
        }),
      );

      final exportedJson = await service.exportBackupJson();
      expect(exportedJson, isNotEmpty);

      // Restore to a fresh database and prefs
      final cleanDb = NoorDatabase.forTesting(NativeDatabase.memory());
      final sourceId = await cleanDb.into(cleanDb.contentSources).insert(
            ContentSourcesCompanion.insert(
              name: 'Tanzil Project',
              sourceUrl: 'https://tanzil.net',
              license: 'CC BY 3.0',
              attributionText: 'Arabic text: Tanzil Project',
              licenseDocUrl: 'https://tanzil.net/docs/text_license',
            ),
          );
      await cleanDb.into(cleanDb.religiousContentItems).insert(
            ReligiousContentItemsCompanion.insert(
              contentId: 'quran:1:1',
              type: ReligiousContentType.quranAyah,
              reference: 'Q1:1',
              arabicText: const Value('بِسْمِ اللَّهِ'),
              sourceId: sourceId,
              contentVersion: 'v1.0',
              importedAt: DateTime.utc(2026, 1, 1),
              verificationStatus: const Value(VerificationStatus.verified),
            ),
          );

      await prefs.clear();

      final cleanService = BackupRestoreService(cleanDb);
      final restoreResult = await cleanService.restoreBackupJson(exportedJson);

      expect(restoreResult.success, isTrue);
      expect(restoreResult.bookmarksCount, equals(1));
      expect(restoreResult.tasbeehCount, equals(1));
      expect(restoreResult.worshipRecordsCount, equals(1));

      final restoredBookmarks = await cleanDb.select(cleanDb.bookmarks).get();
      expect(restoredBookmarks.first.note, equals('Exported note'));

      final restoredTasbeeh = await cleanDb.select(cleanDb.tasbeehCounters).get();
      expect(restoredTasbeeh.first.label, equals('Tahmeed'));
      expect(restoredTasbeeh.first.count, equals(33));

      expect(prefs.getString('worship_record_2026-10-15'), isNotNull);

      await cleanDb.close();
    });

    test('failure-injection: SharedPreferences write failure after database changes roll back both stores cleanly', () async {
      // 1. Initial user state in SQLite and SharedPreferences
      await db.into(db.bookmarks).insert(
            BookmarksCompanion.insert(
              contentId: 'quran:1:1',
              note: const Value('Original untouched bookmark note'),
            ),
          );

      await db.into(db.tasbeehCounters).insert(
            TasbeehCountersCompanion.insert(
              label: 'orig_tasbeeh',
              count: const Value(33),
              targetCount: const Value(33),
            ),
          );

      await db.into(db.appSettings).insert(
            AppSettingsCompanion.insert(
              id: const Value(1),
              languageCode: const Value('ar'),
              themeMode: const Value('dark'),
            ),
            mode: InsertMode.insertOrReplace,
          );

      await db.into(db.notificationPreferences).insert(
            NotificationPreferencesCompanion.insert(
              prayerName: 'fajr',
              enabled: const Value(false),
              offsetMinutes: const Value(10),
            ),
          );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'worship_record_2026-10-01',
        jsonEncode({'date': '2026-10-01', 'fajr': true}),
      );

      // 2. Prepare backup containing valid new bookmarks, settings, and worship records
      final backupJson = jsonEncode({
        'format': 'noor_backup',
        'version': 1,
        'bookmarks': [
          {
            'contentId': 'quran:1:2',
            'note': 'Restored bookmark note',
          },
        ],
        'tasbeehCounters': [
          {
            'label': 'restored_tasbeeh',
            'count': 99,
          },
        ],
        'appSettings': {
          'languageCode': 'en',
          'themeMode': 'light',
        },
        'notificationPreferences': [
          {
            'prayerName': 'fajr',
            'enabled': true,
            'offsetMinutes': 0,
          },
        ],
        'worshipRecords': [
          {
            'date': '2026-10-15',
            'dhuhr': true,
          },
        ],
      });

      // 3. Force failure on SharedPreferences write (after SQLite changes would have committed)
      final result = await service.restoreBackupJson(
        backupJson,
        onPrefWrite: (key, value) async {
          throw Exception('Injected SharedPreferences I/O disk failure');
        },
      );

      expect(result.success, isFalse);
      expect(result.errorMessage, contains('Injected SharedPreferences I/O disk failure'));

      // 4. Verify SQLite was completely rolled back to pre-restore snapshot
      final bookmarksAfter = await db.select(db.bookmarks).get();
      expect(bookmarksAfter.length, equals(1));
      expect(bookmarksAfter.first.contentId, equals('quran:1:1'));
      expect(bookmarksAfter.first.note, equals('Original untouched bookmark note'));

      final tasbeehAfter = await db.select(db.tasbeehCounters).get();
      expect(tasbeehAfter.length, equals(1));
      expect(tasbeehAfter.first.label, equals('orig_tasbeeh'));
      expect(tasbeehAfter.first.count, equals(33));

      final settingsAfter = await db.select(db.appSettings).getSingle();
      expect(settingsAfter.languageCode, equals('ar'));
      expect(settingsAfter.themeMode, equals('dark'));

      final notifAfter = await (db.select(db.notificationPreferences)
            ..where((n) => n.prayerName.equals('fajr')))
          .getSingle();
      expect(notifAfter.enabled, isFalse);
      expect(notifAfter.offsetMinutes, equals(10));

      // 5. Verify SharedPreferences was completely rolled back
      expect(prefs.getString('worship_record_2026-10-01'), isNotNull);
      expect(prefs.getString('worship_record_2026-10-15'), isNull);

      // 6. Verify journal was cleaned up
      expect(prefs.getString(BackupRestoreService.restoreJournalKey), isNull);
    });

    test('durable journal recovery restores consistent state after simulated crash/termination', () async {
      final prefs = await SharedPreferences.getInstance();

      // 1. Initial state
      await db.into(db.bookmarks).insert(
            BookmarksCompanion.insert(
              contentId: 'quran:1:1',
              note: const Value('Original persistent note'),
            ),
          );
      await prefs.setString(
        'worship_record_2026-10-01',
        jsonEncode({'date': '2026-10-01', 'fajr': true}),
      );

      // 2. Simulate interrupted restore: write a pending journal representing pre-restore state,
      // while database and prefs have dirty/uncommitted restore data
      await db.into(db.bookmarks).insert(
            BookmarksCompanion.insert(
              contentId: 'quran:1:2',
              note: const Value('Orphaned bookmark from interrupted restore'),
            ),
          );
      await prefs.setString(
        'worship_record_2026-10-15',
        jsonEncode({'date': '2026-10-15', 'isha': true}),
      );

      final journal = {
        'status': 'in_progress',
        'startedAt': DateTime.now().toUtc().toIso8601String(),
        'sqliteSnapshot': {
          'bookmarks': [
            {
              'contentId': 'quran:1:1',
              'note': 'Original persistent note',
              'createdAt': DateTime.utc(2026, 1, 1).toIso8601String(),
            },
          ],
          'khatmah': <Map<String, dynamic>>[],
          'tasbeeh': <Map<String, dynamic>>[],
          'appSettings': null,
          'notifications': <Map<String, dynamic>>[],
        },
        'prefsSnapshot': {
          'worship_record_2026-10-01': jsonEncode({'date': '2026-10-01', 'fajr': true}),
        },
      };
      await prefs.setString(BackupRestoreService.restoreJournalKey, jsonEncode(journal));

      // 3. Execute crash recovery
      final recovered = await service.recoverPendingRestore();
      expect(recovered.isSuccess, isTrue);
      expect(recovered.status, equals(RecoveryStatus.recoveredSuccessfully));

      // 4. Verify SQLite was rolled back to snapshot (orphaned bookmark removed)
      final bookmarksAfter = await db.select(db.bookmarks).get();
      expect(bookmarksAfter.length, equals(1));
      expect(bookmarksAfter.first.contentId, equals('quran:1:1'));
      expect(bookmarksAfter.first.note, equals('Original persistent note'));

      // 5. Verify SharedPreferences was rolled back (orphaned worship removed)
      expect(prefs.getString('worship_record_2026-10-01'), isNotNull);
      expect(prefs.getString('worship_record_2026-10-15'), isNull);

      // 6. Verify journal was cleared
      expect(prefs.getString(BackupRestoreService.restoreJournalKey), isNull);
    });

    test('SQLite rollback failure: journal remains and a later retry succeeds', () async {
      final prefs = await SharedPreferences.getInstance();

      // 1. Setup pre-restore snapshot state
      await db.into(db.bookmarks).insert(
            BookmarksCompanion.insert(
              contentId: 'quran:1:1',
              note: const Value('Pre-restore bookmark'),
            ),
          );
      await prefs.setString(
        'worship_record_2026-10-01',
        jsonEncode({'date': '2026-10-01', 'fajr': true}),
      );

      // 2. Setup orphaned restore state (dirty data)
      await db.into(db.bookmarks).insert(
            BookmarksCompanion.insert(
              contentId: 'quran:1:2',
              note: const Value('Dirty bookmark from interrupted restore'),
            ),
          );
      await prefs.setString(
        'worship_record_2026-10-15',
        jsonEncode({'date': '2026-10-15', 'isha': true}),
      );

      // 3. Write a pending journal
      final journal = {
        'status': 'in_progress',
        'startedAt': DateTime.now().toUtc().toIso8601String(),
        'sqliteSnapshot': {
          'bookmarks': [
            {
              'contentId': 'quran:1:1',
              'note': 'Pre-restore bookmark',
              'createdAt': DateTime.utc(2026, 1, 1).toIso8601String(),
            },
          ],
          'khatmah': <Map<String, dynamic>>[],
          'tasbeeh': <Map<String, dynamic>>[],
          'appSettings': null,
          'notifications': <Map<String, dynamic>>[],
        },
        'prefsSnapshot': {
          'worship_record_2026-10-01': jsonEncode({'date': '2026-10-01', 'fajr': true}),
        },
      };
      await prefs.setString(BackupRestoreService.restoreJournalKey, jsonEncode(journal));

      // 4. First recovery attempt: SQLite rollback throws an error
      final firstResult = await service.recoverPendingRestore(
        onSqliteRollbackHook: () async {
          throw Exception('Simulated SQLite database locked failure');
        },
      );

      expect(firstResult.status, equals(RecoveryStatus.recoveryFailed));
      expect(firstResult.errorMessage, contains('Simulated SQLite database locked failure'));

      // CRITICAL: Journal MUST remain intact so it can be retried!
      expect(prefs.getString(BackupRestoreService.restoreJournalKey), isNotNull);

      // Dirty data still exists because rollback failed
      final bookmarksAfterFail = await db.select(db.bookmarks).get();
      expect(bookmarksAfterFail.length, equals(2));

      // 5. Second recovery attempt (Retry without failure hook): must succeed!
      final retryResult = await service.recoverPendingRestore();
      expect(retryResult.status, equals(RecoveryStatus.recoveredSuccessfully));

      // Both stores are now cleanly restored
      final bookmarksAfterRetry = await db.select(db.bookmarks).get();
      expect(bookmarksAfterRetry.length, equals(1));
      expect(bookmarksAfterRetry.first.contentId, equals('quran:1:1'));
      expect(bookmarksAfterRetry.first.note, equals('Pre-restore bookmark'));

      expect(prefs.getString('worship_record_2026-10-01'), isNotNull);
      expect(prefs.getString('worship_record_2026-10-15'), isNull);

      // Journal is now removed only because recovery succeeded
      expect(prefs.getString(BackupRestoreService.restoreJournalKey), isNull);
    });

    test('malformed/incomplete journal: data is not silently left partially restored while journal is discarded', () async {
      final prefs = await SharedPreferences.getInstance();

      // Dirty state left from interrupted operation
      await db.into(db.bookmarks).insert(
            BookmarksCompanion.insert(
              contentId: 'quran:1:2',
              note: const Value('Dirty bookmark'),
            ),
          );

      // 1. Test malformed JSON
      await prefs.setString(BackupRestoreService.restoreJournalKey, '{corrupted_json:');

      final malformedResult = await service.recoverPendingRestore();
      expect(malformedResult.status, equals(RecoveryStatus.corruptJournal));
      expect(malformedResult.errorMessage, contains('Malformed journal JSON syntax'));
      // Journal must NOT be deleted silently!
      expect(prefs.getString(BackupRestoreService.restoreJournalKey), equals('{corrupted_json:'));

      // 2. Test incomplete journal (missing required snapshot fields)
      await prefs.setString(
        BackupRestoreService.restoreJournalKey,
        jsonEncode({
          'status': 'in_progress',
          // missing sqliteSnapshot and prefsSnapshot
        }),
      );

      final incompleteResult = await service.recoverPendingRestore();
      expect(incompleteResult.status, equals(RecoveryStatus.corruptJournal));
      expect(incompleteResult.errorMessage, contains('missing valid'));
      // Journal must NOT be deleted silently!
      expect(prefs.getString(BackupRestoreService.restoreJournalKey), isNotNull);

      // Dirty data was NOT falsely discarded or claimed clean
      final bookmarks = await db.select(db.bookmarks).get();
      expect(bookmarks.length, equals(1));
    });

    test('startup recovery ordering: consumers cannot proceed before recovery completes', () async {
      final prefs = await SharedPreferences.getInstance();

      // Setup dirty data and a pending journal
      await db.into(db.bookmarks).insert(
            BookmarksCompanion.insert(
              contentId: 'quran:1:2',
              note: const Value('Dirty uncommitted bookmark'),
            ),
          );

      final journal = {
        'status': 'in_progress',
        'startedAt': DateTime.now().toUtc().toIso8601String(),
        'sqliteSnapshot': {
          'bookmarks': <Map<String, dynamic>>[],
          'khatmah': <Map<String, dynamic>>[],
          'tasbeeh': <Map<String, dynamic>>[],
          'appSettings': null,
          'notifications': <Map<String, dynamic>>[],
        },
        'prefsSnapshot': <String, dynamic>{},
      };
      await prefs.setString(BackupRestoreService.restoreJournalKey, jsonEncode(journal));

      // Controlled recovery with a Completer to verify ordering
      final recoveryGate = Completer<void>();
      bool consumerProceeded = false;

      final orderedService = BackupRestoreService(
        db,
        onSqliteRollbackHook: () async {
          await recoveryGate.future;
        },
      );

      // Consumer starts an operation that awaits ensureInitialized()
      final consumerFuture = Future(() async {
        await orderedService.ensureInitialized();
        consumerProceeded = true;
      });

      // Verify that consumer has NOT proceeded yet while recovery is held at gate
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(consumerProceeded, isFalse);

      // Release the recovery gate
      recoveryGate.complete();

      // Now consumer proceeds and completes
      await consumerFuture;
      expect(consumerProceeded, isTrue);

      // Verify that by the time the consumer proceeded, recovery had already rolled back the dirty data
      final bookmarksAfter = await db.select(db.bookmarks).get();
      expect(bookmarksAfter, isEmpty);
    });

    test('successful recovery: journal is removed only after both stores are restored', () async {
      final prefs = await SharedPreferences.getInstance();

      // Pre-restore state
      await db.into(db.bookmarks).insert(
            BookmarksCompanion.insert(
              contentId: 'quran:1:1',
              note: const Value('Original note'),
            ),
          );
      await prefs.setString(
        'worship_record_2026-10-01',
        jsonEncode({'date': '2026-10-01', 'fajr': true}),
      );

      // Dirty data
      await db.into(db.bookmarks).insert(
            BookmarksCompanion.insert(
              contentId: 'quran:1:2',
              note: const Value('Dirty bookmark'),
            ),
          );
      await prefs.setString(
        'worship_record_2026-10-15',
        jsonEncode({'date': '2026-10-15', 'isha': true}),
      );

      final journal = {
        'status': 'in_progress',
        'startedAt': DateTime.now().toUtc().toIso8601String(),
        'sqliteSnapshot': {
          'bookmarks': [
            {
              'contentId': 'quran:1:1',
              'note': 'Original note',
              'createdAt': DateTime.utc(2026, 1, 1).toIso8601String(),
            },
          ],
          'khatmah': <Map<String, dynamic>>[],
          'tasbeeh': <Map<String, dynamic>>[],
          'appSettings': null,
          'notifications': <Map<String, dynamic>>[],
        },
        'prefsSnapshot': {
          'worship_record_2026-10-01': jsonEncode({'date': '2026-10-01', 'fajr': true}),
        },
      };
      await prefs.setString(BackupRestoreService.restoreJournalKey, jsonEncode(journal));

      bool prefsRollbackChecked = false;

      final result = await service.recoverPendingRestore(
        onPrefsRollbackHook: () async {
          // While prefs rollback is executing, SQLite must ALREADY be restored, but journal NOT YET removed!
          final dbDuring = await db.select(db.bookmarks).get();
          expect(dbDuring.length, equals(1));
          expect(dbDuring.first.contentId, equals('quran:1:1'));
          expect(prefs.getString(BackupRestoreService.restoreJournalKey), isNotNull);
          prefsRollbackChecked = true;
        },
      );

      expect(prefsRollbackChecked, isTrue);
      expect(result.status, equals(RecoveryStatus.recoveredSuccessfully));

      // Both stores verified restored
      final bookmarksFinal = await db.select(db.bookmarks).get();
      expect(bookmarksFinal.length, equals(1));
      expect(bookmarksFinal.first.contentId, equals('quran:1:1'));
      expect(prefs.getString('worship_record_2026-10-01'), isNotNull);
      expect(prefs.getString('worship_record_2026-10-15'), isNull);

      // Journal is removed ONLY NOW
      expect(prefs.getString(BackupRestoreService.restoreJournalKey), isNull);
    });

    test('successful restore cleans up durable restore journal', () async {
      final prefs = await SharedPreferences.getInstance();

      final backupJson = jsonEncode({
        'format': 'noor_backup',
        'version': 1,
        'bookmarks': [
          {
            'contentId': 'quran:1:1',
            'note': 'Clean success note',
          },
        ],
        'worshipRecords': [
          {
            'date': '2026-10-15',
            'fajr': true,
          },
        ],
      });

      final result = await service.restoreBackupJson(backupJson);
      expect(result.success, isTrue);

      // Journal must be cleanly removed on success
      expect(prefs.getString(BackupRestoreService.restoreJournalKey), isNull);
    });

    test('direct service calls: recoveryFailed blocks exportBackupJson and restoreBackupJson with RecoveryRequiredException', () async {
      final prefs = await SharedPreferences.getInstance();

      final journal = {
        'status': 'in_progress',
        'startedAt': DateTime.now().toUtc().toIso8601String(),
        'sqliteSnapshot': {
          'bookmarks': <Map<String, dynamic>>[],
          'khatmah': <Map<String, dynamic>>[],
          'tasbeeh': <Map<String, dynamic>>[],
          'appSettings': null,
          'notifications': <Map<String, dynamic>>[],
        },
        'prefsSnapshot': <String, dynamic>{},
      };
      await prefs.setString(BackupRestoreService.restoreJournalKey, jsonEncode(journal));

      // Service that encounters rollback failure during recovery
      final failedService = BackupRestoreService(
        db,
        onSqliteRollbackHook: () async {
          throw Exception('Simulated I/O disk error during SQLite rollback');
        },
      );

      final recovery = await failedService.ensureInitialized();
      expect(recovery.status, equals(RecoveryStatus.recoveryFailed));

      // Attempting exportBackupJson must throw RecoveryRequiredException
      expect(
        () => failedService.exportBackupJson(),
        throwsA(
          isA<RecoveryRequiredException>().having(
            (e) => e.result.status,
            'status',
            equals(RecoveryStatus.recoveryFailed),
          ),
        ),
      );

      // Attempting restoreBackupJson must throw RecoveryRequiredException
      expect(
        () => failedService.restoreBackupJson('{"format":"noor_backup","version":1}'),
        throwsA(
          isA<RecoveryRequiredException>().having(
            (e) => e.result.status,
            'status',
            equals(RecoveryStatus.recoveryFailed),
          ),
        ),
      );

      // ensureReadyForOperations must throw RecoveryRequiredException
      expect(
        () => failedService.ensureReadyForOperations(),
        throwsA(isA<RecoveryRequiredException>()),
      );

      // Journal MUST remain intact in storage for future retries
      expect(prefs.getString(BackupRestoreService.restoreJournalKey), isNotNull);
    });

    test('direct service calls: corruptJournal blocks exportBackupJson and restoreBackupJson with RecoveryRequiredException', () async {
      final prefs = await SharedPreferences.getInstance();

      // Put malformed journal in storage
      await prefs.setString(
        BackupRestoreService.restoreJournalKey,
        '{"status":"in_progress", "sqliteSnapshot": null}', // Missing required snapshots
      );

      final corruptService = BackupRestoreService(db);
      final recovery = await corruptService.ensureInitialized();
      expect(recovery.status, equals(RecoveryStatus.corruptJournal));

      // Attempting exportBackupJson must throw RecoveryRequiredException
      expect(
        () => corruptService.exportBackupJson(),
        throwsA(
          isA<RecoveryRequiredException>().having(
            (e) => e.result.status,
            'status',
            equals(RecoveryStatus.corruptJournal),
          ),
        ),
      );

      // Attempting restoreBackupJson must throw RecoveryRequiredException
      expect(
        () => corruptService.restoreBackupJson('{"format":"noor_backup","version":1}'),
        throwsA(
          isA<RecoveryRequiredException>().having(
            (e) => e.result.status,
            'status',
            equals(RecoveryStatus.corruptJournal),
          ),
        ),
      );

      // Journal must NOT be deleted just because it is corrupt
      expect(prefs.getString(BackupRestoreService.restoreJournalKey), isNotNull);
    });

    test('direct service calls: successful retry unblocks service calls and permits export and restore', () async {
      final prefs = await SharedPreferences.getInstance();

      final journal = {
        'status': 'in_progress',
        'startedAt': DateTime.now().toUtc().toIso8601String(),
        'sqliteSnapshot': {
          'bookmarks': [
            {
              'contentId': 'quran:1:1',
              'note': 'Preserved note',
              'createdAt': DateTime.utc(2026, 1, 1).toIso8601String(),
            },
          ],
          'khatmah': <Map<String, dynamic>>[],
          'tasbeeh': <Map<String, dynamic>>[],
          'appSettings': null,
          'notifications': <Map<String, dynamic>>[],
        },
        'prefsSnapshot': <String, dynamic>{},
      };
      await prefs.setString(BackupRestoreService.restoreJournalKey, jsonEncode(journal));

      bool shouldFail = true;
      final retryableService = BackupRestoreService(
        db,
        onSqliteRollbackHook: () async {
          if (shouldFail) {
            throw Exception('Temporary lock failure');
          }
        },
      );

      final initialRecovery = await retryableService.ensureInitialized();
      expect(initialRecovery.status, equals(RecoveryStatus.recoveryFailed));

      // Blocked while in failed state
      expect(
        () => retryableService.exportBackupJson(),
        throwsA(isA<RecoveryRequiredException>()),
      );

      // Now resolve the failure and retry
      shouldFail = false;
      final retryResult = await retryableService.retryRecovery();
      expect(retryResult.status, equals(RecoveryStatus.recoveredSuccessfully));

      // Initialization future reflects success
      final afterRetry = await retryableService.ensureInitialized();
      expect(afterRetry.isSuccess, isTrue);

      // Export now succeeds!
      final exportedJson = await retryableService.exportBackupJson();
      expect(exportedJson, contains('noor_backup'));
      expect(exportedJson, contains('quran:1:1'));

      // Restore now succeeds!
      final restoreResult = await retryableService.restoreBackupJson(
        jsonEncode({
          'format': 'noor_backup',
          'version': 1,
          'bookmarks': [
            {'contentId': 'quran:1:2', 'note': 'Newly restored'},
          ],
        }),
      );
      expect(restoreResult.success, isTrue);

      // Journal was cleanly removed on successful recovery and restore
      expect(prefs.getString(BackupRestoreService.restoreJournalKey), isNull);
    });

    group('V2 Backup and Restore Extended Store Coverage', () {
      test('V1 archive imports cleanly without error and preserves backward compatibility', () async {
        final v1Json = jsonEncode({
          'format': 'noor_backup',
          'version': 1,
          'exportedAt': '2026-01-01T00:00:00.000Z',
          'bookmarks': [
            {
              'contentId': 'quran:1:1',
              'note': 'V1 Bookmark',
              'createdAt': '2026-01-01T00:00:00.000Z',
            },
          ],
          'tasbeehCounters': [
            {
              'label': 'SubhanAllah',
              'count': 33,
              'targetCount': 33,
              'lastResetAt': '2026-01-01T00:00:00.000Z',
            },
          ],
          'worshipRecords': [
            {
              'date': '2026-01-01',
              'fajr': true,
              'pages': 4,
            },
          ],
        });

        final result = await service.restoreBackupJson(v1Json);
        expect(result.success, isTrue);
        expect(result.bookmarksCount, equals(1));
        expect(result.tasbeehCount, equals(1));
        expect(result.worshipRecordsCount, equals(1));

        // Confirm database contains the imported V1 records
        final bookmarks = await db.select(db.bookmarks).get();
        expect(bookmarks.any((b) => b.contentId == 'quran:1:1'), isTrue);

        final tasbeeh = await db.select(db.tasbeehCounters).get();
        expect(tasbeeh.any((t) => t.label == 'SubhanAllah' && t.count == 33), isTrue);
      });

      test('V2 export includes all 8 feature stores and V1 stores with version 2', () async {
        // 1. Seed custom tables directly
        await service.restoreBackupJson(
          jsonEncode({
            'format': 'noor_backup',
            'version': 2,
            'bookmarks': [
              {'contentId': 'quran:1:1', 'note': 'Ayah note'},
            ],
            'tasbeehCounters': [
              {'label': 'Alhamdulillah', 'count': 100},
            ],
            'userNotes': [
              {
                'id': 'note_1',
                'title': 'Reflection on Fatihah',
                'content': 'Profound guidance on seeking help.',
                'surahNumber': 1,
                'ayahNumber': 1,
                'tags': ['fatihah', 'tafsir'],
                'createdAt': '2026-01-01T10:00:00.000Z',
                'updatedAt': '2026-01-01T10:00:00.000Z',
              },
            ],
            'personalHabits': [
              {
                'id': 'habit_duha',
                'title': 'Duha Prayer',
                'titleArabic': 'صلاة الضحى',
                'category': 'worship',
                'targetDaysPerWeek': 5,
                'isArchived': false,
                'createdAt': '2026-01-01T00:00:00.000Z',
                'iconName': 'wb_sunny_outlined',
              },
            ],
            'habitCompletions': [
              {
                'id': 'habit_duha_2026-01-01',
                'habitId': 'habit_duha',
                'dateString': '2026-01-01',
                'isCompleted': true,
              },
            ],
            'fastingRecords': [
              {
                'date': '2026-01-01',
                'type': 'voluntaryMonday',
                'isCompleted': true,
                'note': 'First fast of the year',
              },
            ],
            'qadaCounters': {
              'fajr': 12,
              'dhuhr': 5,
              'asr': 3,
              'maghrib': 2,
              'isha': 1,
              'fastingDays': 7,
            },
            'savedPlaces': [
              {
                'id': 'place_home',
                'name': 'Home',
                'nameArabic': 'المنزل',
                'latitude': 30.0444,
                'longitude': 31.2357,
                'timezoneId': 'Africa/Cairo',
                'isDefault': true,
                'placeType': 'home',
              },
            ],
            'mosqueProfiles': [
              {
                'id': 'mosque_local',
                'name': 'Al-Rahma Mosque',
                'fajrIqama': '05:30',
                'dhuhrIqama': '12:45',
                'reminderMinutes': 20,
              },
            ],
            'homeCardConfigs': [
              {
                'type': 'prayerTimeline',
                'order': 1,
                'isVisible': true,
              },
            ],
            'familyProfiles': [
              {
                'id': 'profile_parent',
                'name': 'Abu Maryam',
              },
            ],
            'activeProfileId': 'profile_parent',
          }),
        );

        // 2. Export
        final exported = await service.exportBackupJson();
        final root = jsonDecode(exported) as Map<String, dynamic>;

        expect(root['format'], equals('noor_backup'));
        expect(root['version'], equals(2));
        expect(root.containsKey('userNotes'), isTrue);
        final userNotesList = (root['userNotes'] as List).cast<Map<String, dynamic>>();
        expect(userNotesList.length, equals(1));
        expect(userNotesList[0]['id'], equals('note_1'));

        expect(root.containsKey('personalHabits'), isTrue);
        final habitsList = (root['personalHabits'] as List).cast<Map<String, dynamic>>();
        expect(habitsList.length, equals(1));
        expect(habitsList[0]['id'], equals('habit_duha'));

        expect(root.containsKey('habitCompletions'), isTrue);
        expect((root['habitCompletions'] as List).length, equals(1));

        expect(root.containsKey('fastingRecords'), isTrue);
        final fastingList = (root['fastingRecords'] as List).cast<Map<String, dynamic>>();
        expect(fastingList.length, equals(1));
        expect(fastingList[0]['type'], equals('voluntaryMonday'));

        expect(root.containsKey('qadaCounters'), isTrue);
        final qadaMap = root['qadaCounters'] as Map<String, dynamic>;
        expect(qadaMap['fajr'], equals(12));
        expect(qadaMap['fastingDays'], equals(7));

        expect(root.containsKey('savedPlaces'), isTrue);
        final placesList = (root['savedPlaces'] as List).cast<Map<String, dynamic>>();
        expect(placesList.length, equals(1));
        expect(placesList[0]['id'], equals('place_home'));

        expect(root.containsKey('mosqueProfiles'), isTrue);
        final mosquesList = (root['mosqueProfiles'] as List).cast<Map<String, dynamic>>();
        expect(mosquesList.length, equals(1));
        expect(mosquesList[0]['name'], equals('Al-Rahma Mosque'));

        expect(root.containsKey('homeCardConfigs'), isTrue);
        expect((root['homeCardConfigs'] as List).length, equals(1));

        expect(root.containsKey('familyProfiles'), isTrue);
        expect((root['familyProfiles'] as List).length, equals(1));
        expect(root['activeProfileId'], equals('profile_parent'));
      });

      test('V2 roundtrip restores all feature stores and updates SharedPreferences mirrors', () async {
        final payload = jsonEncode({
          'format': 'noor_backup',
          'version': 2,
          'userNotes': [
            {
              'id': 'note_roundtrip',
              'title': 'Tafsir Ayah',
              'content': 'Reflections on Surah Al-Baqarah',
              'surahNumber': 2,
              'ayahNumber': 255,
              'tags': ['ayat_al_kursi'],
              'createdAt': '2026-01-01T00:00:00.000Z',
              'updatedAt': '2026-01-01T00:00:00.000Z',
            },
          ],
          'personalHabits': [
            {
              'id': 'habit_quran',
              'title': 'Read Quran',
              'titleArabic': 'تلاوة القرآن',
              'category': 'worship',
              'targetDaysPerWeek': 7,
              'isArchived': false,
              'createdAt': '2026-01-01T00:00:00.000Z',
              'iconName': 'menu_book',
            },
          ],
          'habitCompletions': [
            {
              'id': 'habit_quran_2026-01-01',
              'habitId': 'habit_quran',
              'dateString': '2026-01-01',
              'isCompleted': true,
            },
          ],
          'fastingRecords': [
            {
              'date': '2026-01-15',
              'type': 'whiteDays',
              'isCompleted': true,
              'note': 'Ayyam al-Beed',
            },
          ],
          'qadaCounters': {
            'fajr': 10,
            'dhuhr': 0,
            'asr': 0,
            'maghrib': 0,
            'isha': 0,
            'fastingDays': 3,
          },
          'savedPlaces': [
            {
              'id': 'place_work',
              'name': 'Work',
              'nameArabic': 'العمل',
              'latitude': 30.1,
              'longitude': 31.3,
              'timezoneId': 'Africa/Cairo',
              'isDefault': false,
              'placeType': 'work',
            },
          ],
          'mosqueProfiles': [
            {
              'id': 'mosque_work',
              'name': 'Work Mosque',
              'reminderMinutes': 10,
            },
          ],
          'homeCardConfigs': [
            {
              'type': 'khatmah',
              'order': 2,
              'isVisible': true,
            },
          ],
          'familyProfiles': [
            {
              'id': 'profile_child',
              'name': 'Zaid',
            },
          ],
          'activeProfileId': 'profile_child',
        });

        final result = await service.restoreBackupJson(payload);
        expect(result.success, isTrue);
        expect(result.notesCount, equals(1));
        expect(result.habitsCount, equals(1));
        expect(result.fastingCount, equals(1));
        expect(result.qadaCount, equals(6));
        expect(result.savedPlacesCount, equals(1));
        expect(result.mosqueProfilesCount, equals(1));
        expect(result.homeConfigsCount, equals(1));
        expect(result.familyProfilesCount, equals(1));

        // Verify SQLite tables
        final notes = await db.customSelect('SELECT id, title FROM user_notes').get();
        expect(notes.any((r) => r.data['id'] == 'note_roundtrip'), isTrue);

        final habits = await db.customSelect('SELECT id, title FROM personal_habits').get();
        expect(habits.any((r) => r.data['id'] == 'habit_quran'), isTrue);

        final fasting = await db.customSelect('SELECT date_string, fast_type FROM fasting_records').get();
        expect(fasting.any((r) => r.data['date_string'] == '2026-01-15'), isTrue);

        final qada = await db.customSelect('SELECT counter_key, count FROM qada_counters WHERE counter_key = ?', variables: [const Variable('fajr')]).getSingle();
        expect(qada.data['count'], equals(10));

        final places = await db.customSelect('SELECT id, name FROM saved_places').get();
        expect(places.any((r) => r.data['id'] == 'place_work'), isTrue);

        final mosques = await db.customSelect('SELECT id, name FROM mosque_profiles').get();
        expect(mosques.any((r) => r.data['id'] == 'mosque_work'), isTrue);

        // Verify SharedPreferences mirrors
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString('noor_user_notes_v1'), contains('note_roundtrip'));
        expect(prefs.getString('noor_personal_habits_v1'), contains('habit_quran'));
        expect(prefs.getStringList('noor_habit_completions_v1_2026-01-01'), contains('habit_quran'));
        expect(prefs.getString('noor_fasting_records_v1'), contains('whiteDays'));
        expect(prefs.getString('noor_qada_counters_v1'), contains('"fajr":10'));
        expect(prefs.getString('noor_saved_places_v1'), contains('place_work'));
        expect(prefs.getString('noor_mosque_profiles_v1'), contains('mosque_work'));
        expect(prefs.getString('noor_home_card_configs_v1'), contains('khatmah'));
        expect(prefs.getString('noor_family_profiles_v1'), contains('Zaid'));
        expect(prefs.getString('noor_active_profile_id_v1'), equals('profile_child'));
      });

      test('V1 archive restore does not delete or overwrite pre-existing on-device V2 records', () async {
        // Pre-populate V2 records
        await service.restoreBackupJson(
          jsonEncode({
            'format': 'noor_backup',
            'version': 2,
            'userNotes': [
              {
                'id': 'pre_existing_note',
                'title': 'Original Note',
                'content': 'Must not be deleted',
              },
            ],
            'personalHabits': [
              {
                'id': 'pre_existing_habit',
                'title': 'Original Habit',
                'category': 'worship',
              },
            ],
            'fastingRecords': [
              {
                'date': '2026-02-01',
                'type': 'ramadan',
              },
            ],
          }),
        );

        // Restore a pure V1 archive containing only bookmarks
        final v1Payload = jsonEncode({
          'format': 'noor_backup',
          'version': 1,
          'bookmarks': [
            {'contentId': 'quran:1:1', 'note': 'New Bookmark from V1'},
          ],
        });

        final result = await service.restoreBackupJson(v1Payload);
        expect(result.success, isTrue);

        // Verify pre-existing V2 records remain safe in DB
        final notes = await db.customSelect('SELECT id FROM user_notes WHERE id = ?', variables: [const Variable('pre_existing_note')]).get();
        expect(notes.isNotEmpty, isTrue);

        final habits = await db.customSelect('SELECT id FROM personal_habits WHERE id = ?', variables: [const Variable('pre_existing_habit')]).get();
        expect(habits.isNotEmpty, isTrue);

        final fasting = await db.customSelect('SELECT date_string FROM fasting_records WHERE date_string = ?', variables: [const Variable('2026-02-01')]).get();
        expect(fasting.isNotEmpty, isTrue);
      });

      test('validates malformed V2 archive structures and invalid ranges', () async {
        // 1. Invalid surah in userNotes
        final badNoteResult = await service.restoreBackupJson(
          jsonEncode({
            'format': 'noor_backup',
            'version': 2,
            'userNotes': [
              {'id': 'n1', 'surahNumber': 200},
            ],
          }),
        );
        expect(badNoteResult.success, isFalse);
        expect(badNoteResult.errorMessage, contains('surahNumber must be an integer between 1 and 114'));

        // 2. Invalid target days in personalHabits
        final badHabitResult = await service.restoreBackupJson(
          jsonEncode({
            'format': 'noor_backup',
            'version': 2,
            'personalHabits': [
              {'id': 'h1', 'title': 'H', 'targetDaysPerWeek': 10},
            ],
          }),
        );
        expect(badHabitResult.success, isFalse);
        expect(badHabitResult.errorMessage, contains('targetDaysPerWeek must be an integer between 1 and 7'));

        // 3. Invalid date in habitCompletions
        final badCompletionResult = await service.restoreBackupJson(
          jsonEncode({
            'format': 'noor_backup',
            'version': 2,
            'habitCompletions': [
              {'habitId': 'h1', 'dateString': 'invalid-date'},
            ],
          }),
        );
        expect(badCompletionResult.success, isFalse);
        expect(badCompletionResult.errorMessage, contains('dateString must be a valid'));

        // 4. Invalid latitude in savedPlaces
        final badPlaceResult = await service.restoreBackupJson(
          jsonEncode({
            'format': 'noor_backup',
            'version': 2,
            'savedPlaces': [
              {'id': 'p1', 'name': 'Place', 'latitude': 120.0, 'longitude': 40.0},
            ],
          }),
        );
        expect(badPlaceResult.success, isFalse);
        expect(badPlaceResult.errorMessage, contains('latitude must be a number between -90 and 90'));

        // 5. Invalid reminderMinutes in mosqueProfiles
        final badMosqueResult = await service.restoreBackupJson(
          jsonEncode({
            'format': 'noor_backup',
            'version': 2,
            'mosqueProfiles': [
              {'id': 'm1', 'name': 'M', 'reminderMinutes': 300},
            ],
          }),
        );
        expect(badMosqueResult.success, isFalse);
        expect(badMosqueResult.errorMessage, contains('reminderMinutes must be an integer between 0 and 120'));

        // 6. Negative qada counter
        final badQadaResult = await service.restoreBackupJson(
          jsonEncode({
            'format': 'noor_backup',
            'version': 2,
            'qadaCounters': {'fajr': -1},
          }),
        );
        expect(badQadaResult.success, isFalse);
        expect(badQadaResult.errorMessage, contains('qadaCounters.fajr must be an integer between 0 and 1,000,000'));
      });

      test('failed Stage B restore rolls back both SQLite custom tables and SharedPreferences', () async {
        // Pre-populate original state
        await service.restoreBackupJson(
          jsonEncode({
            'format': 'noor_backup',
            'version': 2,
            'userNotes': [
              {'id': 'original_note', 'title': 'Original Note'},
            ],
            'personalHabits': [
              {'id': 'original_habit', 'title': 'Original Habit'},
            ],
          }),
        );

        // Attempt restore with Stage B failure injection
        try {
          await service.restoreBackupJson(
            jsonEncode({
              'format': 'noor_backup',
              'version': 2,
              'userNotes': [
                {'id': 'incoming_note', 'title': 'Incoming Note'},
              ],
              'personalHabits': [
                {'id': 'incoming_habit', 'title': 'Incoming Habit'},
              ],
            }),
            onPrefWrite: (key, value) async {
              if (key == 'noor_personal_habits_v1') {
                throw Exception('Disk failure in Stage B');
              }
            },
          );
        } catch (_) {}

        // Verify automatic rollback was triggered and restored initial state
        final notes = await db.customSelect('SELECT id FROM user_notes').get();
        expect(notes.any((r) => r.data['id'] == 'original_note'), isTrue);
        expect(notes.any((r) => r.data['id'] == 'incoming_note'), isFalse);

        final habits = await db.customSelect('SELECT id FROM personal_habits').get();
        expect(habits.any((r) => r.data['id'] == 'original_habit'), isTrue);
        expect(habits.any((r) => r.data['id'] == 'incoming_habit'), isFalse);
      });

      test('family profile identities merge without claiming per-profile data separation', () async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(
          'noor_family_profiles_v1',
          jsonEncode([
            {'id': 'profile_1', 'name': 'Father'},
          ]),
        );

        final payload = jsonEncode({
          'format': 'noor_backup',
          'version': 2,
          'familyProfiles': [
            {'id': 'profile_2', 'name': 'Mother'},
          ],
          'activeProfileId': 'profile_2',
        });

        final result = await service.restoreBackupJson(payload);
        expect(result.success, isTrue);

        final profilesJson = prefs.getString('noor_family_profiles_v1');
        expect(profilesJson, contains('profile_1'));
        expect(profilesJson, contains('profile_2'));
        expect(prefs.getString('noor_active_profile_id_v1'), equals('profile_2'));
      });

      test('backup privacy: exported JSON contains no identifiers, tokens, phone numbers, or telemetry', () async {
        final exported = await service.exportBackupJson();

        // Privacy assertions
        final prohibitedKeys = [
          'deviceId',
          'device_id',
          'imei',
          'android_id',
          'mac_address',
          'phoneNumber',
          'phone',
          'ipAddress',
          'ipv4',
          'bearer',
          'token',
          'authToken',
          'password',
          'gps_stream',
          'realtime_location',
        ];

        for (final prohibited in prohibitedKeys) {
          expect(
            exported.contains('"$prohibited"'),
            isFalse,
            reason: 'Backup must never export sensitive telemetry or credential key: $prohibited',
          );
        }
      });
    });
  });
}
