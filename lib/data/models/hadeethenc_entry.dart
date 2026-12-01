/// Model representing an authentic verified Hadith translation entry
/// from HadeethEnc.com (موسوعة الأحاديث النبوية المرئية والمسموعة والمقروءة).
///
/// Preserves complete transcript information, scholarly commentary, deductions,
/// grading, and upstream provenance in compliance with HadeethEnc license conditions.
class HadeethEncEntry {
  const HadeethEncEntry({
    required this.nawawiNumber,
    required this.id,
    required this.title,
    required this.hadeethIntro,
    required this.hadeeth,
    required this.attribution,
    required this.grade,
    required this.explanation,
    required this.hints,
    required this.hadeethAr,
    required this.hadeethIntroAr,
    required this.explanationAr,
    required this.hintsAr,
    required this.attributionAr,
    required this.gradeAr,
    required this.version,
    required this.publisher,
    required this.sourceUrl,
    required this.contactEmail,
    this.matchClassification = '',
    this.matchedNoorId = '',
  });

  final int nawawiNumber;
  final String id;
  final String title;
  final String hadeethIntro;
  final String hadeeth;
  final String attribution;
  final String grade;
  final String explanation;
  final List<String> hints;
  final String hadeethAr;
  final String hadeethIntroAr;
  final String explanationAr;
  final List<String> hintsAr;
  final String attributionAr;
  final String gradeAr;
  final String version;
  final String publisher;
  final String sourceUrl;
  final String contactEmail;
  final String matchClassification;
  final String matchedNoorId;

  factory HadeethEncEntry.fromJson(Map<String, dynamic> json) {
    return HadeethEncEntry(
      nawawiNumber: (json['nawawiNumber'] ?? json['itemNumber'] ?? 0) as int,
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      hadeethIntro: json['hadeethIntro'] as String? ?? '',
      hadeeth: json['hadeeth'] as String? ?? '',
      attribution: json['attribution'] as String? ?? '',
      grade: json['grade'] as String? ?? '',
      explanation: json['explanation'] as String? ?? '',
      hints: (json['hints'] as List<dynamic>? ?? []).cast<String>(),
      hadeethAr: json['hadeethAr'] as String? ?? '',
      hadeethIntroAr: json['hadeethIntroAr'] as String? ?? '',
      explanationAr: json['explanationAr'] as String? ?? '',
      hintsAr: (json['hintsAr'] as List<dynamic>? ?? []).cast<String>(),
      attributionAr: json['attributionAr'] as String? ?? '',
      gradeAr: json['gradeAr'] as String? ?? '',
      version: json['version'] as String? ?? 'HadeethEnc-v1.0',
      publisher: json['publisher'] as String? ?? 'Rowwad Translation Center / HadeethEnc.com',
      sourceUrl: json['sourceUrl'] as String? ?? 'https://hadeethenc.com',
      contactEmail: json['contactEmail'] as String? ?? 'info@hadeethenc.com',
      matchClassification: json['matchClassification'] as String? ?? '',
      matchedNoorId: json['matchedNoorId'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nawawiNumber': nawawiNumber,
      'id': id,
      'title': title,
      'hadeethIntro': hadeethIntro,
      'hadeeth': hadeeth,
      'attribution': attribution,
      'grade': grade,
      'explanation': explanation,
      'hints': hints,
      'hadeethAr': hadeethAr,
      'hadeethIntroAr': hadeethIntroAr,
      'explanationAr': explanationAr,
      'hintsAr': hintsAr,
      'attributionAr': attributionAr,
      'gradeAr': gradeAr,
      'version': version,
      'publisher': publisher,
      'sourceUrl': sourceUrl,
      'contactEmail': contactEmail,
      'matchClassification': matchClassification,
      'matchedNoorId': matchedNoorId,
    };
  }
}
