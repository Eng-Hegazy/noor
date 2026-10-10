import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/data/database/drift/noor_database.dart';
import 'package:noor/data/repositories/quran_repository.dart';

void main() {
  group('Content Licensing & Rights Clearance Verification', () {
    late NoorDatabase db;
    late DatabaseQuranRepository repository;

    setUp(() {
      db = NoorDatabase.forTesting(NativeDatabase.memory());
      repository = DatabaseQuranRepository(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('en.pickthall.txt is present, complete, and contains 6,236 verses across 114 surahs', () {
      final file = File('assets/database/en.pickthall.txt');
      expect(file.existsSync(), isTrue, reason: 'en.pickthall.txt must exist in assets/database');

      final lines = file.readAsLinesSync();
      final surahVerses = <int, Set<int>>{};
      int totalVerses = 0;

      for (final line in lines) {
        final trimmed = line.trim();
        if (trimmed.isEmpty || trimmed.startsWith('#')) continue;

        final parts = trimmed.split('|');
        expect(
          parts.length,
          greaterThanOrEqualTo(3),
          reason: 'Each line must follow surah|ayah|text format',
        );

        final surahNum = int.tryParse(parts[0]);
        final ayahNum = int.tryParse(parts[1]);
        final text = parts.sublist(2).join('|');

        expect(surahNum, isNotNull);
        expect(ayahNum, isNotNull);
        expect(text.trim(), isNotEmpty);

        surahVerses.putIfAbsent(surahNum!, () => <int>{}).add(ayahNum!);
        totalVerses++;
      }

      expect(surahVerses.keys.length, 114, reason: 'Must cover all 114 Surahs');
      expect(totalVerses, 6236, reason: 'Must contain exactly 6,236 Ayahs');

      // Verify specific landmark verses
      expect(surahVerses[1]!.length, 7, reason: 'Al-Fatihah has 7 verses');
      expect(surahVerses[2]!.length, 286, reason: 'Al-Baqarah has 286 verses');
      expect(surahVerses[114]!.length, 6, reason: 'An-Nas has 6 verses');
    });

    test('Uncertified/copyleft assets are strictly excluded from packaging', () {
      final translit = File('assets/database/en.transliteration.txt');
      expect(
        translit.existsSync(),
        isFalse,
        reason: 'en.transliteration.txt (CC BY-SA 4.0 copyleft) must be deleted from assets',
      );

      final sahih = File('assets/database/en.sahih.txt');
      expect(
        sahih.existsSync(),
        isFalse,
        reason: 'en.sahih.txt (restricted commercial rights) must be deleted from assets',
      );
    });

    test('QuranRepository transliteration methods fail closed cleanly without crashing', () async {
      final list = await repository.getTransliterationsForSurah(1);
      expect(list, isEmpty);

      final ayahTranslit = await repository.getTransliterationForAyah(1, 1);
      expect(ayahTranslit, isNull);
    });

    test('Central license registry files are present and valid', () {
      final notices = File('licenses/THIRD_PARTY_NOTICES.md');
      expect(notices.existsSync(), isTrue);
      final noticesContent = notices.readAsStringSync();
      expect(noticesContent, contains('Marmaduke Pickthall'));
      expect(noticesContent, contains('Tanzil Project'));
      expect(noticesContent, contains('CC BY 3.0'));
      expect(noticesContent, contains('SIL Open Font License'));

      final jsonCatalog = File('licenses/content-sources.json');
      expect(jsonCatalog.existsSync(), isTrue);
      final parsed = jsonDecode(jsonCatalog.readAsStringSync()) as Map<String, dynamic>;
      final rawAssets = parsed['assets'];
      expect(rawAssets, isA<List<dynamic>>());
      final assets = (rawAssets as List<dynamic>).cast<Map<String, dynamic>>();
      final clearedAssets = assets.where((a) => a['clearanceStatus'] == 'CLEARED').toList();
      expect(clearedAssets.length, greaterThanOrEqualTo(4));
    });
  });
}
