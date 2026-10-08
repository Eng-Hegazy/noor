import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/data/database/drift/noor_database.dart';
import 'package:noor/data/repositories/quran_repository.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../../tool/content_import/src/pipeline_stage.dart';
import '../../../tool/content_import/src/tanzil/tanzil_importer.dart';
import '../../../tool/content_import/src/tanzil/tanzil_models.dart';
import '../../../tool/content_import/src/tanzil/tanzil_parser.dart';
import '../../../tool/content_import/src/tanzil/tanzil_validator.dart';

void main() {
  const parser = TanzilParser();
  const validator = TanzilValidator();

  const validMinimalXml = '''<?xml version="1.0" encoding="utf-8" ?>
<quran type="metadata" version="1.0">
  <suras>
    <sura index="1" ayas="2" name="الفاتحة" tname="Al-Faatiha" ename="The Opening" type="Meccan" />
    <sura index="2" ayas="1" name="البقرة" tname="Al-Baqara" ename="The Cow" type="Medinan" />
  </suras>
  <juzs>
    <juz index="1" sura="1" aya="1" />
  </juzs>
  <pages>
    <page index="1" sura="1" aya="1" />
  </pages>
</quran>''';

  const validMinimalText = '''# Header comment
1|1|بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ
1|2|ٱلْحَمْدُ لِلَّهِ رَبِّ ٱلْعَٰلَمِينَ
2|1|الٓمٓ
''';

  group('TanzilParser and TanzilValidator unit tests', () {
    test('1. Valid minimal fixture parses successfully', () {
      final metadata = parser.parseMetadataXml(validMinimalXml);
      expect(metadata.surahs.length, 2);
      expect(metadata.surahs[0].nameEnglish, 'The Opening');
      expect(metadata.surahs[1].nameArabic, 'البقرة');

      final raw = parser.parseText(validMinimalText);
      expect(raw.length, 3);

      final ayahs = parser.resolveAyahsWithBoundaries(
        rawAyahs: raw,
        metadata: metadata,
      );
      expect(ayahs.length, 3);
      expect(ayahs[0].contentId, 'quran:1:1');
      expect(ayahs[0].reference, 'Q1:1');
      expect(ayahs[0].juz, 1);
      expect(ayahs[0].page, 1);

      // Validation passes with custom expected counts
      validator.validateMetadata(
        metadata,
        expectedSurahs: 2,
        expectedJuzs: 1,
        expectedPages: 1,
      );
      validator.validateAyahs(
        ayahs,
        metadata,
        expectedTotalAyahs: 3,
        expectedSurahCount: 2,
      );
    });

    test('2. Missing surah is rejected', () {
      final metadata = parser.parseMetadataXml(validMinimalXml);
      // Text only contains surah 1 ayahs, missing surah 2
      const textMissingSurah = '''
1|1|بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ
1|2|ٱلْحَمْدُ لِلَّهِ رَبِّ ٱلْعَٰلَمِينَ
''';
      final raw = parser.parseText(textMissingSurah);
      final ayahs = parser.resolveAyahsWithBoundaries(
        rawAyahs: raw,
        metadata: metadata,
      );

      expect(
        () => validator.validateAyahs(
          ayahs,
          metadata,
          expectedTotalAyahs: 2,
          expectedSurahCount: 2,
        ),
        throwsA(isA<PipelineValidationError>()),
      );
    });

    test('3. Duplicate surah is rejected', () {
      const duplicateSurahXml = '''<quran>
  <suras>
    <sura index="1" ayas="2" name="الفاتحة" tname="Al-Faatiha" ename="The Opening" type="Meccan" />
    <sura index="1" ayas="2" name="الفاتحة" tname="Al-Faatiha" ename="The Opening" type="Meccan" />
  </suras>
  <juzs><juz index="1" sura="1" aya="1" /></juzs>
  <pages><page index="1" sura="1" aya="1" /></pages>
</quran>''';
      final metadata = parser.parseMetadataXml(duplicateSurahXml);
      expect(
        () => validator.validateMetadata(
          metadata,
          expectedSurahs: 2,
          expectedJuzs: 1,
          expectedPages: 1,
        ),
        throwsA(isA<PipelineValidationError>()),
      );
    });

    test('4. Missing ayah is rejected', () {
      final metadata = parser.parseMetadataXml(validMinimalXml);
      // Surah 1 has ayah 1 and 3, missing ayah 2
      const textMissingAyah = '''
1|1|بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ
1|3|ٱلرَّحْمَٰنِ ٱلرَّحِيمِ
2|1|الٓمٓ
''';
      final raw = parser.parseText(textMissingAyah);
      final ayahs = parser.resolveAyahsWithBoundaries(
        rawAyahs: raw,
        metadata: metadata,
      );
      expect(
        () => validator.validateAyahs(
          ayahs,
          metadata,
          expectedTotalAyahs: 3,
          expectedSurahCount: 2,
        ),
        throwsA(isA<PipelineValidationError>()),
      );
    });

    test('5. Duplicate ayah is rejected', () {
      final metadata = parser.parseMetadataXml(validMinimalXml);
      const textDuplicateAyah = '''
1|1|بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ
1|1|بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ
2|1|الٓمٓ
''';
      final raw = parser.parseText(textDuplicateAyah);
      final ayahs = parser.resolveAyahsWithBoundaries(
        rawAyahs: raw,
        metadata: metadata,
      );
      expect(
        () => validator.validateAyahs(
          ayahs,
          metadata,
          expectedTotalAyahs: 3,
          expectedSurahCount: 2,
        ),
        throwsA(isA<PipelineValidationError>()),
      );
    });

    test('6. Out-of-order ayah is rejected', () {
      final metadata = parser.parseMetadataXml(validMinimalXml);
      const textOutOfOrder = '''
1|2|ٱلْحَمْدُ لِلَّهِ رَبِّ ٱلْعَٰلَمِينَ
1|1|بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ
2|1|الٓمٓ
''';
      final raw = parser.parseText(textOutOfOrder);
      final ayahs = parser.resolveAyahsWithBoundaries(
        rawAyahs: raw,
        metadata: metadata,
      );
      expect(
        () => validator.validateAyahs(
          ayahs,
          metadata,
          expectedTotalAyahs: 3,
          expectedSurahCount: 2,
        ),
        throwsA(isA<PipelineValidationError>()),
      );
    });

    test('7. Invalid ayah number is rejected', () {
      const textInvalidAyahNum = '''
1|0|بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ
''';
      expect(
        () => parser.parseText(textInvalidAyahNum),
        throwsA(isA<PipelineValidationError>()),
      );
    });

    test('8. Malformed source line is rejected', () {
      const textMalformed = '''
1|1
''';
      expect(
        () => parser.parseText(textMalformed),
        throwsA(isA<PipelineValidationError>()),
      );

      const textEmptyArabic = '''
1|1|  
''';
      expect(
        () => parser.parseText(textEmptyArabic),
        throwsA(isA<PipelineValidationError>()),
      );
    });

    test('9. Missing provenance is rejected', () {
      final incompleteProvenance = TanzilSourceInfo(
        name: '',
        sourceUrl: 'https://tanzil.net',
        license: 'CC BY 3.0',
        attributionText: 'att',
        licenseDocUrl: 'https://tanzil.net/docs/text_license',
        contentVersion: '1.0',
        importedAt: DateTime.utc(2021, 2, 1),
      );
      expect(
        () => validator.validateProvenance(incompleteProvenance),
        throwsA(isA<PipelineValidationError>()),
      );
    });
  });

  group('TanzilImporter integration tests', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('noor_tanzil_test_');
    });

    tearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test('10. Deterministic IDs are stable and consistent', () {
      final metadata = parser.parseMetadataXml(validMinimalXml);
      final raw = parser.parseText(validMinimalText);
      final ayahs1 = parser.resolveAyahsWithBoundaries(
        rawAyahs: raw,
        metadata: metadata,
      );
      final ayahs2 = parser.resolveAyahsWithBoundaries(
        rawAyahs: raw,
        metadata: metadata,
      );

      expect(ayahs1.length, ayahs2.length);
      for (int i = 0; i < ayahs1.length; i++) {
        expect(ayahs1[i].contentId, ayahs2[i].contentId);
        expect(ayahs1[i].reference, ayahs2[i].reference);
      }
    });

    test('11. Same input produces equivalent deterministic output', () async {
      final metaFile = File('${tempDir.path}/meta.xml')..writeAsStringSync(validMinimalXml);
      final textFile = File('${tempDir.path}/text.txt')..writeAsStringSync(validMinimalText);
      final dbPath1 = '${tempDir.path}/out1.sqlite';
      final dbPath2 = '${tempDir.path}/out2.sqlite';

      const importer = TanzilImporter();
      await importer.run(
        textFilePath: textFile.path,
        metaFilePath: metaFile.path,
        outputDbPath: dbPath1,
        expectedSurahs: 2,
        expectedTotalAyahs: 3,
        expectedJuzs: 1,
        expectedPages: 1,
      );
      await importer.run(
        textFilePath: textFile.path,
        metaFilePath: metaFile.path,
        outputDbPath: dbPath2,
        expectedSurahs: 2,
        expectedTotalAyahs: 3,
        expectedJuzs: 1,
        expectedPages: 1,
      );

      final db1 = sqlite3.open(dbPath1);
      final db2 = sqlite3.open(dbPath2);

      final ayahs1 = db1.select('SELECT content_id, arabic_text FROM quran_ayahs JOIN religious_content_items USING(content_id);');
      final ayahs2 = db2.select('SELECT content_id, arabic_text FROM quran_ayahs JOIN religious_content_items USING(content_id);');

      expect(ayahs1.length, ayahs2.length);
      for (int i = 0; i < ayahs1.length; i++) {
        expect(ayahs1[i]['content_id'], ayahs2[i]['content_id']);
        expect(ayahs1[i]['arabic_text'], ayahs2[i]['arabic_text']);
      }

      db1.close();
      db2.close();
    });

    test('12 & 13. Foreign keys valid and ContentSources provenance attached', () async {
      final metaFile = File('${tempDir.path}/meta.xml')..writeAsStringSync(validMinimalXml);
      final textFile = File('${tempDir.path}/text.txt')..writeAsStringSync(validMinimalText);
      final dbPath = '${tempDir.path}/fk_test.sqlite';

      const importer = TanzilImporter();
      await importer.run(
        textFilePath: textFile.path,
        metaFilePath: metaFile.path,
        outputDbPath: dbPath,
        expectedSurahs: 2,
        expectedTotalAyahs: 3,
        expectedJuzs: 1,
        expectedPages: 1,
      );

      final db = sqlite3.open(dbPath);
      final fkCheck = db.select('PRAGMA foreign_key_check;');
      expect(fkCheck, isEmpty);

      final sourceRows = db.select('SELECT * FROM content_sources WHERE id = 1;');
      expect(sourceRows.length, 1);
      expect(sourceRows.first['name'], 'Tanzil Project');
      expect(sourceRows.first['license'], 'CC BY 3.0');
      expect(sourceRows.first['license_doc_url'], 'https://tanzil.net/docs/text_license');

      db.close();
    });

    test('14. Import failure never leaves a partially generated final database (fail-closed)', () async {
      final metaFile = File('${tempDir.path}/meta.xml')..writeAsStringSync(validMinimalXml);
      // Malformed text missing ayah 2
      final brokenTextFile = File('${tempDir.path}/broken.txt')
        ..writeAsStringSync('1|1|بِسْمِ اللَّهِ\n');
      final finalDbPath = '${tempDir.path}/fail_closed.sqlite';

      const importer = TanzilImporter();
      expect(
        () => importer.run(
          textFilePath: brokenTextFile.path,
          metaFilePath: metaFile.path,
          outputDbPath: finalDbPath,
          expectedSurahs: 2,
          expectedTotalAyahs: 3,
          expectedJuzs: 1,
          expectedPages: 1,
        ),
        throwsA(isA<PipelineValidationError>()),
      );


      // Verify that final database file does not exist
      expect(File(finalDbPath).existsSync(), isFalse);
      // Verify that temporary file was also cleaned up
      expect(File('$finalDbPath.tmp').existsSync(), isFalse);
    });

    test('15 & 16. Full Tanzil import passes all structural validation and integrates with DatabaseQuranRepository', () async {
      const importer = TanzilImporter();
      final result = await importer.run(
        textFilePath: 'tool/content_import/data/quran-uthmani.txt',
        metaFilePath: 'tool/content_import/data/quran-data.xml',
        outputDbPath: 'tool/content_import/output/noor.sqlite',
      );

      expect(result.surahCount, 114);
      expect(result.ayahCount, 6236);
      expect(result.sourceName, 'Tanzil Project');
      expect(result.license, 'CC BY 3.0');

      // Now open the generated SQLite database using NoorDatabase and query via DatabaseQuranRepository
      final dbFile = File('tool/content_import/output/noor.sqlite');
      expect(dbFile.existsSync(), isTrue);

      final noorDb = NoorDatabase.forTesting(NativeDatabase(dbFile));
      final repository = DatabaseQuranRepository(noorDb);

      // Verify Surah Al-Fatihah (7 ayahs)
      final fatihah = await repository.getSurah(1);
      expect(fatihah.length, 7);
      expect(fatihah[0].contentId, 'quran:1:1');
      expect(fatihah[0].arabicText, 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ');
      expect(fatihah[0].provenance.sourceName, 'Tanzil Project');
      expect(fatihah[0].provenance.license, 'CC BY 3.0');
      expect(
        fatihah[0].provenance.attributionText,
        'Arabic text: Tanzil Project (tanzil.net)',
      );
      expect(fatihah[0].provenance.verificationStatus, 'verified');

      // Verify Ayat al-Kursi (2:255)
      final kursi = await repository.getAyah(2, 255);
      expect(kursi.contentId, 'quran:2:255');
      expect(
        kursi.arabicText.contains('ٱللَّهُ لَآ إِلَٰهَ إِلَّا هُوَ ٱلْحَىُّ ٱلْقَيُّومُ'),
        isTrue,
      );
      expect(kursi.provenance.sourceName, 'Tanzil Project');

      // Verify Surah An-Nas (114, 6 ayahs)
      final nas = await repository.getSurah(114);
      expect(nas.length, 6);
      expect(nas.last.contentId, 'quran:114:6');
      expect(nas.last.arabicText, 'مِنَ ٱلْجِنَّةِ وَٱلنَّاسِ');

      await noorDb.close();
    });
  });
}
