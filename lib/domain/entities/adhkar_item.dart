import 'content_provenance.dart';

/// A single dhikr/du'a. Per the approved plan, V1 Adhkar are sourced and
/// cited as individual Qur'an/Hadith references — `reference` should
/// read like 'Q2:255' or 'Bukhari 6306', never 'Hisn al-Muslim §NN',
/// until/unless a separate compilation-level permission is secured.
class AdhkarItem {
  const AdhkarItem({
    required this.contentId,
    required this.reference,
    required this.arabicText,
    required this.category,
    required this.provenance,
    this.grade,
    this.gradingScholar,
  });

  final String contentId;
  final String reference;
  final String arabicText;
  final String category; // e.g. 'morning', 'evening', 'after_prayer'
  final ContentProvenance provenance;
  final String? grade;
  final String? gradingScholar;
}
