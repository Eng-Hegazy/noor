import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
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

    test('en.clearquran.txt is the active bundled translation; en.pickthall.txt is excluded', () {
      final pickthall = File('assets/database/en.pickthall.txt');
      expect(pickthall.existsSync(), isFalse, reason: 'en.pickthall.txt must not exist in assets/database');

      final clearQuran = File('assets/database/en.clearquran.txt');
      expect(clearQuran.existsSync(), isTrue, reason: 'en.clearquran.txt must exist as active translation');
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

      final pickthall = File('assets/database/en.pickthall.txt');
      expect(
        pickthall.existsSync(),
        isFalse,
        reason: 'en.pickthall.txt (uncleared commercial rights) must be excluded and deleted from assets',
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

    test('en.clearquran.txt is present, complete, verified by SHA-256, and contains 6,236 verses across 114 surahs', () {
      final file = File('assets/database/en.clearquran.txt');
      expect(file.existsSync(), isTrue, reason: 'en.clearquran.txt must exist in assets/database');

      // Verify exact byte size and SHA-256 digest
      final bytes = file.readAsBytesSync();
      expect(bytes.length, 803244, reason: 'Must match official ClearQuran Allah Edition file size');
      final digest = sha256.convert(bytes).toString().toUpperCase();
      expect(digest, '138B00041D6013F2DD96E84038529044DA53748E8C534942AF37EDD2A4CA3EB5');

      final lines = file.readAsLinesSync();
      final surahVerses = <int, Set<int>>{};
      final verseTexts = <String, String>{};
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
        verseTexts['$surahNum:$ayahNum'] = text;
        totalVerses++;
      }

      expect(surahVerses.keys.length, 114, reason: 'Must cover all 114 Surahs');
      expect(totalVerses, 6236, reason: 'Must contain exactly 6,236 Ayahs');

      // Verify specific landmark verses
      expect(surahVerses[1]!.length, 7, reason: 'Al-Fatihah has 7 verses');
      expect(surahVerses[2]!.length, 286, reason: 'Al-Baqarah has 286 verses');
      expect(surahVerses[114]!.length, 6, reason: 'An-Nas has 6 verses');

      // Verify verbatim text of landmark verses
      expect(verseTexts['1:1'], 'In the name of Allah, the Gracious, the Merciful.');
      expect(verseTexts['1:2'], 'Praise be to Allah, Lord of the Worlds.');
      expect(verseTexts['1:7'], 'The path of those You have blessed, not of those against whom there is anger, nor of those who are misguided.');
      expect(verseTexts['114:6'], contains('From among jinn and among people.'));
    });

    test('ClearQuran attribution and license entries exist in documentation and manifest', () {
      final notices = File('licenses/THIRD_PARTY_NOTICES.md');
      expect(notices.existsSync(), isTrue);
      final noticesContent = notices.readAsStringSync();
      expect(noticesContent, contains('Talal Itani'));
      expect(noticesContent, contains('ClearQuran.com'));
      expect(noticesContent, contains('CC BY-ND 4.0'));

      final jsonCatalog = File('licenses/content-sources.json');
      expect(jsonCatalog.existsSync(), isTrue);
      final parsed = jsonDecode(jsonCatalog.readAsStringSync()) as Map<String, dynamic>;
      final rawAssets = (parsed['assets'] as List<dynamic>).cast<Map<String, dynamic>>();
      final clearQuranAsset = rawAssets.firstWhere(
        (a) => a['filePath'] == 'assets/database/en.clearquran.txt',
        orElse: () => <String, dynamic>{},
      );
      expect(clearQuranAsset.isNotEmpty, isTrue);
      expect(clearQuranAsset['clearanceStatus'], 'CLEARED');
      expect(clearQuranAsset['commercialRedistribution'], isTrue);
      expect(clearQuranAsset['requiredAttribution'], 'Translation by Talal Itani, ClearQuran.com.');

      // Verify Ridawi Press is downgraded to PERMISSION NOT ESTABLISHED
      final candidates = (parsed['evaluatedLicensingCandidates'] as List<dynamic>).cast<Map<String, dynamic>>();
      final ridawi = candidates.firstWhere(
        (c) =>
            (c['authorOrRightsHolder']?.toString() ?? '').contains('Ridawi') ||
            (c['candidate']?.toString() ?? '').contains('Abu Hasan'),
        orElse: () => <String, dynamic>{},
      );
      expect(ridawi.isNotEmpty, isTrue);
      expect(ridawi['classification'], 'PERMISSION NOT ESTABLISHED');

      // Verify HadeethEnc Forty Hadith candidate is VERIFIED USABLE
      final hadithCandidate = candidates.firstWhere(
        (c) => (c['candidate']?.toString() ?? '').contains('Forty Hadith'),
      );
      expect(
        hadithCandidate['classification'],
        'VERIFIED USABLE UNDER LOCATED LICENSE (COMPLIANT IMPLEMENTATION INTEGRATED)',
      );
      expect(hadithCandidate['commercialMobileAppAllowed'], isTrue);

      // Verify HadeethEnc Adhkar candidate is VERIFIED USABLE
      final adhkarCandidate = candidates.firstWhere(
        (c) => (c['candidate']?.toString() ?? '').contains('Supplications'),
      );
      expect(
        adhkarCandidate['classification'],
        anyOf([
          'VERIFIED USABLE UNDER LOCATED LICENSE (SEPARATE COMPLIANT COLLECTION INTEGRATED)',
          'VERIFIED USABLE UNDER LOCATED LICENSE (COMPLIANT IMPLEMENTATION INTEGRATED)',
        ]),
      );
      expect(adhkarCandidate['commercialMobileAppAllowed'], isTrue);
    });

    test('hadeethenc_nawawi_snapshot.json is present, complete, verified by SHA-256, and contains 42 verified hadiths', () {
      final file = File('assets/database/hadeethenc_nawawi_snapshot.json');
      expect(file.existsSync(), isTrue, reason: 'Snapshot must exist');

      final bytes = file.readAsBytesSync();
      expect(bytes.length, 291315);
      final digest = sha256.convert(bytes).toString().toUpperCase();
      expect(digest, '10A64840A50E8D5F1B1B5C5A06A8F017D0569835DA5892DA19DA154959A18A63');

      final data = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      expect(data['totalEntries'], 42);
      expect((data['licenseConditions'] as List<dynamic>).length, 7);

      final entries = (data['entries'] as List<dynamic>).cast<Map<String, dynamic>>();
      expect(entries.length, 42);

      // Verify specific landmark hadiths
      final hadith1 = entries.firstWhere((e) => e['nawawiNumber'] == 1);
      expect(hadith1['id'], '66511');
      expect(hadith1['hadeeth'], contains('reward of deeds depends on intentions'));
      expect(hadith1['explanation'], isNotEmpty);
      expect((hadith1['hints'] as List<dynamic>).length, greaterThanOrEqualTo(1));

      final hadith2 = entries.firstWhere((e) => e['nawawiNumber'] == 2);
      expect(hadith2['id'], '4563');
      expect(hadith2['hadeeth'], anyOf([contains('Islam is to testify'), contains('Gabriel')]));

      final hadith42 = entries.firstWhere((e) => e['nawawiNumber'] == 42);
      expect(hadith42['id'], '5456');
      expect(hadith42['hadeeth'], contains('son of Adam, so long as you call upon Me'));
    });

    test('hadeethenc_supplications_snapshot.json is present, complete, verified by SHA-256, and contains 25 verified supplications', () {
      final file = File('assets/database/hadeethenc_supplications_snapshot.json');
      expect(file.existsSync(), isTrue, reason: 'Supplications snapshot must exist');

      final bytes = file.readAsBytesSync();
      expect(bytes.length, 145178);
      final digest = sha256.convert(bytes).toString().toUpperCase();
      expect(digest, '4FD5DC1F7B2152D8109FEA30B673CE4B554463CF5D6BDD22A661C0B23DC9601C');

      final data = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      expect(data['totalEntries'], 25);
      expect((data['licenseConditions'] as List<dynamic>).length, 7);
      expect(data['clarificationNote'], isNotEmpty);

      final entries = (data['entries'] as List<dynamic>).cast<Map<String, dynamic>>();
      expect(entries.length, 25);

      // Verify exact match: Sayyid al-Istighfar (5503)
      final sayyid = entries.firstWhere((e) => e['id'] == '5503');
      expect(sayyid['matchClassification'], 'EXACT_MATCH');
      expect(sayyid['matchedNoorId'], contains('Sayyid al-Istighfar'));
      expect(sayyid['attribution'], contains('Bukhāri'));
      expect(sayyid['explanation'], isNotEmpty);

      // Verify separate item: Allahumma a'inni (3518)
      final dhikrHelp = entries.firstWhere((e) => e['id'] == '3518');
      expect(dhikrHelp['matchClassification'], 'SEPARATE_ITEM');
      expect(dhikrHelp['attribution'], contains('Abu Dāwūd'));
      expect(dhikrHelp['grade'], 'Authentic');
    });

    test('ClearQuran is the active default translation and Pickthall is excluded from selectable options', () {
      expect(DatabaseQuranRepository.defaultTranslationId, DatabaseQuranRepository.clearQuranId);
      final defaultInfo = DatabaseQuranRepository.availableTranslations.firstWhere(
        (t) => t.id == DatabaseQuranRepository.defaultTranslationId,
      );
      expect(defaultInfo.id, DatabaseQuranRepository.clearQuranId);
      expect(defaultInfo.isClearedForRelease, isTrue);
      expect(defaultInfo.license, 'CC BY-ND 4.0');

      // Only cleared translations may be selectable in availableTranslations
      expect(
        DatabaseQuranRepository.availableTranslations.every((t) => t.isClearedForRelease),
        isTrue,
      );

      // Uncleared translations (e.g. Pickthall 1930) must NOT be selectable
      final hasPickthall = DatabaseQuranRepository.availableTranslations.any(
        (t) => t.id == DatabaseQuranRepository.pickthallId,
      );
      expect(hasPickthall, isFalse);

      // Fallback behavior: any legacy or uncleared ID safely resolves to ClearQuran
      expect(DatabaseQuranRepository.canonicalTranslationId(null), DatabaseQuranRepository.clearQuranId);
      expect(DatabaseQuranRepository.canonicalTranslationId('en.clearquran'), DatabaseQuranRepository.clearQuranId);
      expect(DatabaseQuranRepository.canonicalTranslationId('pickthall'), DatabaseQuranRepository.clearQuranId);
    });

    test('Quran recitations verified manifest is present, complete, and populated strictly from upstream API metadata', () {
      final manifestFile = File('licenses/quran-recitations-verified-manifest.json');
      expect(manifestFile.existsSync(), isTrue, reason: 'quran-recitations-verified-manifest.json must exist');

      final data = jsonDecode(manifestFile.readAsStringSync()) as Map<String, dynamic>;
      expect(data['manifestVersion'], '1.0.0');
      expect(data['reciters'], isA<List<dynamic>>());

      final reciters = (data['reciters'] as List<dynamic>).cast<Map<String, dynamic>>();
      expect(reciters.length, 1, reason: 'Exactly 1 verified reciter in manifest (Anas Adam)');

      final anas = reciters.firstWhere((r) => r['reciterId'] == 'anas_adam_cc_by_sa');
      expect(anas['availableSurahCount'], 27);
      final anasRecordings = (anas['recordings'] as List<dynamic>).cast<Map<String, dynamic>>();
      expect(anasRecordings.length, 27);

      for (final rec in anasRecordings) {
        expect(rec['uploader'], 'Anasskoko');
        // Upstream Wikimedia Commons API license strictly populated:
        expect(rec['verifiedLicense'], 'CC BY-SA 4.0');
        expect(rec['httpStatus'], 200);
        final fileUrl = rec['canonicalFilePageUrl'] as String;
        expect(fileUrl.startsWith('https://commons.wikimedia.org/wiki/File:'), isTrue);
        expect(fileUrl.contains(' '), isFalse, reason: 'File page URL must not contain unencoded spaces');
        expect(RegExp(r'[\u0600-\u06FF]').hasMatch(fileUrl), isFalse, reason: 'File page URL must not contain raw Arabic unicode characters');
        final mediaUrl = rec['canonicalMediaUrl'] as String;
        expect(mediaUrl.startsWith('https://upload.wikimedia.org/wikipedia/commons/'), isTrue);
      }

      // Unverified or gated reciters remain strictly absent from cleared manifest
      final reciterIds = reciters.map((r) => r['reciterId']).toList();
      expect(reciterIds, isNot(contains('aaqib_azeez_cc0')));
      expect(reciterIds, isNot(contains('husary')));
      expect(reciterIds, isNot(contains('minshawy')));
      expect(reciterIds, isNot(contains('abdulbaset')));
      expect(reciterIds, isNot(contains('alafasy')));
    });
  });
}

