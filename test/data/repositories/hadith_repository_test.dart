import 'package:flutter_test/flutter_test.dart';
import 'package:noor/data/repositories/hadith_repository.dart';

void main() {
  const repo = HadithRepository();

  group('HadithRepository & Search (WP-4.1 - Verified Hadiths & Segregated Pending Catalog)', () {
    test('returns 20 verified authentic hadiths from Imam An-Nawawi in active collection with public domain Arabic', () {
      final hadiths = repo.getAllHadiths();
      expect(hadiths.length, equals(20));

      // Verify continuous numbering 1 to 20 without gaps
      for (int i = 0; i < 20; i++) {
        expect(hadiths[i].number, equals(i + 1));
        expect(hadiths[i].titleArabic.trim(), isNotEmpty);
        expect(hadiths[i].titleEnglish.trim(), isNotEmpty);
        expect(hadiths[i].arabicText.trim(), isNotEmpty);
        // Unverified English translations are strictly withheld until licensed
        expect(
          hadiths[i].englishText,
          isEmpty,
          reason: 'Unverified English translations must not be exposed in active UI without documented rights',
        );
        expect(hadiths[i].attribution.trim(), isNotEmpty);
      }

      // Verify specific landmarks
      expect(hadiths.first.number, equals(1));
      expect(hadiths.first.titleEnglish, equals('Actions are by intentions'));

      expect(hadiths[1].number, equals(2));
      expect(hadiths[1].titleEnglish, contains('Jibril'));

      expect(hadiths.last.number, equals(20));
      expect(hadiths.last.titleArabic, contains('الحياء'));
      expect(hadiths.last.attribution, contains('Sahih al-Bukhari 3484'));
    });

    test('segregates remaining 22 hadiths under pending review awaiting translation clearance', () {
      final pending = repo.getPendingReviewHadiths();
      expect(pending.length, equals(22));
      expect(pending.first.number, equals(21));
      expect(pending.last.number, equals(42));

      // Total catalog matches complete 42 Hadiths of Imam An-Nawawi
      final allFortyTwo = repo.getAllFortyTwoHadiths();
      expect(allFortyTwo.length, equals(42));
    });

    test('searches by unvocalized Arabic keyword using normalization', () {
      // Searching "الاعمال" (without Hamza or Tashkeel) matches Hadith 1 "إنما الأعمال بالنيات"
      final hits = repo.searchHadiths('الاعمال');
      expect(hits.isNotEmpty, isTrue);
      expect(hits.any((h) => h.number == 1), isTrue);

      // Searching "جبريل" matches Hadith 2
      final jibrilHits = repo.searchHadiths('جبريل');
      expect(jibrilHits.any((h) => h.number == 2), isTrue);

      // Searching "الحياء" matches Hadith 20
      final hayaHits = repo.searchHadiths('الحياء');
      expect(hayaHits.any((h) => h.number == 20), isTrue);
    });

    test('searches by English title and canonical attribution', () {
      final intentionHits = repo.searchHadiths('intentions');
      expect(intentionHits.length, equals(1));
      expect(intentionHits.first.number, equals(1));

      final muslimHits = repo.searchHadiths('Sahih Muslim 8');
      expect(muslimHits.any((h) => h.number == 2), isTrue);
    });

    test('searches all 42 hadiths including segregated pending translation collection', () {
      final steadfastHits = repo.searchAllFortyTwoHadiths('steadfast');
      expect(steadfastHits.length, equals(1));
      expect(steadfastHits.first.number, equals(21));
    });

    test('searches by Hadith number', () {
      final numHits = repo.searchHadiths('20');
      expect(numHits.any((h) => h.number == 20), isTrue);
    });

    test('returns all 20 verified hadiths on empty query', () {
      final hits = repo.searchHadiths('   ');
      expect(hits.length, equals(20));
    });
  });
}
