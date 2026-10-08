/// A translation of a piece of religious content, always kept separate
/// from the Arabic source it translates — see ContentProvenance.
class TranslationText {
  const TranslationText({
    required this.contentId,
    required this.languageCode,
    required this.translator,
    required this.text,
    required this.sourceName,
    required this.translationVersion,
  });

  final String contentId;
  final String languageCode;
  final String translator;
  final String text;
  final String sourceName;
  final String translationVersion;
}
