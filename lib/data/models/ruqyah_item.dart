enum RuqyahCategory {
  all,
  quran,
  sunnah,
}

/// Model representing a verified, authentic Ruqyah supplication or Quranic passage.
///
/// Fully sourced with verified attribution, licensing, and authentic compendium references.
class RuqyahItem {
  const RuqyahItem({
    required this.id,
    required this.category,
    required this.titleArabic,
    required this.titleEnglish,
    required this.arabicText,
    required this.englishTranslation,
    required this.sourceReference,
    required this.sourceAttribution,
    required this.recommendedRepetitions,
    this.surahNumber,
    this.startAyah,
    this.endAyah,
    this.audioAssetPath,
    this.reciterName,
    this.reciterNameArabic,
    this.hasAudio = false,
  });

  final String id;
  final RuqyahCategory category;
  final String titleArabic;
  final String titleEnglish;
  final String arabicText;
  final String englishTranslation;
  final String sourceReference;
  final String sourceAttribution;
  final int recommendedRepetitions;
  final int? surahNumber;
  final int? startAyah;
  final int? endAyah;
  final String? audioAssetPath;
  final String? reciterName;
  final String? reciterNameArabic;
  final bool hasAudio;
}
