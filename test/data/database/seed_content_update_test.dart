import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/data/database/drift/noor_database.dart';
import 'package:noor/data/database/drift/tables/content_provenance_tables.dart';
import 'package:noor/data/database/seed_content_updater.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late NoorDatabase mainDb;
  late NoorDatabase seedDb;
  late SeedContentUpdater updater;

  setUp(() async {
    mainDb = NoorDatabase.forTesting(NativeDatabase.memory());
    seedDb = NoorDatabase.forTesting(NativeDatabase.memory());
    updater = const SeedContentUpdater();

    // 1. Initial content sources in mainDb
    await mainDb.into(mainDb.contentSources).insert(
          ContentSourcesCompanion.insert(
            id: const Value(1),
            name: 'Tanzil Project',
            sourceUrl: 'https://tanzil.net',
            license: 'CC BY 3.0',
            attributionText: 'Copyright Tanzil Project',
            licenseDocUrl: 'https://tanzil.net/docs/license',
          ),
        );

    // Initial Surah 1 & 2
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

    // Initial content item in mainDb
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

    // 2. Pre-existing user data in mainDb
    // Bookmark referencing quran:1:1
    await mainDb.into(mainDb.bookmarks).insert(
          BookmarksCompanion.insert(
            contentId: 'quran:1:1',
            note: const Value('My favorite ayah'),
          ),
        );

    // User Daily Worship Record
    await mainDb.into(mainDb.dailyWorshipRecords).insert(
          DailyWorshipRecordsCompanion.insert(
            dateString: '2026-10-15',
            fajr: const Value(true),
            dhuhr: const Value(true),
            asr: const Value(true),
            maghrib: const Value(true),
            isha: const Value(true),
            quranPagesRead: const Value(10),
            morningAdhkar: const Value(true),
          ),
        );

    // User Tasbeeh Counter
    await mainDb.into(mainDb.tasbeehCounters).insert(
          TasbeehCountersCompanion.insert(
            label: 'SubhanAllah wa Bihamdihi',
            count: const Value(100),
            targetCount: const Value(100),
          ),
        );

    // User App Settings
    await mainDb.into(mainDb.appSettings).insert(
          AppSettingsCompanion.insert(
            id: const Value(1),
            languageCode: const Value('ar'),
            themeMode: const Value('dark'),
            calculationMethod: const Value('egyptian'),
            madhhab: const Value('hanafi'),
          ),
        );
  });

  tearDown(() async {
    await mainDb.close();
    await seedDb.close();
  });

  group('SeedContentUpdater (WP-1.2)', () {
    test('updates seed content while strictly preserving all user data and foreign keys', () async {
      // Prepare updated seed content in seedDb
      // 1. Updated source
      await seedDb.into(seedDb.contentSources).insert(
            ContentSourcesCompanion.insert(
              id: const Value(1),
              name: 'Tanzil Project V2',
              sourceUrl: 'https://tanzil.net',
              license: 'CC BY 3.0',
              attributionText: 'Copyright Tanzil Project (Updated)',
              licenseDocUrl: 'https://tanzil.net/docs/license',
            ),
          );

      // 2. Add Surah 2
      await seedDb.into(seedDb.surahs).insert(
            SurahsCompanion.insert(
              number: const Value(1),
              nameArabic: 'الفاتحة',
              nameTransliteration: 'Al-Fatihah',
              nameEnglish: 'The Opening',
              ayahCount: 7,
              revelationPlace: 'meccan',
            ),
          );
      await seedDb.into(seedDb.surahs).insert(
            SurahsCompanion.insert(
              number: const Value(2),
              nameArabic: 'البقرة',
              nameTransliteration: 'Al-Baqarah',
              nameEnglish: 'The Cow',
              ayahCount: 286,
              revelationPlace: 'medinan',
            ),
          );

      // 3. Updated content item for Q1:1 with updated contentVersion
      await seedDb.into(seedDb.religiousContentItems).insert(
            ReligiousContentItemsCompanion.insert(
              contentId: 'quran:1:1',
              type: ReligiousContentType.quranAyah,
              reference: 'Q1:1',
              sourceId: 1,
              contentVersion: '2.0',
              importedAt: DateTime.now(),
              arabicText: const Value('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ'),
            ),
          );

      // 4. New content item for Q2:255 (Ayat al-Kursi)
      await seedDb.into(seedDb.religiousContentItems).insert(
            ReligiousContentItemsCompanion.insert(
              contentId: 'quran:2:255',
              type: ReligiousContentType.quranAyah,
              reference: 'Q2:255',
              sourceId: 1,
              contentVersion: '2.0',
              importedAt: DateTime.now(),
              arabicText: const Value('اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ'),
            ),
          );

      // Perform non-destructive seed update
      await updater.updateFromDatabase(
        destinationDb: mainDb,
        seedDb: seedDb,
      );

      // 1. Verify seed tables are updated
      final updatedItem1 = await (mainDb.select(mainDb.religiousContentItems)
            ..where((t) => t.contentId.equals('quran:1:1')))
          .getSingle();
      expect(updatedItem1.contentVersion, '2.0');

      final newItem2 = await (mainDb.select(mainDb.religiousContentItems)
            ..where((t) => t.contentId.equals('quran:2:255')))
          .getSingle();
      expect(newItem2.arabicText, contains('الْحَيُّ الْقَيُّومُ'));

      final surahs = await mainDb.select(mainDb.surahs).get();
      expect(surahs.length, 2);

      // 2. Verify all user data survived 100% intact
      // Bookmark survived and still points to quran:1:1
      final bookmarks = await mainDb.select(mainDb.bookmarks).get();
      expect(bookmarks.length, 1);
      expect(bookmarks.first.contentId, 'quran:1:1');
      expect(bookmarks.first.note, 'My favorite ayah');

      // Daily worship records survived
      final worshipRecords = await mainDb.select(mainDb.dailyWorshipRecords).get();
      expect(worshipRecords.length, 1);
      expect(worshipRecords.first.dateString, '2026-10-15');
      expect(worshipRecords.first.fajr, isTrue);
      expect(worshipRecords.first.quranPagesRead, 10);

      // Tasbeeh counters survived
      final tasbeeh = await mainDb.select(mainDb.tasbeehCounters).get();
      expect(tasbeeh.length, 1);
      expect(tasbeeh.first.label, 'SubhanAllah wa Bihamdihi');
      expect(tasbeeh.first.count, 100);

      // App settings survived
      final settings = await mainDb.select(mainDb.appSettings).getSingle();
      expect(settings.languageCode, 'ar');
      expect(settings.themeMode, 'dark');
      expect(settings.madhhab, 'hanafi');
    });
  });
}
