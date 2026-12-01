import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:noor/data/repositories/hadeethenc_supplications_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('HadeethEncSupplicationsRepository Tests', () {
    late HadeethEncSupplicationsRepository repository;

    setUp(() async {
      repository = HadeethEncSupplicationsRepository();
      final file = File('assets/database/hadeethenc_supplications_snapshot.json');
      final jsonString = file.readAsStringSync();
      await repository.initialize(jsonString);
    });

    test('Initializes correctly from snapshot and loads all 25 entries', () {
      expect(repository.isInitialized, isTrue);
      expect(repository.snapshotVersion, '1.0.0');
      expect(repository.publisher, contains('Rowwad'));
      expect(repository.officialContact, 'info@hadeethenc.com');
      expect(repository.licenseConditions.length, 7);
      expect(repository.clarificationNote, contains('Condition 4'));

      final allEntries = repository.getAllEntries();
      expect(allEntries.length, 25);
    });

    test('Identifies exactly 12 exact matches to NOOR Hisn al-Muslim Adhkar', () {
      final exactMatches = repository.getExactMatches();
      expect(exactMatches.length, 12);

      final exactIds = exactMatches.map((e) => e.id).toSet();
      expect(exactIds, containsAll(['5503', '5490', '6093', '5508', '10947', '65102', '10948', '10950', '5932', '6034', '6167', '6076']));

      // Verify Sayyid al-Istighfar (5503)
      final sayyid = repository.getById('5503')!;
      expect(sayyid.matchClassification, 'EXACT_MATCH');
      expect(sayyid.matchedNoorId, contains('Sayyid al-Istighfar'));
      expect(sayyid.attribution, contains('Bukhāri'));
      expect(sayyid.hadeethAr, contains('سَيِّدُ الِاسْتِغْفَارِ'));
      expect(sayyid.hadeeth, contains('O Allah, You are my Lord'));
      expect(sayyid.explanation, isNotEmpty);

      // Verify Post-Prayer Tasbeeh 33-33-33 (10948)
      final tasbeeh = repository.getById('10948')!;
      expect(tasbeeh.matchClassification, 'EXACT_MATCH');
      expect(tasbeeh.matchedNoorId, contains('Post-prayer tasbeeh 33-33-33'));
      expect(tasbeeh.attribution, contains('Muslim'));
      expect(tasbeeh.hadeethAr, contains('سَبَّحَ اللهَ فِي دُبُرِ كُلِّ صَلَاةٍ'));
    });

    test('Identifies related variants and separate items correctly', () {
      final related = repository.getRelatedVariants();
      expect(related.length, 7);

      final separate = repository.getSeparateItems();
      expect(separate.length, 6);

      // Verify separate item: "Allahumma a'inni 'ala dhikrika" (3518)
      final dhikrHelp = repository.getById('3518')!;
      expect(dhikrHelp.matchClassification, 'SEPARATE_ITEM');
      expect(dhikrHelp.attribution, contains('Abu Dāwūd'));
      expect(dhikrHelp.grade, 'Authentic');
      expect(dhikrHelp.hadeethAr, contains('اللَّهُمَّ أَعِنِّي عَلَى ذِكْرِكَ'));
    });

    test('Every entry contains complete transcript fields satisfying Condition 4', () {
      final all = repository.getAllEntries();
      for (final entry in all) {
        expect(entry.id, isNotEmpty);
        expect(entry.title, isNotEmpty);
        expect(entry.hadeeth, isNotEmpty);
        expect(entry.hadeethAr, isNotEmpty);
        expect(entry.attribution, isNotEmpty);
        expect(entry.grade, isNotEmpty);
        expect(entry.explanation, isNotEmpty);
        expect(entry.sourceUrl, 'https://hadeethenc.com/en/browse/hadith/${entry.id}');
        expect(entry.contactEmail, 'info@hadeethenc.com');
        expect(entry.version, contains('HadeethEnc'));
      }
    });

    test('Search functionality works by title, text, or ID', () {
      final searchResults = repository.search('istighfar');
      expect(searchResults, isNotEmpty);
      expect(searchResults.any((e) => e.id == '5503'), isTrue);

      final arabicSearch = repository.search('سيد الاستغفار');
      expect(arabicSearch, isNotEmpty);
      expect(arabicSearch.any((e) => e.id == '5503'), isTrue);

      final idSearch = repository.search('10947');
      expect(idSearch.length, 1);
      expect(idSearch.first.id, '10947');
    });
  });
}
