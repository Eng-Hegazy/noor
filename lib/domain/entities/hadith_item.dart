import 'content_provenance.dart';

/// A single hadith. `grade`/`gradingScholar` are nullable together —
/// never defaulted to "sahih" or any other grade when the import
/// pipeline didn't supply one; an ungraded hadith stays visibly
/// ungraded in the UI rather than silently implying authenticity.
class HadithItem {
  const HadithItem({
    required this.contentId,
    required this.reference,
    required this.arabicText,
    required this.provenance,
    this.grade,
    this.gradingScholar,
  });

  final String contentId;
  final String reference; // e.g. 'Bukhari 1:1:1'
  final String arabicText;
  final ContentProvenance provenance;
  final String? grade;
  final String? gradingScholar;
}
