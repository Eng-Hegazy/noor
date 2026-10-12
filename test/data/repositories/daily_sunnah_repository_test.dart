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

    test('verifiedCollection contains authentic items with full metadata', () {
      expect(DailySunnahRepository.verifiedCollection.length, greaterThanOrEqualTo(15));
      for (final item in DailySunnahRepository.verifiedCollection) {
        expect(item.id, isNotEmpty);
        expect(item.arabicText, isNotEmpty);
        expect(item.englishText, isNotEmpty);
        expect(item.reference, isNotEmpty);
        expect(item.collectionNameArabic, isNotEmpty);
        expect(item.grade, isNotEmpty);
      }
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
