import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/utils/quran_text_utils.dart';

void main() {
  group('QuranTextUtils - Canonical Basmala Separation & Presentation', () {
    test('Surah 1 (Al-Fatihah) Ayah 1 preserves Basmala as verse 1', () {
      const fatihah1 = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ';
      final result = QuranTextUtils.stripOpeningBasmalaIfNeeded(
        fatihah1,
        surahNumber: 1,
        ayahNumber: 1,
      );
      expect(result, fatihah1, reason: 'Al-Fatihah 1:1 IS the Basmala and must not be stripped');
    });

    test('Surah 2 (Al-Baqarah) Ayah 1 strips unnumbered opening Basmala leaving exact canonical words', () {
      const baqarah1 = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ المٓ';
      final result = QuranTextUtils.stripOpeningBasmalaIfNeeded(
        baqarah1,
        surahNumber: 2,
        ayahNumber: 1,
      );
      expect(result, 'المٓ', reason: 'Al-Baqarah 2:1 text must be strictly the ayah words without Basmala');
    });

    test('Surah 3 (Ali Imran) Ayah 1 strips unnumbered opening Basmala', () {
      const imran1 = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ المٓ';
      final result = QuranTextUtils.stripOpeningBasmalaIfNeeded(
        imran1,
        surahNumber: 3,
        ayahNumber: 1,
      );
      expect(result, 'المٓ');
    });

    test('Surah 9 (At-Tawbah) Ayah 1 preserves text and has no Basmala', () {
      const tawbah1 = 'بَرَآءَةٌ مِّنَ ٱللَّهِ وَرَسُولِهِۦٓ إِلَى ٱلَّذِينَ عَٰهَدتُّم مِّنَ ٱلۡمُشۡرِكِينَ';
      final result = QuranTextUtils.stripOpeningBasmalaIfNeeded(
        tawbah1,
        surahNumber: 9,
        ayahNumber: 1,
      );
      expect(result, tawbah1);
    });

    test('Surah 95 (At-Tin) Ayah 1 handles shaddah on Baa in Tanzil text', () {
      const tin1 = 'بِّسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ وَٱلتِّينِ وَٱلزَّيْتُونِ';
      final result = QuranTextUtils.stripOpeningBasmalaIfNeeded(
        tin1,
        surahNumber: 95,
        ayahNumber: 1,
      );
      expect(result, 'وَٱلتِّينِ وَٱلزَّيْتُونِ');
    });

    test('Surah 97 (Al-Qadr) Ayah 1 handles shaddah on Baa in Tanzil text', () {
      const qadr1 = 'بِّسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ إِنَّآ أَنزَلْنَٰهُ فِى لَيْلَةِ ٱلْقَدْرِ';
      final result = QuranTextUtils.stripOpeningBasmalaIfNeeded(
        qadr1,
        surahNumber: 97,
        ayahNumber: 1,
      );
      expect(result, 'إِنَّآ أَنزَلْنَٰهُ فِى لَيْلَةِ ٱلْقَدْرِ');
    });

    test('Surah 114 (An-Nas) Ayah 1 strips opening Basmala leaving verse', () {
      const nas1 = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ قُلْ أَعُوذُ بِرَبِّ ٱلنَّاسِ';
      final result = QuranTextUtils.stripOpeningBasmalaIfNeeded(
        nas1,
        surahNumber: 114,
        ayahNumber: 1,
      );
      expect(result, 'قُلْ أَعُوذُ بِرَبِّ ٱلنَّاسِ');
    });

    test('Ayah with ayahNumber > 1 is never modified', () {
      const baqarah255 = 'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ';
      final result = QuranTextUtils.stripOpeningBasmalaIfNeeded(
        baqarah255,
        surahNumber: 2,
        ayahNumber: 255,
      );
      expect(result, baqarah255);
    });

    test('shouldShowOpeningBasmala rules are strictly enforced', () {
      // 1. At-Tawbah never has opening Basmala
      expect(
        QuranTextUtils.shouldShowOpeningBasmala(surahNumber: 9, startAyah: 1),
        isFalse,
      );
      expect(
        QuranTextUtils.shouldShowOpeningBasmala(surahNumber: 9, startAyah: 5),
        isFalse,
      );

      // 2. Al-Fatihah 1:1 suppresses header Basmala to prevent duplicate
      expect(
        QuranTextUtils.shouldShowOpeningBasmala(surahNumber: 1, startAyah: 1),
        isFalse,
      );
      expect(
        QuranTextUtils.shouldShowOpeningBasmala(
          surahNumber: 1,
          startAyah: 1,
          ayahNumbers: [1, 2, 3],
        ),
        isFalse,
      );

      // 3. Al-Fatihah later verses (e.g. verse 2) show header Basmala
      expect(
        QuranTextUtils.shouldShowOpeningBasmala(
          surahNumber: 1,
          startAyah: 2,
          ayahNumbers: [2, 3],
        ),
        isTrue,
      );

      // 4. Other Surahs (Surah 2, 3, etc.) show opening Basmala as separate opening element
      expect(
        QuranTextUtils.shouldShowOpeningBasmala(surahNumber: 2, startAyah: 1),
        isTrue,
      );
      expect(
        QuranTextUtils.shouldShowOpeningBasmala(surahNumber: 2, startAyah: 255),
        isTrue,
      );
    });

    test('stripDecorations cleans quotes and ornate brackets without altering Quran words', () {
      expect(QuranTextUtils.stripDecorations('«الم»'), 'الم');
      expect(QuranTextUtils.stripDecorations('"الم"'), 'الم');
      expect(QuranTextUtils.stripDecorations('﴿الم﴾'), 'الم');
      expect(QuranTextUtils.stripDecorations('الم ﴿١﴾'), 'الم');
      expect(QuranTextUtils.stripDecorations('الم [1]'), 'الم');
      expect(QuranTextUtils.stripDecorations('الم (١)'), 'الم');
    });
  });
}
