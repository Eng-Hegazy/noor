import 'package:flutter_test/flutter_test.dart';
import 'package:noor/data/services/quran_transliterator.dart';

void main() {
  group('QuranTransliterator Unit Tests', () {
    test('transliterates Al-Fatihah 1:1 (Basmala) accurately', () {
      const basmala = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ';
      final translit = QuranTransliterator.transliterate(basmala);

      expect(translit.isNotEmpty, isTrue);
      expect(translit.toLowerCase(), contains('bismi'));
      expect(translit.toLowerCase(), contains('lāh'));
      expect(translit.toLowerCase(), contains('raḥmān'));
      expect(translit.toLowerCase(), contains('raḥīm'));
    });

    test('transliterates Al-Ikhlas 112:1 accurately', () {
      const ayah = 'قُلْ هُوَ ٱللَّهُ أَحَدٌ';
      final translit = QuranTransliterator.transliterate(ayah);

      expect(translit, startsWith('Qul'));
      expect(translit.toLowerCase(), contains('huwa'));
      expect(translit.toLowerCase(), contains('allāh'));
      expect(translit.toLowerCase(), contains('aḥad'));
    });

    test('transliterates Al-Kawthar 108:1-3 accurately', () {
      const ayah1 = 'إِنَّآ أَعْطَيْنَـٰكَ ٱلْكَوْثَرَ';
      final translit1 = QuranTransliterator.transliterate(ayah1);
      expect(translit1.toLowerCase(), contains('in'));
      expect(translit1.toLowerCase(), contains('kawthar'));
    });

    test('handles empty and whitespace strings gracefully', () {
      expect(QuranTransliterator.transliterate(''), isEmpty);
      expect(QuranTransliterator.transliterate('   '), isEmpty);
    });

    test('cleans Quranic pause signs and tajweed markers', () {
      const textWithPause = 'مَآ أَنزَلْنَا عَلَيْكَ ٱلْقُرْءَانَ لِتَشْقَىٰٓ ۚ';
      final translit = QuranTransliterator.transliterate(textWithPause);
      expect(translit, isNotEmpty);
      expect(translit.contains('ۚ'), isFalse);
    });
  });
}
