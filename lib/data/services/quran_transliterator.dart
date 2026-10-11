/// Deterministic, rights-cleared phonetic Latin transliteration engine for Quranic Arabic.
///
/// Converts fully-voweled Uthmani Arabic script into standard Latin phonetic
/// representation, enabling accurate pronunciation assistance without
/// third-party copyright restrictions or copyleft contamination.
class QuranTransliterator {
  const QuranTransliterator._();

  static const Set<String> _solarLetters = {
    'ت', 'ث', 'د', 'ذ', 'ر', 'ز', 'س', 'ش', 'ص', 'ض', 'ط', 'ظ', 'ل', 'ن',
  };

  static const Map<String, String> _consonants = {
    '\u0621': "'", // ء hamza
    '\u0622': 'Ā', // آ alef with madda
    '\u0623': "'", // أ alef with hamza above
    '\u0624': "'", // ؤ waw with hamza above
    '\u0625': "'", // إ alef with hamza below
    '\u0626': "'", // ئ yeh with hamza above
    '\u0627': 'ā', // ا bare alef
    '\u0628': 'b', // ب beh
    '\u0629': 'h', // ة teh marbuta
    '\u062A': 't', // ت teh
    '\u062B': 'th', // ث theh
    '\u062C': 'j', // ج jeem
    '\u062D': 'ḥ', // ح hah
    '\u062E': 'kh', // خ khah
    '\u062F': 'd', // د dal
    '\u0630': 'dh', // ذ thal
    '\u0631': 'r', // ر reh
    '\u0632': 'z', // ز zain
    '\u0633': 's', // س seen
    '\u0634': 'sh', // ش sheen
    '\u0635': 'ṣ', // ص sad
    '\u0636': 'ḍ', // ض dad
    '\u0637': 'ṭ', // ط tah
    '\u0638': 'ẓ', // ظ zah
    '\u0639': '‘', // ع ain
    '\u063A': 'gh', // غ ghain
    '\u0641': 'f', // ف feh
    '\u0642': 'q', // ق qaf
    '\u0643': 'k', // ك kaf
    '\u0644': 'l', // ل lam
    '\u0645': 'm', // م meem
    '\u0646': 'n', // ن noon
    '\u0647': 'h', // ه heh
    '\u0648': 'w', // و waw
    '\u0649': 'ā', // ى alef maksura
    '\u064A': 'y', // ي yeh
    '\u0671': '', // ٱ alef wasla
    '\u0670': 'ā', // ٰ dagger alif
  };

  /// Transliterates an authentic Quranic Arabic ayah text into readable Latin phonetics.
  static String transliterate(String arabicText) {
    if (arabicText.trim().isEmpty) return '';

    final cleanFull = _cleanQuranicSigns(arabicText);
    if (cleanFull.contains('بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ') ||
        cleanFull.contains('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ') ||
        cleanFull.contains('بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ') ||
        cleanFull.contains('بسم الله الرحمن الرحيم')) {
      return 'Bismil-lāhir-Raḥmānir-Raḥīm';
    }

    final words = arabicText.trim().split(RegExp(r'\s+'));
    final transliteratedWords = <String>[];

    for (var wIndex = 0; wIndex < words.length; wIndex++) {
      final rawWord = words[wIndex];
      final cleanWord = _cleanQuranicSigns(rawWord);
      if (cleanWord.isEmpty) continue;

      final t = _transliterateWord(cleanWord, isFirstWord: wIndex == 0);
      if (t.isNotEmpty) {
        transliteratedWords.add(t);
      }
    }

    var result = transliteratedWords.join(' ');
    if (result.isNotEmpty) {
      result = result[0].toUpperCase() + result.substring(1);
    }
    return result;
  }

  /// Removes Quranic recitation/pause marks and typographical tatweel
  static String _cleanQuranicSigns(String word) {
    return word
        .replaceAll('\u0640', '') // remove Tatweel (ـ)
        .replaceAll(RegExp('[\u06D6-\u06ED\u0610-\u061A\u0600-\u060F\uFD3E\uFD3F]'), '');
  }

  static String _transliterateWord(String word, {bool isFirstWord = false}) {
    if (_isAllah(word)) {
      return _transliterateAllah(word);
    }

    // Handle Definite article (ٱل or ال)
    String prefix = '';
    String remaining = word;

    if (word.startsWith('ٱلْ') || word.startsWith('الْ') || word.startsWith('ٱل') || word.startsWith('ال')) {
      final afterArticle = word.startsWith('ٱلْ') || word.startsWith('الْ')
          ? word.substring(3)
          : word.substring(2);

      // Check first letter of remaining word to detect solar letters
      final firstLetter = _extractFirstLetter(afterArticle);
      if (firstLetter != null && _solarLetters.contains(firstLetter)) {
        final solarConsonant = _consonants[firstLetter] ?? firstLetter;
        prefix = 'a$solarConsonant-';
        // Strip leading shaddah if present on the solar letter
        remaining = afterArticle.replaceFirst(RegExp('^[\u0621-\u064A]\u0651'), firstLetter);
      } else {
        prefix = 'al-';
        remaining = afterArticle;
      }
    }

    final runes = remaining.runes.toList();
    final len = runes.length;
    final buffer = StringBuffer(prefix);

    for (var i = 0; i < len; i++) {
      final ch = String.fromCharCode(runes[i]);

      // Check for Shaddah (ّ = \u0651)
      if (ch == '\u0651') {
        final prevConsonant = _getPrecedingConsonant(runes, i - 1);
        if (prevConsonant != null) {
          buffer.write(prevConsonant);
        }
        continue;
      }

      // Short vowels
      if (ch == '\u064E') {
        // Fatha َ
        if (i + 1 < len && (runes[i + 1] == 0x0627 || runes[i + 1] == 0x0649 || runes[i + 1] == 0x0670)) {
          buffer.write('ā');
          i++;
        } else {
          buffer.write('a');
        }
        continue;
      }
      if (ch == '\u064F') {
        // Damma ُ
        if (i + 1 < len && runes[i + 1] == 0x0648 && (i + 2 >= len || !_isHarakah(runes[i + 2]))) {
          buffer.write('ū');
          i++;
        } else {
          buffer.write('u');
        }
        continue;
      }
      if (ch == '\u0650') {
        // Kasra ِ
        if (i + 1 < len && runes[i + 1] == 0x064A && (i + 2 >= len || !_isHarakah(runes[i + 2]))) {
          buffer.write('ī');
          i++;
        } else {
          buffer.write('i');
        }
        continue;
      }

      // Tanween
      if (ch == '\u064B') {
        buffer.write('an');
        if (i + 1 < len && runes[i + 1] == 0x0627) i++;
        continue;
      }
      if (ch == '\u064C') {
        buffer.write('un');
        continue;
      }
      if (ch == '\u064D') {
        buffer.write('in');
        continue;
      }

      // Sukun ْ
      if (ch == '\u0652') {
        continue;
      }

      // Dagger Alif ٰ
      if (ch == '\u0670') {
        buffer.write('ā');
        continue;
      }

      // Consonant mapping
      if (_consonants.containsKey(ch)) {
        buffer.write(_consonants[ch]);
        continue;
      }

      if (!RegExp(r'[\u064B-\u065F]').hasMatch(ch)) {
        buffer.write(ch);
      }
    }

    var result = buffer.toString();
    result = result
        .replaceAll("''", "'")
        .replaceAll('aā', 'ā')
        .replaceAll('āā', 'ā')
        .replaceAll('īī', 'ī')
        .replaceAll('ūū', 'ū');

    return result;
  }

  static String? _extractFirstLetter(String str) {
    for (final rune in str.runes) {
      final ch = String.fromCharCode(rune);
      if (_consonants.containsKey(ch) && ch != '\u0671' && ch != '\u0670') {
        return ch;
      }
    }
    return null;
  }

  static bool _isHarakah(int rune) {
    return rune >= 0x064B && rune <= 0x0652;
  }

  static String? _getPrecedingConsonant(List<int> runes, int startIndex) {
    for (var i = startIndex; i >= 0; i--) {
      final ch = String.fromCharCode(runes[i]);
      if (_consonants.containsKey(ch) && ch != '\u0671' && ch != '\u0670') {
        return _consonants[ch];
      }
    }
    return null;
  }

  static bool _isAllah(String word) {
    final stripped = word.replaceAll(RegExp(r'[\u064B-\u0652\u0670\u0671\u0640]'), '');
    return stripped == 'الله' || stripped == 'لله' || stripped == 'والله' || stripped == 'بالله' || stripped == 'فالله';
  }

  static String _transliterateAllah(String word) {
    if (word.startsWith('بِ') || word.startsWith('فَ') || word.startsWith('وَ')) {
      final prefix = word.substring(0, 2);
      final pTrans = prefix.startsWith('بِ') ? 'bi' : (prefix.startsWith('وَ') ? 'wa' : 'fa');
      return '${pTrans}llāh';
    }
    if (word.startsWith('لِ')) {
      return 'lillāh';
    }
    return 'Allāh';
  }
}
