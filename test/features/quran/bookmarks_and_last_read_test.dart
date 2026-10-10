import 'dart:io';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/providers/database_providers.dart';
import 'package:noor/data/database/drift/noor_database.dart';
import 'package:noor/data/database/drift/tables/content_provenance_tables.dart';
import 'package:noor/data/repositories/quran_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory tempDir;
  late File dbFile;
  NoorDatabase? currentDb;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('noor_test_db_');
    dbFile = File('${tempDir.path}/test_noor.sqlite');
  });

  tearDown(() async {
    if (currentDb != null) {
      await currentDb!.close();
      currentDb = null;
    }
    // Small pause to allow background isolate to release SQLite file lock on Windows
    await Future<void>.delayed(const Duration(milliseconds: 100));
    if (await tempDir.exists()) {
      try {
        await tempDir.delete(recursive: true);
      } catch (_) {}
    }
  });

  Future<void> seedReligiousContent(NoorDatabase db, List<String> contentIds) async {
    final sourceId = await db.into(db.contentSources).insert(
          ContentSourcesCompanion.insert(
            name: 'Tanzil Project',
            sourceUrl: 'https://tanzil.net',
            license: 'CC BY 3.0',
            attributionText: 'Arabic text: Tanzil Project (tanzil.net)',
            licenseDocUrl: 'https://tanzil.net/docs/text_license',
          ),
          mode: InsertMode.insertOrIgnore,
        );

    for (final cid in contentIds) {
      await db.into(db.religiousContentItems).insert(
            ReligiousContentItemsCompanion.insert(
              contentId: cid,
              type: ReligiousContentType.quranAyah,
              reference: cid,
              arabicText: const Value('آية قرآنية كريمة'),
              sourceId: sourceId,
              contentVersion: 'v1.0',
              importedAt: DateTime.utc(2026, 1, 1),
              verificationStatus: const Value(VerificationStatus.verified),
            ),
            mode: InsertMode.insertOrIgnore,
          );
    }
  }

  NoorDatabase openTestDb() {
    final db = NoorDatabase.forTesting(
      NativeDatabase.createInBackground(dbFile),
    );
    currentDb = db;
    return db;
  }

  group('Bookmarks Persistence & Uniqueness', () {
    test('Bookmark add, read back, and survive SQLite reopening', () async {
      // 1. Open database and save bookmarks
      var db = openTestDb();
      await seedReligiousContent(db, ['quran:1:1', 'quran:2:255', 'quran:1:2']);
      var repo = DatabaseQuranRepository(db);

      expect(await repo.getBookmarks(), isEmpty);
      expect(await repo.isBookmarked('quran:1:1'), isFalse);

      await repo.addBookmark(contentId: 'quran:1:1', note: 'First verse');
      await repo.addBookmark(contentId: 'quran:2:255', note: 'Ayat al-Kursi');

      final bookmarks = await repo.getBookmarks();
      expect(bookmarks.length, 2);
      expect(await repo.isBookmarked('quran:1:1'), isTrue);
      expect(await repo.isBookmarked('quran:2:255'), isTrue);
      expect(await repo.isBookmarked('quran:1:2'), isFalse);

      // 2. Close database completely to simulate app process termination
      await db.close();
      currentDb = null;

      // 3. Reopen database from disk and verify persistence
      db = openTestDb();
      repo = DatabaseQuranRepository(db);

      final reloadedBookmarks = await repo.getBookmarks();
      expect(reloadedBookmarks.length, 2);
      expect(reloadedBookmarks.any((b) => b.contentId == 'quran:1:1'), isTrue);
      expect(reloadedBookmarks.any((b) => b.contentId == 'quran:2:255'), isTrue);
      expect(await repo.isBookmarked('quran:1:1'), isTrue);

      // 4. Remove a bookmark and verify removal persists
      await repo.removeBookmark('quran:1:1');
      expect(await repo.isBookmarked('quran:1:1'), isFalse);
      expect(await repo.isBookmarked('quran:2:255'), isTrue);

      // 5. Close and reopen again to verify removal survived restart
      await db.close();
      currentDb = null;

      db = openTestDb();
      repo = DatabaseQuranRepository(db);

      final finalBookmarks = await repo.getBookmarks();
      expect(finalBookmarks.length, 1);
      expect(finalBookmarks.first.contentId, 'quran:2:255');
      expect(await repo.isBookmarked('quran:1:1'), isFalse);
      expect(await repo.isBookmarked('quran:2:255'), isTrue);
    });

    test('Uniqueness check prevents duplicate bookmark rows and StateError', () async {
      final db = openTestDb();
      await seedReligiousContent(db, ['quran:112:1']);
      final repo = DatabaseQuranRepository(db);

      // Add same bookmark multiple times
      await repo.addBookmark(contentId: 'quran:112:1', note: 'First addition');
      await repo.addBookmark(contentId: 'quran:112:1', note: 'Updated note');
      await repo.addBookmark(contentId: 'quran:112:1');

      final list = await repo.getBookmarks();
      expect(list.length, 1);
      expect(list.first.contentId, 'quran:112:1');

      // isBookmarked must return true without throwing 'Too many elements' StateError
      final isBookmarked = await repo.isBookmarked('quran:112:1');
      expect(isBookmarked, isTrue);
    });

    test('Bookmarks in different surahs with identical verse numbers are distinct', () async {
      final db = openTestDb();
      await seedReligiousContent(db, ['quran:1:1', 'quran:2:1', 'quran:114:1', 'quran:3:1']);
      final repo = DatabaseQuranRepository(db);

      // Ayah 1 in Surah 1 vs Ayah 1 in Surah 2 vs Ayah 1 in Surah 114
      await repo.addBookmark(contentId: 'quran:1:1');
      await repo.addBookmark(contentId: 'quran:2:1');
      await repo.addBookmark(contentId: 'quran:114:1');

      final list = await repo.getBookmarks();
      expect(list.length, 3);

      expect(await repo.isBookmarked('quran:1:1'), isTrue);
      expect(await repo.isBookmarked('quran:2:1'), isTrue);
      expect(await repo.isBookmarked('quran:114:1'), isTrue);
      expect(await repo.isBookmarked('quran:3:1'), isFalse);

      // Remove only quran:2:1
      await repo.removeBookmark('quran:2:1');
      expect(await repo.isBookmarked('quran:1:1'), isTrue);
      expect(await repo.isBookmarked('quran:2:1'), isFalse);
      expect(await repo.isBookmarked('quran:114:1'), isTrue);
    });
  });

  group('Last-Read Position Persistence & State', () {
    test('Save last-read, survive SQLite restart, and update without duplicate rows', () async {
      // 1. Initial save
      var db = openTestDb();
      var repo = DatabaseQuranRepository(db);

      expect(await repo.getLastRead(), isNull);

      await repo.saveLastRead(surahNumber: 18, ayahNumber: 10);
      var lastRead = await repo.getLastRead();
      expect(lastRead, isNotNull);
      expect(lastRead!.lastReadSurah, 18);
      expect(lastRead.lastReadAyah, 10);

      // 2. Restart SQLite
      await db.close();
      currentDb = null;

      db = openTestDb();
      repo = DatabaseQuranRepository(db);

      lastRead = await repo.getLastRead();
      expect(lastRead, isNotNull);
      expect(lastRead!.lastReadSurah, 18);
      expect(lastRead.lastReadAyah, 10);

      // 3. Update to a new position
      await repo.saveLastRead(surahNumber: 36, ayahNumber: 58);
      lastRead = await repo.getLastRead();
      expect(lastRead!.lastReadSurah, 36);
      expect(lastRead.lastReadAyah, 58);

      // Verify no duplicate rows were created in khatmah_progress table
      final allRows = await db.select(db.khatmahProgress).get();
      expect(allRows.length, 1);
    });
  });

  group('BookmarksNotifier & LastReadNotifier State Flow', () {
    test('BookmarksNotifier immediately notifies listeners on add and remove', () async {
      final db = openTestDb();
      await seedReligiousContent(db, ['quran:1:7']);
      final repo = DatabaseQuranRepository(db);
      final notifier = BookmarksNotifier(repo);

      // Wait for initial load
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(notifier.state, isEmpty);

      // Add bookmark through notifier
      await notifier.addBookmark(contentId: 'quran:1:7');
      expect(notifier.state.length, 1);
      expect(notifier.state.first.contentId, 'quran:1:7');

      // Remove bookmark through notifier
      await notifier.removeBookmark('quran:1:7');
      expect(notifier.state, isEmpty);

      notifier.dispose();
    });

    test('LastReadNotifier immediately loads and notifies listeners on position changes', () async {
      final db = openTestDb();
      final repo = DatabaseQuranRepository(db);

      // Seed surah and ayah metadata for proper LastReadInfo population
      await db.into(db.surahs).insert(
            SurahsCompanion.insert(
              number: const Value(2),
              nameArabic: 'البقرة',
              nameTransliteration: 'Al-Baqarah',
              nameEnglish: 'The Cow',
              ayahCount: 286,
              revelationPlace: 'medinan',
            ),
          );

      final notifier = LastReadNotifier(repo);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      await notifier.saveLastRead(surahNumber: 2, ayahNumber: 255);
      final info = notifier.state.value;
      expect(info, isNotNull);
      expect(info!.surahNumber, 2);
      expect(info.ayahNumber, 255);
      expect(info.surahNameArabic, 'البقرة');
      expect(info.surahNameEnglish, 'Al-Baqarah');

      notifier.dispose();
    });
  });
}
