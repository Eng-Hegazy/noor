import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/data/database/drift/noor_database.dart';
import 'package:noor/data/database/drift/tables/content_provenance_tables.dart';
import 'package:noor/data/repositories/quran_repository.dart';
import 'package:noor/domain/entities/translation.dart';
import 'package:noor/services/quran/quran_search_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late NoorDatabase db;
  late DatabaseQuranRepository repository;
  late QuranSearchService searchService;

  setUp(() async {
    db = NoorDatabase.forTesting(NativeDatabase.memory());

    // Seed content source
    final sourceId = await db.into(db.contentSources).insert(
          ContentSourcesCompanion.insert(
            name: 'Tanzil Project',
            sourceUrl: 'https://tanzil.net',
            license: 'CC BY 3.0',
            attributionText: 'Tanzil',
            licenseDocUrl: 'https://tanzil.net/docs/text_license',
          ),
        );

    // Seed Al-Fatihah metadata
    await db.into(db.surahs).insert(
          const SurahsCompanion(
            number: Value(1),
            nameArabic: Value('الفاتحة'),
            nameTransliteration: Value('Al-Fatihah'),
            nameEnglish: Value('The Opening'),
            ayahCount: Value(7),
            revelationPlace: Value('meccan'),
          ),
        );

    // Seed Al-Baqarah metadata
    await db.into(db.surahs).insert(
          const SurahsCompanion(
            number: Value(2),
            nameArabic: Value('البقرة'),
            nameTransliteration: Value('Al-Baqarah'),
            nameEnglish: Value('The Cow'),
            ayahCount: Value(286),
            revelationPlace: Value('medinan'),
          ),
        );

    // Seed ayahs for Al-Fatihah
    final ayahsData = [
      (1, 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ', 'In the name of Allah, the Beneficent, the Merciful.'),
      (2, 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ', 'Praise be to Allah, Lord of the Worlds,'),
      (3, 'الرَّحْمَٰنِ الرَّحِيمِ', 'The Beneficent, the Merciful.'),
      (4, 'مَالِكِ يَوْمِ الدِّينِ', 'Master of the Day of Judgment,'),
      (5, 'إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ', 'Thee (alone) we worship; Thee (alone) we ask for help.'),
      (6, 'اهْدِنَا الصِّرَاطَ الْمُسْتَقِيمَ', 'Show us the straight path,'),
      (7, 'صِرَاطَ الَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ الْمَغْضُوبِ عَلَيْهِمْ وَلَا الضَّالِّينَ', 'The path of those whom Thou hast favoured; Not the (path) of those who earn Thine anger nor of those who go astray.'),
    ];

    final translationsMap = <int, List<TranslationText>>{};

    for (final (ayahNum, arText, enText) in ayahsData) {
      final contentId = 'quran:1:$ayahNum';
      await db.into(db.religiousContentItems).insert(
            ReligiousContentItemsCompanion.insert(
              contentId: contentId,
              type: ReligiousContentType.quranAyah,
              reference: 'Q1:$ayahNum',
              arabicText: Value(arText),
              sourceId: sourceId,
              contentVersion: '1.0',
              importedAt: DateTime.utc(2026, 1, 1),
            ),
          );

      await db.into(db.quranAyahs).insert(
            QuranAyahsCompanion.insert(
              contentId: contentId,
              surahNumber: 1,
              ayahNumberInSurah: ayahNum,
              page: 1,
              juz: 1,
            ),
          );

      translationsMap.putIfAbsent(1, () => []).add(
            TranslationText(
              contentId: contentId,
              languageCode: 'en',
              translator: 'Talal Itani',
              text: enText,
              sourceName: 'ClearQuran',
              translationVersion: '1.0',
            ),
          );
    }

    repository = DatabaseQuranRepository(
      db,
      initialTranslations: translationsMap,
    );
    searchService = QuranSearchService(repository);
  });

  tearDown(() async {
    await db.close();
  });

  group('QuranArabicNormalizer', () {
    test('strips Tashkeel, Shaddah, and superscript Alif correctly', () {
      expect(QuranArabicNormalizer.normalize('الرَّحْمَٰنِ'), equals('الرحمن'));
      expect(QuranArabicNormalizer.normalize('اللَّهِ'), equals('الله'));
      expect(QuranArabicNormalizer.normalize('اهْدِنَا'), equals('اهدنا'));
      expect(QuranArabicNormalizer.normalize('الْمُسْتَقِيمَ'), equals('المستقيم'));
    });

    test('normalizes Alef variants to bare Alef', () {
      expect(QuranArabicNormalizer.normalize('إِيَّاكَ'), equals('اياك'));
      expect(QuranArabicNormalizer.normalize('أَنْعَمْتَ'), equals('انعمت'));
    });
  });

  group('QuranSearchService (WP-3.1)', () {
    test('matches Arabic search queries regardless of diacritics', () async {
      // Searching "الرحمن" without any harakat
      final results1 = await searchService.search('الرحمن');
      expect(results1.isNotEmpty, isTrue);
      expect(results1.any((r) => r.ayahNumber == 1), isTrue);
      expect(results1.any((r) => r.ayahNumber == 3), isTrue);
      expect(results1.first.matchedInArabic, isTrue);

      // Searching "اهدنا"
      final results2 = await searchService.search('اهدنا');
      expect(results2.length, equals(1));
      expect(results2.first.ayahNumber, equals(6));
      expect(results2.first.reference, equals('1:6'));
    });

    test('matches English ClearQuran translation queries accurately', () async {
      final results = await searchService.search('straight path');
      expect(results.length, equals(1));
      expect(results.first.ayahNumber, equals(6));
      expect(results.first.matchedInTranslation, isTrue);
      expect(results.first.translationText, contains('straight path'));
    });

    test('returns empty results on empty query', () async {
      final results = await searchService.search('   ');
      expect(results, isEmpty);
    });
  });
}
