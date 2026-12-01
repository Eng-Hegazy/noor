import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/initialization/app_initializer.dart';
import 'package:noor/data/database/drift/noor_database.dart';
import 'package:noor/data/database/drift/tables/content_provenance_tables.dart';
import 'package:noor/data/database/seed_content_updater.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Test AssetBundle that serves a mock SQLite file for seed update testing.
class MemoryAssetBundle extends CachingAssetBundle {
  MemoryAssetBundle(this._assetBytes);

  final Uint8List _assetBytes;

  @override
  Future<ByteData> load(String key) async {
    return ByteData.view(_assetBytes.buffer);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late NoorDatabase mainDb;
  late File tempSeedFile;
  late NoorDatabase tempSeedDb;
  late Directory tempDir;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      SeedContentUpdater.defaultInstalledSeedHashKey: 'initial_hash_v1',
    });

    tempDir = await Directory.systemTemp.createTemp('noor_seed_flow_test_');
    tempSeedFile = File('${tempDir.path}/new_seed.sqlite');

    // Create the updated seed database on disk
    tempSeedDb = NoorDatabase.forTesting(NativeDatabase(tempSeedFile));
    await tempSeedDb.into(tempSeedDb.contentSources).insert(
          ContentSourcesCompanion.insert(
            id: const Value(1),
            name: 'Tanzil Project Updated Edition',
            sourceUrl: 'https://tanzil.net',
            license: 'CC BY 3.0',
            attributionText: 'Copyright Tanzil Project 2026',
            licenseDocUrl: 'https://tanzil.net/docs/license',
          ),
        );
    await tempSeedDb.into(tempSeedDb.surahs).insert(
          SurahsCompanion.insert(
            number: const Value(1),
            nameArabic: 'سورة الفاتحة',
            nameTransliteration: 'Al-Faatihah',
            nameEnglish: 'The Opening',
            ayahCount: 7,
            revelationPlace: 'meccan',
          ),
        );
    await tempSeedDb.into(tempSeedDb.religiousContentItems).insert(
          ReligiousContentItemsCompanion.insert(
            contentId: 'quran:1:1',
            type: ReligiousContentType.quranAyah,
            reference: 'Q1:1',
            sourceId: 1,
            contentVersion: '2.0-revised',
            importedAt: DateTime.now(),
            arabicText: const Value('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ'),
          ),
        );
    await tempSeedDb.into(tempSeedDb.religiousContentItems).insert(
          ReligiousContentItemsCompanion.insert(
            contentId: 'quran:1:2',
            type: ReligiousContentType.quranAyah,
            reference: 'Q1:2',
            sourceId: 1,
            contentVersion: '2.0-revised',
            importedAt: DateTime.now(),
            arabicText: const Value('الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ'),
          ),
        );
    await tempSeedDb.into(tempSeedDb.quranAyahs).insert(
          QuranAyahsCompanion.insert(
            contentId: 'quran:1:1',
            surahNumber: 1,
            ayahNumberInSurah: 1,
            juz: 1,
            page: 1,
          ),
        );
    await tempSeedDb.into(tempSeedDb.quranAyahs).insert(
          QuranAyahsCompanion.insert(
            contentId: 'quran:1:2',
            surahNumber: 1,
            ayahNumberInSurah: 2,
            juz: 1,
            page: 1,
          ),
        );
    await tempSeedDb.close();

    // Create the main user database
    mainDb = NoorDatabase.forTesting(NativeDatabase.memory());

    // Populate initial content in mainDb (v1)
    await mainDb.into(mainDb.contentSources).insert(
          ContentSourcesCompanion.insert(
            id: const Value(1),
            name: 'Tanzil Project V1',
            sourceUrl: 'https://tanzil.net',
            license: 'CC BY 3.0',
            attributionText: 'Copyright Tanzil Project',
            licenseDocUrl: 'https://tanzil.net/docs/license',
          ),
        );
    await mainDb.into(mainDb.surahs).insert(
          SurahsCompanion.insert(
            number: const Value(1),
            nameArabic: 'الفاتحة',
            nameTransliteration: 'Al-Fatihah',
            nameEnglish: 'The Opening',
            ayahCount: 7,
            revelationPlace: 'meccan',
          ),
        );
    await mainDb.into(mainDb.religiousContentItems).insert(
          ReligiousContentItemsCompanion.insert(
            contentId: 'quran:1:1',
            type: ReligiousContentType.quranAyah,
            reference: 'Q1:1',
            sourceId: 1,
            contentVersion: '1.0',
            importedAt: DateTime.now(),
            arabicText: const Value('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ'),
          ),
        );
    await mainDb.into(mainDb.quranAyahs).insert(
          QuranAyahsCompanion.insert(
            contentId: 'quran:1:1',
            surahNumber: 1,
            ayahNumberInSurah: 1,
            juz: 1,
            page: 1,
          ),
        );

    // Populate Pre-existing User Data in mainDb
    // 1. User Bookmark referencing quran:1:1
    await mainDb.into(mainDb.bookmarks).insert(
          BookmarksCompanion.insert(
            contentId: 'quran:1:1',
            note: const Value('Personal reflection note on Bismillah'),
          ),
        );

    // 2. User Reading / Khatmah Progress
    await mainDb.into(mainDb.khatmahProgress).insert(
          KhatmahProgressCompanion.insert(
            startedAt: DateTime(2026, 10, 14, 20, 0),
            lastReadSurah: const Value(1),
            lastReadAyah: const Value(1),
          ),
        );

    // 3. User Daily Worship Records
    await mainDb.into(mainDb.dailyWorshipRecords).insert(
          DailyWorshipRecordsCompanion.insert(
            dateString: '2026-10-15',
            fajr: const Value(true),
            dhuhr: const Value(true),
            asr: const Value(true),
            maghrib: const Value(true),
            isha: const Value(true),
            quranPagesRead: const Value(15),
            morningAdhkar: const Value(true),
            eveningAdhkar: const Value(true),
          ),
        );

    // 4. User Custom Tasbeeh Counter
    await mainDb.into(mainDb.tasbeehCounters).insert(
          TasbeehCountersCompanion.insert(
            label: 'Custom Istighfar',
            count: const Value(150),
            targetCount: const Value(100),
          ),
        );

    // 5. User App Settings
    await mainDb.into(mainDb.appSettings).insert(
          AppSettingsCompanion.insert(
            calculationMethod: const Value('egyptian'),
            languageCode: const Value('ar'),
          ),
        );

    // 6. User Khatmah Plan
    await mainDb.into(mainDb.khatmahPlans).insert(
          KhatmahPlansCompanion.insert(
            targetDays: const Value(30),
            startPage: const Value(1),
            currentPage: const Value(15),
            startDate: DateTime(2026, 3, 1),
            lastReadDate: DateTime(2026, 3, 2),
            isActive: const Value(true),
          ),
        );
  });

  tearDown(() async {
    await mainDb.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('Seed Content Update Flow Integration (WP-1.2 & AppInitializer)', () {
    test('real initialization entry point synchronizes seed content and preserves all user data', () async {
      final prefs = await SharedPreferences.getInstance();
      final seedBytes = await tempSeedFile.readAsBytes();
      final testBundle = MemoryAssetBundle(seedBytes);

      // Invoke the real application startup entry point
      const initializer = AppInitializer();
      final result = await initializer.initialize(
        database: mainDb,
        assetBundle: testBundle,
        preferences: prefs,
        assetPath: 'test_seed.sqlite',
      );

      // 1. Verify initialization succeeded and seed update status
      expect(result.isSuccess, isTrue);
      expect(result.seedUpdateStatus, SeedContentUpdateStatus.updated);

      // 2. Verify read-only seed content was updated
      final sources = await mainDb.select(mainDb.contentSources).get();
      expect(sources.first.name, 'Tanzil Project Updated Edition');
      expect(sources.first.attributionText, 'Copyright Tanzil Project 2026');

      final surahs = await mainDb.select(mainDb.surahs).get();
      expect(surahs.first.nameArabic, 'سورة الفاتحة');
      expect(surahs.first.nameTransliteration, 'Al-Faatihah');

      final items = await mainDb.select(mainDb.religiousContentItems).get();
      expect(items.length, 2);
      expect(items.first.contentVersion, '2.0-revised');
      expect(items.any((i) => i.contentId == 'quran:1:2'), isTrue);

      // 3. Verify ALL User-owned data survived completely untouched!
      // User Bookmark
      final bookmarks = await mainDb.select(mainDb.bookmarks).get();
      expect(bookmarks.length, 1);
      expect(bookmarks.first.contentId, 'quran:1:1');
      expect(bookmarks.first.note, 'Personal reflection note on Bismillah');

      // User Reading / Khatmah Progress
      final progress = await mainDb.select(mainDb.khatmahProgress).get();
      expect(progress.length, 1);
      expect(progress.first.lastReadSurah, 1);
      expect(progress.first.lastReadAyah, 1);

      // User Daily Worship Record
      final worship = await mainDb.select(mainDb.dailyWorshipRecords).get();
      expect(worship.length, 1);
      expect(worship.first.dateString, '2026-10-15');
      expect(worship.first.fajr, isTrue);
      expect(worship.first.quranPagesRead, 15);
      expect(worship.first.eveningAdhkar, isTrue);

      // User Custom Tasbeeh Counter
      final counters = await mainDb.select(mainDb.tasbeehCounters).get();
      expect(counters.length, 1);
      expect(counters.first.label, 'Custom Istighfar');
      expect(counters.first.count, 150);

      // User App Settings
      final settings = await mainDb.select(mainDb.appSettings).get();
      expect(settings.length, 1);
      expect(settings.first.calculationMethod, 'egyptian');
      expect(settings.first.languageCode, 'ar');

      // User Khatmah Plan
      final plans = await mainDb.select(mainDb.khatmahPlans).get();
      expect(plans.length, 1);
      expect(plans.first.targetDays, 30);
      expect(plans.first.currentPage, 15);
      expect(plans.first.isActive, isTrue);

      // 4. Verify subsequent launch with same seed is recognized as alreadyUpToDate
      final secondRun = await initializer.initialize(
        database: mainDb,
        assetBundle: testBundle,
        preferences: prefs,
        assetPath: 'test_seed.sqlite',
      );
      expect(secondRun.seedUpdateStatus, SeedContentUpdateStatus.alreadyUpToDate);
    });
  });
}
