/// The shape every source-specific importer must produce before a
/// record is eligible for the validation stages. Mirrors the
/// content_source / religious_content columns directly so there's no
/// silent field-mapping drift between the pipeline and the schema.
class ImportRecord {
  const ImportRecord({
    required this.contentId,
    required this.type,
    required this.reference,
    required this.sourceName,
    required this.sourceUrl,
    required this.license,
    required this.attributionText,
    required this.licenseDocUrl,
    required this.contentVersion,
    this.arabicText,
    this.grade,
    this.gradingScholar,
  });

  final String contentId;
  final String type; // quran_ayah | hadith | adhkar | tafsir
  final String reference;
  final String? arabicText;
  final String sourceName;
  final String sourceUrl;
  final String license;
  final String attributionText;
  final String licenseDocUrl;
  final String contentVersion;
  final String? grade;
  final String? gradingScholar;
}
