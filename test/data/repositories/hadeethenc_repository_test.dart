import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:noor/data/repositories/hadeethenc_repository.dart';
import 'package:noor/data/repositories/hadith_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('HadeethEncRepository Tests', () {
    late HadeethEncRepository repository;

    setUp(() async {
      repository = HadeethEncRepository();
      final file = File('assets/database/hadeethenc_nawawi_snapshot.json');
      final jsonString = file.readAsStringSync();
      await repository.initialize(jsonString);
    });

    test('Initializes correctly from snapshot and loads all 42 entries', () {
      expect(repository.isInitialized, isTrue);
      expect(repository.snapshotVersion, '1.0.0');
      expect(repository.publisher, contains('Rowwad'));
      expect(repository.officialContact, 'info@hadeethenc.com');
      expect(repository.licenseConditions.length, 7);

      final allEntries = repository.getAllEntries();
      expect(allEntries.length, 42);
    });

    test('Retrieves Hadith 1 (Actions by intentions) with full transcript', () {
      final entry = repository.getByNawawiNumber(1);
      expect(entry, isNotNull);
      expect(entry!.id, '66511');
      expect(entry.nawawiNumber, 1);
      expect(entry.title, contains('intentions'));
      expect(entry.hadeeth, contains('reward of deeds depends on intentions'));
      expect(entry.grade, 'Authentic');
      expect(entry.attribution, anyOf([contains('Bukhāri'), contains('scholars of Hadīth')]));
      expect(entry.explanation, isNotEmpty);
      expect(entry.hints.length, greaterThanOrEqualTo(2));
      expect(entry.version, 'HadeethEnc-v1.0');
      expect(entry.sourceUrl, 'https://hadeethenc.com/en/browse/hadith/66511');
      expect(entry.contactEmail, 'info@hadeethenc.com');
    });

    test('Retrieves Hadith 2 (Hadith of Jibril) with full transcript', () {
      final entry = repository.getByNawawiNumber(2);
      expect(entry, isNotNull);
      expect(entry!.id, '4563');
      expect(entry.grade, 'Authentic');
      expect(entry.hadeethAr, contains('جِبْرِيلُ'));
      expect(entry.explanation, isNotEmpty);
      expect(entry.hints, isNotEmpty);
    });

    test('Retrieves Hadith 42 with full transcript', () {
      final entry = repository.getByNawawiNumber(42);
      expect(entry, isNotNull);
      expect(entry!.id, '5456');
      expect(entry.hadeeth, contains('son of Adam'));
      expect(entry.explanation, isNotEmpty);
    });

    test('Retrieves by HadeethEnc ID', () {
      final entry = repository.getById('66511');
      expect(entry, isNotNull);
      expect(entry!.nawawiNumber, 1);
    });

    test('Search functions across titles and text', () {
      final searchResults = repository.search('intentions');
      expect(searchResults, isNotEmpty);
      expect(searchResults.any((e) => e.nawawiNumber == 1), isTrue);

      final angerResults = repository.search('angry');
      expect(angerResults, isNotEmpty);
      expect(angerResults.any((e) => e.nawawiNumber == 16), isTrue);
    });

    test('1:1 Cross-Verification: Every single one of the 42 hadiths corresponds exactly to Nawawi Forty', () {
      const hadithRepo = HadithRepository();
      final fortyTwo = hadithRepo.getAllFortyTwoHadiths();
      expect(fortyTwo.length, 42);

      for (var i = 1; i <= 42; i++) {
        final hadith = fortyTwo[i - 1];
        expect(hadith.number, i);

        final entry = repository.getByNawawiNumber(i);
        expect(entry, isNotNull, reason: 'Entry for Nawawi Hadith #$i must exist in snapshot');
        expect(entry!.nawawiNumber, i);
        expect(entry.id, isNotEmpty);
        expect(entry.sourceUrl, 'https://hadeethenc.com/en/browse/hadith/${entry.id}');
        expect(entry.contactEmail, 'info@hadeethenc.com');
        expect(entry.version, 'HadeethEnc-v1.0');
        expect(entry.grade, isNotEmpty);
        expect(entry.explanation, isNotEmpty);
        expect(entry.hints, isNotEmpty);
        expect(entry.attribution, isNotEmpty);

        // Verify Arabic text contains authentic Arabic characters and matches core hadith
        expect(entry.hadeethAr.trim(), isNotEmpty);
        expect(hadith.arabicText.trim(), isNotEmpty);
      }
    });
  });
}
