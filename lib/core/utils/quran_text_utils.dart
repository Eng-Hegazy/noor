/// Utilities for canonical Quranic Arabic text presentation, Basmala separation,
/// and decoration normalization in NOOR.
class QuranTextUtils {
  const QuranTextUtils._();

  /// Regex that identifies the unnumbered opening Basmala in all 112 non-Fatihah/Tawbah surahs
  /// in Tanzil Uthmani text.
  /// Handles all diacritic marks, alef wasla, dagger alif, and shaddah variations (e.g. Surahs 95 and 97).
  static final RegExp basmalaPattern = RegExp(
    r'^\s*ب[\u0650\u0651]*س[\u0652]*م[\u0650]*\s+[\u0671\u0627]للَّ?ٰ?هِ\s+[\u0671\u0627]لرَّ?حْمَ[ٰـ]?نِ\s+[\u0671\u0627]لرَّ?حِيمِ\s*',
    unicode: true,
  );

  /// Strips the unnumbered opening Basmala from the beginning of Ayah 1
  /// for Surahs 2-8 and 10-114 where the Basmala is an opening phrase and not a numbered verse.
  ///
  /// - For Al-Fatihah (Surah 1), the Basmala IS Verse 1, so it is strictly preserved.
  /// - For At-Tawbah (Surah 9), there is no Basmala.
  /// - For any ayahNumber > 1, the text is preserved untouched.
  static String stripOpeningBasmalaIfNeeded(String text, {required int surahNumber, required int ayahNumber}) {
    if (surahNumber == 1 || surahNumber == 9 || ayahNumber != 1) {
      return text;
    }
    final trimmed = text.trim();
    final match = basmalaPattern.firstMatch(trimmed);
    if (match != null) {
      final remainder = trimmed.substring(match.end).trim();
      if (remainder.isNotEmpty) {
        return remainder;
      }
    }
    // Fallback: if Tanzil text contains ٱلرَّحِيمِ within the first 45 characters
    if (trimmed.length > 35 && trimmed.contains('ٱلرَّحِيمِ')) {
      final idx = trimmed.indexOf('ٱلرَّحِيمِ');
      if (idx >= 0 && idx < 45) {
        final remainder = trimmed.substring(idx + 'ٱلرَّحِيمِ'.length).trim();
        if (remainder.isNotEmpty) {
          return remainder;
        }
      }
    }
    return text;
  }

  /// Determines whether an opening Basmala header should be displayed for a given Quran card.
  ///
  /// - For At-Tawbah (Surah 9): Never display an opening Basmala.
  /// - For Al-Fatihah (Surah 1): If the card contains or begins with Verse 1,
  ///   suppress the header Basmala to prevent duplicate display, because Verse 1 itself IS the Basmala.
  /// - For all other Surahs: The opening Basmala is presented as a separate opening element.
  static bool shouldShowOpeningBasmala({
    required int surahNumber,
    required int startAyah,
    List<int>? ayahNumbers,
  }) {
    if (surahNumber == 9) return false;
    if (surahNumber == 1) {
      if (startAyah == 1 || (ayahNumbers != null && ayahNumbers.contains(1))) {
        return false;
      }
    }
    return true;
  }

  /// Strips extraneous outer quotation marks, brackets, or trailing verse numbers.
  /// Preserves authentic Quran words and diacritics verbatim.
  static String stripDecorations(String text) {
    var s = text.trim();
    // Strip outer guillemets « ... »
    if (s.startsWith('«') && s.endsWith('»')) {
      s = s.substring(1, s.length - 1).trim();
    }
    // Strip outer ASCII double quotes " ... "
    if (s.startsWith('"') && s.endsWith('"')) {
      s = s.substring(1, s.length - 1).trim();
    }
    // Strip outer ornate brackets ﴿ ... ﴾
    if (s.startsWith('﴿') && s.endsWith('﴾')) {
      s = s.substring(1, s.length - 1).trim();
    }
    // Strip trailing ornate brackets \uFD3E...\uFD3F or ﴿...﴾ or (١) containing numbers
    final trailingPattern = RegExp(r'\s*[\uFD3E\uFD3F\(\[﴿][\s\d٠-٩]+[\uFD3E\uFD3F\)\]﴾]\s*$');
    s = s.replaceAll(trailingPattern, '').trim();
    return s;
  }
}
