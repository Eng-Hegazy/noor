import 'content_provenance.dart';

/// A single Qur'an ayah with its structural position. Immutable —
/// there is no setter anywhere on this class, matching the rule that
/// Arabic Qur'an text is never modified after import.
class Ayah {
  const Ayah({
    required this.contentId,
    required this.surahNumber,
    required this.ayahNumberInSurah,
    required this.arabicText,
    required this.provenance,
  });

  final String contentId;
  final int surahNumber;
  final int ayahNumberInSurah;
  final String arabicText;
  final ContentProvenance provenance;
}
