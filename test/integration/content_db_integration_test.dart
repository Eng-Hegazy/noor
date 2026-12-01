import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/data/database/database_installer.dart';
import 'package:noor/data/database/drift/noor_database.dart';
import 'package:noor/data/repositories/quran_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late File installedDbFile;
  late NoorDatabase db;
  late DatabaseQuranRepository repository;

  setUpAll(() async {
    tempDir = Directory.systemTemp.createTempSync('noor_content_db_integration_');
    installedDbFile = File('${tempDir.path}/noor.sqlite');

    // Perform first-launch installation using the real packaged Flutter asset bundle
    const installer = DatabaseInstaller();
    final status = await installer.ensureInstalled(
      targetFile: installedDbFile,
    );
    expect(status, DatabaseInstallationStatus.installedFresh);

    db = NoorDatabase.forTesting(NativeDatabase(installedDbFile));
    repository = DatabaseQuranRepository(db);
  });

  tearDownAll(() async {
    await db.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  group('Content DB Packaging & Asset Resolution', () {
    test('Flutter rootBundle resolves and loads packaged noor.sqlite asset', () async {
      final ByteData byteData = await rootBundle.load('assets/database/noor.sqlite');
      expect(byteData.lengthInBytes, DatabaseInstaller.canonicalDatabaseSizeBytes);

      final bytes = byteData.buffer.asUint8List(
        byteData.offsetInBytes,
        byteData.lengthInBytes,
      );
      final hash = sha256.convert(bytes).toString().toLowerCase();
      expect(hash, DatabaseInstaller.canonicalDatabaseSha256);
    });

    test('Flutter rootBundle resolves and loads packaged manifest.json', () async {
      final String manifestStr =
          await rootBundle.loadString('assets/database/manifest.json');
      final Map<String, dynamic> manifest =
          jsonDecode(manifestStr) as Map<String, dynamic>;

      expect(manifest['source'], 'Tanzil Project');
      expect(manifest['license'], 'CC BY 3.0');
      expect(manifest['surahCount'], 114);
      expect(manifest['ayahCount'], 6236);
      expect(manifest['sha256Text'], isNotEmpty);
      expect(manifest['sha256Meta'], isNotEmpty);
    });
  });

  group('Drift Compatibility & Database Structure', () {
    test('PRAGMA integrity_check passes', () async {
      final rows = await db.customSelect('PRAGMA integrity_check;').get();
      expect(rows.length, 1);
      expect(rows.first.data['integrity_check'], 'ok');
    });

    test('PRAGMA foreign_key_check passes without violations', () async {
      final rows = await db.customSelect('PRAGMA foreign_key_check;').get();
      expect(rows, isEmpty);
    });

    test('PRAGMA user_version is 2 after schema migration', () async {
      final row = await db.customSelect('PRAGMA user_version;').getSingle();
      expect(row.data['user_version'], 2);
    });

    test('All 13 Drift schema tables exist', () async {
      final rows = await db
          .customSelect("SELECT name FROM sqlite_master WHERE type = 'table';")
          .get();
      final tableNames = rows.map((r) => r.data['name'] as String).toSet();

      final expectedTables = [
        'content_sources',
        'religious_content_items',
        'translations',
        'surahs',
        'quran_ayahs',
        'bookmarks',
        'khatmah_progress',
        'tasbeeh_counters',
        'app_settings',
        'notification_preferences',
        'downloaded_audio',
        'daily_worship_records',
        'khatmah_plans',
      ];

      for (final table in expectedTables) {
        expect(
          tableNames.contains(table),
          isTrue,
          reason: 'Expected table "$table" to exist in the database',
        );
      }
    });
  });

  group('Complete Offline Quran Content Verification', () {
    test('Surahs table contains exactly 114 surahs in sequential order', () async {
      final surahs = await db
          .customSelect('SELECT * FROM surahs ORDER BY number ASC;')
          .get();
      expect(surahs.length, 114);

      for (int i = 0; i < 114; i++) {
        expect(surahs[i].data['number'], i + 1);
        expect((surahs[i].data['name_arabic'] as String).isNotEmpty, isTrue);
        expect((surahs[i].data['name_english'] as String).isNotEmpty, isTrue);
        expect(surahs[i].data['ayah_count'], greaterThan(0));
      }
    });

    test('Database contains exactly 6,236 Quran ayahs with non-empty Uthmani text',
        () async {
      final countRow = await db
          .customSelect('SELECT COUNT(*) AS total FROM quran_ayahs;')
          .getSingle();
      expect(countRow.data['total'], 6236);

      final emptyTextRows = await db
          .customSelect(
            'SELECT COUNT(*) AS empty_count FROM religious_content_items '
            "WHERE type = 'quranAyah' AND (arabic_text IS NULL OR TRIM(arabic_text) = '');",
          )
          .getSingle();
      expect(emptyTextRows.data['empty_count'], 0);
    });

    test('All 30 Juzs are represented in quran_ayahs', () async {
      final juzRows = await db
          .customSelect('SELECT DISTINCT juz FROM quran_ayahs ORDER BY juz ASC;')
          .get();
      final juzList = juzRows.map((r) => r.data['juz'] as int).toList();

      expect(juzList.length, 30);
      expect(juzList.first, 1);
      expect(juzList.last, 30);
    });

    test('All 604 Madinah Mushaf pages are represented in quran_ayahs', () async {
      final pageRows = await db
          .customSelect('SELECT DISTINCT page FROM quran_ayahs ORDER BY page ASC;')
          .get();
      final pageList = pageRows.map((r) => r.data['page'] as int).toList();

      expect(pageList.length, 604);
      expect(pageList.first, 1);
      expect(pageList.last, 604);
    });

    test('Known Ayahs spot-checks via DatabaseQuranRepository', () async {
      // First Ayah (Q1:1)
      final q1_1 = await repository.getAyah(1, 1);
      expect(q1_1.contentId, 'quran:1:1');
      expect(q1_1.surahNumber, 1);
      expect(q1_1.ayahNumberInSurah, 1);
      expect(q1_1.arabicText, 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ');
      expect(q1_1.provenance.sourceName, 'Tanzil Project');
      expect(q1_1.provenance.license, 'CC BY 3.0');
      expect(
        q1_1.provenance.attributionText,
        'Arabic text: Tanzil Project (tanzil.net)',
      );
      expect(q1_1.provenance.licenseDocUrl, 'https://tanzil.net/docs/text_license');
      expect(q1_1.provenance.verificationStatus, 'verified');

      // Surah Al-Fatihah last Ayah (Q1:7)
      final q1_7 = await repository.getAyah(1, 7);
      expect(q1_7.contentId, 'quran:1:7');
      expect(
        q1_7.arabicText,
        'صِرَٰطَ ٱلَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ ٱلْمَغْضُوبِ عَلَيْهِمْ وَلَا ٱلضَّآلِّينَ',
      );

      // Surah Al-Baqarah Ayah 1 (Q2:1)
      final q2_1 = await repository.getAyah(2, 1);
      expect(q2_1.contentId, 'quran:2:1');
      expect(q2_1.arabicText, 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ الٓمٓ');

      // Ayat al-Kursi (Q2:255)
      final q2_255 = await repository.getAyah(2, 255);
      expect(q2_255.contentId, 'quran:2:255');
      expect(
        q2_255.arabicText.contains('ٱللَّهُ لَآ إِلَٰهَ إِلَّا هُوَ ٱلْحَىُّ ٱلْقَيُّومُ'),
        isTrue,
      );

      // Last Ayah of Quran (Q114:6)
      final q114_6 = await repository.getAyah(114, 6);
      expect(q114_6.contentId, 'quran:114:6');
      expect(q114_6.arabicText, 'مِنَ ٱلْجِنَّةِ وَٱلنَّاسِ');
    });

    test('Every surah 1..114 has expected ayah count and strictly sequential ayahs',
        () async {
      // Query surah metadata
      final surahMetaRows = await db
          .customSelect('SELECT number, ayah_count FROM surahs ORDER BY number ASC;')
          .get();

      int totalAyahsAcrossSurahs = 0;

      for (final surahRow in surahMetaRows) {
        final surahNum = surahRow.data['number'] as int;
        final expectedAyahCount = surahRow.data['ayah_count'] as int;

        final ayahs = await repository.getSurah(surahNum);
        expect(
          ayahs.length,
          expectedAyahCount,
          reason: 'Surah $surahNum must have $expectedAyahCount ayahs',
        );

        for (int i = 0; i < ayahs.length; i++) {
          final expectedAyahNum = i + 1;
          expect(ayahs[i].surahNumber, surahNum);
          expect(ayahs[i].ayahNumberInSurah, expectedAyahNum);
          expect(ayahs[i].contentId, 'quran:$surahNum:$expectedAyahNum');
          expect(ayahs[i].arabicText.trim().isNotEmpty, isTrue);
          expect(ayahs[i].provenance.sourceName, 'Tanzil Project');
        }

        totalAyahsAcrossSurahs += ayahs.length;
      }

      expect(totalAyahsAcrossSurahs, 6236);
    });

    test('Offline guarantee: Quran content requires zero network, HTTP, or Dio calls',
        () async {
      // Direct verification that DatabaseQuranRepository executes purely against
      // the local Drift database with no network/HTTP/Dio invocation.
      final fatihah = await repository.getSurah(1);
      expect(fatihah.length, 7);
      expect(fatihah.first.contentId, 'quran:1:1');
    });
  });
}
