import 'package:flutter_test/flutter_test.dart';
import 'package:noor/data/repositories/daily_sunnah_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('DailySunnahRepository', () {
    final repo = DailySunnahRepository();

    test('verifiedCollection contains authentic items with full metadata and verified translations', () {
      expect(DailySunnahRepository.verifiedCollection.length, equals(15));
      int verifiedCount = 0;

      for (final item in DailySunnahRepository.verifiedCollection) {
        expect(item.id, isNotEmpty);
        expect(item.arabicText, isNotEmpty);
        expect(item.reference, isNotEmpty);
        expect(item.collectionNameArabic, isNotEmpty);
        expect(item.grade, isNotEmpty);

        // Verified items from HadeethEnc / Rowwad Translation Center
        expect(item.englishText, isNotEmpty);
        expect(item.narratorEnglish, isNotNull);
        expect(item.benefitEnglish, isNotNull);
        expect(item.hadeethencId, isNotNull);
        expect(item.attributionLicense, contains('Rowwad Translation Center / HadeethEnc.com'));
        verifiedCount++;
      }

      expect(verifiedCount, equals(15));
    });

    test('verifies specific canonical translations from HadeethEnc', () {
      final s1 = DailySunnahRepository.verifiedCollection.firstWhere((i) => i.id == 'sunnah_1');
      expect(s1.englishText, equals('Do not belittle any good deed, even if it be meeting your brother with a cheerful face.'));
      expect(s1.hadeethencId, equals('5348'));

      final s2 = DailySunnahRepository.verifiedCollection.firstWhere((i) => i.id == 'sunnah_2');
      expect(s2.englishText, equals('None of you believes until he loves for his brother what he loves for himself.'));
      expect(s2.hadeethencId, equals('66520'));

      final s5 = DailySunnahRepository.verifiedCollection.firstWhere((i) => i.id == 'sunnah_5');
      expect(s5.englishText, equals('The best of you are those who learn the Qur’an and teach it.'));
      expect(s5.hadeethencId, equals('5913'));

      final s7 = DailySunnahRepository.verifiedCollection.firstWhere((i) => i.id == 'sunnah_7');
      expect(s7.englishText, equals('Verily, the reward of deeds depends on intentions, and each person will be rewarded according to what he intended.'));
      expect(s7.hadeethencId, equals('66511'));

      final s10 = DailySunnahRepository.verifiedCollection.firstWhere((i) => i.id == 'sunnah_10');
      expect(s10.englishText, equals('Whoever does not show mercy to people, Allah Almighty does not show mercy to him.'));
      expect(s10.hadeethencId, equals('5439'));

      final s11 = DailySunnahRepository.verifiedCollection.firstWhere((i) => i.id == 'sunnah_11');
      expect(s11.englishText, contains('Remove the burden of debt from us and relieve us of poverty.'));
      expect(s11.hadeethencId, equals('6335'));
    });

    test('getDailySunnah returns deterministic item for calendar dates', () {
      final date1 = DateTime(2026, 10, 12);
      final date2 = DateTime(2026, 10, 13);
      final date3 = DateTime(2026, 10, 12); // Same date

      final sunnah1 = repo.getDailySunnah(date1);
      final sunnah2 = repo.getDailySunnah(date2);
      final sunnah3 = repo.getDailySunnah(date3);

      expect(sunnah1.id, equals('sunnah_1'));
      expect(sunnah3.id, equals(sunnah1.id));
      expect(sunnah2.id, isNot(equals(sunnah1.id)));
    });

    test('reflection and bookmark status persist correctly', () async {
      expect(await repo.isReflectedToday(), isFalse);
      await repo.setReflectedToday(true);
      expect(await repo.isReflectedToday(), isTrue);

      expect(await repo.isBookmarked('sunnah_1'), isFalse);
      final bookmarked = await repo.toggleBookmark('sunnah_1');
      expect(bookmarked, isTrue);
      expect(await repo.isBookmarked('sunnah_1'), isTrue);

      final unbookmarked = await repo.toggleBookmark('sunnah_1');
      expect(unbookmarked, isFalse);
      expect(await repo.isBookmarked('sunnah_1'), isFalse);
    });
  });
}
