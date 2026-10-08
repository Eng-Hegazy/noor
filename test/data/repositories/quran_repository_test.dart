import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/data/database/drift/noor_database.dart';
import 'package:noor/data/database/drift/tables/content_provenance_tables.dart';
import 'package:noor/data/repositories/quran_repository.dart';
import 'package:noor/domain/entities/translation.dart';

void main() {
  late NoorDatabase db;
  late DatabaseQuranRepository repository;

  setUp(() {
    db = NoorDatabase.forTesting(NativeDatabase.memory());
    repository = DatabaseQuranRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('getSurah returns ordered ayat with provenance populated dynamically from database',
      () async {
    // 1. Seed content source
    final sourceId = await db.into(db.contentSources).insert(
          ContentSourcesCompanion.insert(
            name: 'Tanzil Project',
            sourceUrl: 'https://tanzil.net',
            license: 'CC BY 3.0',
            attributionText: 'Arabic text: Tanzil Project (tanzil.net)',
            licenseDocUrl: 'https://tanzil.net/docs/text_license',
          ),
        );

    // 2. Seed Surah Al-Fatihah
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

    // 3. Seed religious content items
    await db.into(db.religiousContentItems).insert(
          ReligiousContentItemsCompanion.insert(
            contentId: 'quran:1:1',
            type: ReligiousContentType.quranAyah,
            reference: 'Q1:1',
            arabicText: const Value('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ'),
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

    // 4. Seed quran ayahs
    await db.into(db.quranAyahs).insert(
          QuranAyahsCompanion.insert(
            contentId: 'quran:1:1',
            surahNumber: 1,
            ayahNumberInSurah: 1,
            juz: 1,
            page: 1,
          ),
        );
    await db.into(db.quranAyahs).insert(
          QuranAyahsCompanion.insert(
            contentId: 'quran:1:2',
            surahNumber: 1,
            ayahNumberInSurah: 2,
            juz: 1,
            page: 1,
          ),
        );

    final ayahs = await repository.getSurah(1);

    expect(ayahs.length, 2);
    expect(ayahs[0].surahNumber, 1);
    expect(ayahs[0].ayahNumberInSurah, 1);
    expect(ayahs[0].arabicText, 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ');
    expect(ayahs[0].provenance.sourceName, 'Tanzil Project');
    expect(ayahs[0].provenance.license, 'CC BY 3.0');
    expect(
      ayahs[0].provenance.attributionText,
      'Arabic text: Tanzil Project (tanzil.net)',
    );
    expect(
      ayahs[0].provenance.licenseDocUrl,
      'https://tanzil.net/docs/text_license',
    );
    expect(ayahs[0].provenance.verificationStatus, 'verified');

    expect(ayahs[1].ayahNumberInSurah, 2);
    expect(ayahs[1].arabicText, 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ');
  });

  test('getAyah retrieves single ayah and resolves provenance dynamically from joined source',
      () async {
    // Seed a distinct custom source to prove provenance is NOT hardcoded
    final customSourceId = await db.into(db.contentSources).insert(
          ContentSourcesCompanion.insert(
            name: 'Dynamic Test Source',
            sourceUrl: 'https://example.org',
            license: 'Custom License',
            attributionText: 'Attribution: Dynamic Test Source',
            licenseDocUrl: 'https://example.org/license',
          ),
        );
    await db.into(db.surahs).insert(
          SurahsCompanion.insert(
            number: const Value(112),
            nameArabic: 'الإخلاص',
            nameTransliteration: 'Al-Ikhlas',
            nameEnglish: 'Sincerity',
            ayahCount: 4,
            revelationPlace: 'meccan',
          ),
        );
    await db.into(db.religiousContentItems).insert(
          ReligiousContentItemsCompanion.insert(
            contentId: 'quran:112:1',
            type: ReligiousContentType.quranAyah,
            reference: 'Q112:1',
            arabicText: const Value('قُلْ هُوَ اللَّهُ أَحَدٌ'),
            sourceId: customSourceId,
            contentVersion: 'v2.0',
            importedAt: DateTime.utc(2026, 2, 1),
            verificationStatus: const Value(VerificationStatus.reviewed),
          ),
        );
    await db.into(db.quranAyahs).insert(
          QuranAyahsCompanion.insert(
            contentId: 'quran:112:1',
            surahNumber: 112,
            ayahNumberInSurah: 1,
            juz: 30,
            page: 604,
          ),
        );

    final ayah = await repository.getAyah(112, 1);

    expect(ayah.contentId, 'quran:112:1');
    expect(ayah.surahNumber, 112);
    expect(ayah.ayahNumberInSurah, 1);
    expect(ayah.arabicText, 'قُلْ هُوَ اللَّهُ أَحَدٌ');
    // Verifies dynamic resolution from content_sources table
    expect(ayah.provenance.sourceName, 'Dynamic Test Source');
    expect(ayah.provenance.license, 'Custom License');
    expect(ayah.provenance.attributionText, 'Attribution: Dynamic Test Source');
    expect(ayah.provenance.licenseDocUrl, 'https://example.org/license');
    expect(ayah.provenance.verificationStatus, 'reviewed');
  });

  test('getTranslationsForSurah returns translations without throwing UnimplementedError',
      () async {
    final translations = await repository.getTranslationsForSurah(1, 'en');
    expect(translations, isA<List<TranslationText>>());
  });

  test('getTransliterationsForSurah returns transliterations without throwing UnimplementedError',
      () async {
    final transliterations = await repository.getTransliterationsForSurah(1);
    expect(transliterations, isA<List<TranslationText>>());
  });

  test('items without matching ContentSources row are not served without provenance',
      () async {
    // Disable foreign keys temporarily to simulate corrupted/unlinked data
    await db.customStatement('PRAGMA foreign_keys = OFF');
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
    await db.customStatement(
      'INSERT INTO religious_content_items '
      '(content_id, type, reference, arabic_text, source_id, content_version, imported_at, verification_status) '
      "VALUES ('quran:2:1', 'quranAyah', 'Q2:1', 'الم', 9999, 'v1.0', 1704067200, 'unverified')",
    );
    await db.into(db.quranAyahs).insert(
          QuranAyahsCompanion.insert(
            contentId: 'quran:2:1',
            surahNumber: 2,
            ayahNumberInSurah: 1,
            juz: 1,
            page: 2,
          ),
        );
    await db.customStatement('PRAGMA foreign_keys = ON');

    // Inner join on content_sources ensures unprovenanced items are not returned
    final ayahs = await repository.getSurah(2);
    expect(ayahs, isEmpty);
  });
}

