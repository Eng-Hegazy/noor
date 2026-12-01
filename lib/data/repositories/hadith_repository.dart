import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/quran/quran_search_service.dart';
import 'nawawi_forty_collection.dart';

/// Item representing an authentic hadith entry from canonical collections.
class HadithItem {
  const HadithItem({
    required this.number,
    required this.titleArabic,
    required this.titleEnglish,
    required this.arabicText,
    required this.englishText,
    required this.attribution,
  });

  final int number;
  final String titleArabic;
  final String titleEnglish;
  final String arabicText;
  final String englishText;
  final String attribution;
}

/// Standalone repository for authentic canonical Hadith collections (WP-4.1).
///
/// Features:
/// - Verified collection of 20 authentic Hadiths of Imam An-Nawawi (الأربعين النووية)
///   with verified classical Arabic text and canonical citations (statutory public domain).
///   English translations are strictly withheld from active UI display until formal
///   written translation rights are archived.
/// - Segregated catalog of Hadiths marked [PENDING_SCHOLARLY_TRANSLATION_REVIEW]
///   awaiting formal translation rights/clearance before public UI distribution.
/// - Diacritic-insensitive Arabic search, title, number, and canonical citation search.
/// - Decoupled from UI layer.
class HadithRepository {
  const HadithRepository();

  /// Returns the verified active collection of authentic Hadiths (Hadiths 1–20).
  ///
  /// Classical Arabic texts and canonical citations are verified and in the public domain.
  /// English translations are withheld pending formal translation licensing.
  List<HadithItem> getAllHadiths() {
    return verifiedNawawiHadithCollection;
  }

  /// Returns the Hadiths pending formal scholarly translation review and licensing (Hadiths 21–42).
  List<HadithItem> getPendingReviewHadiths() {
    return pendingReviewNawawiHadithCollection;
  }

  /// Returns the complete 42 Hadith collection (verified + pending translation review).
  List<HadithItem> getAllFortyTwoHadiths() {
    return nawawiFortyHadithCollection;
  }

  /// Searches the active verified Hadiths across Arabic text, English translation, titles, attribution, and number.
  List<HadithItem> searchHadiths(String query) {
    return _searchInList(getAllHadiths(), query);
  }

  /// Searches all 42 Hadiths (verified and pending review).
  List<HadithItem> searchAllFortyTwoHadiths(String query) {
    return _searchInList(getAllFortyTwoHadiths(), query);
  }

  List<HadithItem> _searchInList(List<HadithItem> list, String query) {
    final clean = query.trim();
    if (clean.isEmpty) return list;

    final lowerQuery = clean.toLowerCase();
    final normalizedArabicQuery = QuranArabicNormalizer.normalize(clean);

    return list.where((h) {
      if (h.number.toString() == clean) return true;
      if (h.titleEnglish.toLowerCase().contains(lowerQuery)) return true;
      if (h.englishText.toLowerCase().contains(lowerQuery)) return true;
      if (h.attribution.toLowerCase().contains(lowerQuery)) return true;

      final normTitleAr = QuranArabicNormalizer.normalize(h.titleArabic);
      if (normTitleAr.contains(normalizedArabicQuery)) return true;

      final normTextAr = QuranArabicNormalizer.normalize(h.arabicText);
      if (normTextAr.contains(normalizedArabicQuery)) return true;

      return false;
    }).toList();
  }
}

/// Riverpod provider for [HadithRepository].
final hadithRepositoryProvider = Provider<HadithRepository>((ref) {
  return const HadithRepository();
});
