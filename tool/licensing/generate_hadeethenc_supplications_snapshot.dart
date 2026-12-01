// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

void main() {
  final analysisFile = File('tool/licensing/hadeethenc_supplications_analysis.json');
  if (!analysisFile.existsSync()) {
    print('Error: Analysis file not found.');
    exit(1);
  }

  final data = jsonDecode(analysisFile.readAsStringSync()) as Map<String, dynamic>;
  final rawEntries = (data['entries'] as List).cast<Map<String, dynamic>>();

  // Target supplication IDs (curated authentic supplications and dhikr)
  final targetIds = {
    '3008', '3518', '3567', '5475', '5477', '5490', '5503', '5507',
    '5508', '6082', '6093', '6112', '6203', '6211', '6259', '6274',
    '10947', '10948', '10950', '65102', '65906',
  };

  final filtered = rawEntries.where((e) => targetIds.contains(e['id'])).toList();
  filtered.sort((a, b) => int.parse(a['id'] as String).compareTo(int.parse(b['id'] as String)));

  print('Selected ${filtered.length} authentic supplication entries.');

  final snapshotEntries = <Map<String, dynamic>>[];

  for (int i = 0; i < filtered.length; i++) {
    final e = filtered[i];
    final id = e['id'] as String;
    final title = e['title'] as String? ?? '';
    final hadeeth = e['hadeeth'] as String? ?? '';
    final attribution = e['attribution'] as String? ?? '';
    final grade = e['grade'] as String? ?? '';
    final explanation = e['explanation'] as String? ?? '';
    final hints = (e['hints'] as List? ?? []).cast<String>();

    final hadeethAr = e['hadeeth_ar'] as String? ?? '';
    final explanationAr = e['explanation_ar'] as String? ?? '';
    final hintsAr = (e['hints_ar'] as List? ?? []).cast<String>();
    final attributionAr = e['attribution_ar'] as String? ?? '';
    final gradeAr = e['grade_ar'] as String? ?? '';

    // Match classification against NOOR 28 Hisn al-Muslim Adhkar
    String matchType;
    String matchedNoorId;
    if (id == '5503') {
      matchType = 'EXACT_MATCH';
      matchedNoorId = 'm2, e2 (Sayyid al-Istighfar)';
    } else if (id == '5490') {
      matchType = 'EXACT_MATCH';
      matchedNoorId = 'm3, e3 (Allahumma bika asbahna/amsayna)';
    } else if (id == '6093') {
      matchType = 'EXACT_MATCH';
      matchedNoorId = 'm4, e5 (Bismillahil-ladhi la yadurru)';
    } else if (id == '5508') {
      matchType = 'EXACT_MATCH';
      matchedNoorId = 'm6 (Juwayriyah 4 phrases 3 times)';
    } else if (id == '10947') {
      matchType = 'EXACT_MATCH';
      matchedNoorId = 'p1 (Astaghfirullah 3x & Antas-Salam)';
    } else if (id == '65102') {
      matchType = 'EXACT_MATCH';
      matchedNoorId = 'p2 (La mani\'a lima a\'tayt)';
    } else if (id == '10948') {
      matchType = 'EXACT_MATCH';
      matchedNoorId = 'p3, p4, p5, p6 (Post-prayer tasbeeh 33-33-33 + 100th completion)';
    } else if (id == '10950') {
      matchType = 'EXACT_MATCH';
      matchedNoorId = 'p7 (Ayat al-Kursi post-prayer virtue)';
    } else if (id == '3008') {
      matchType = 'RELATED_VARIANT';
      matchedNoorId = 'e1, m1 (Evening primary wording, morning note)';
    } else if (id == '65906') {
      matchType = 'PARTIAL_OR_RELATED';
      matchedNoorId = 'm5 (Raditu billahi rabba virtue narration)';
    } else if (id == '5475' || id == '5477' || id == '5507' || id == '6203' || id == '6211') {
      matchType = 'PARTIAL_OR_RELATED';
      matchedNoorId = 'Related remembrance virtue or phrasing';
    } else {
      matchType = 'SEPARATE_ITEM';
      matchedNoorId = 'Separate HadeethEnc supplication';
    }

    snapshotEntries.add({
      'itemNumber': i + 1,
      'nawawiNumber': i + 1, // Compatible with HadeethEncEntry model
      'id': id,
      'title': title,
      'hadeethIntro': '',
      'hadeeth': hadeeth,
      'attribution': attribution,
      'grade': grade,
      'explanation': explanation,
      'hints': hints,
      'hadeethAr': hadeethAr,
      'hadeethIntroAr': '',
      'explanationAr': explanationAr,
      'hintsAr': hintsAr,
      'attributionAr': attributionAr,
      'gradeAr': gradeAr,
      'version': 'HadeethEnc-v1.0.0',
      'publisher': 'Rowwad Translation Center / HadeethEnc.com',
      'sourceUrl': 'https://hadeethenc.com/en/browse/hadith/$id',
      'contactEmail': 'info@hadeethenc.com',
      'matchClassification': matchType,
      'matchedNoorId': matchedNoorId,
    });
  }

  final snapshotJson = {
    'collection': 'HadeethEnc Verified Prophetic Supplications',
    'collectionAr': 'أدعية وأذكار نبوية موثقة من موسوعة الأحاديث النبوية',
    'publisher': 'Rowwad Translation Center (مركز رواد الترجمة) / HadeethEnc.com',
    'source': 'HadeethEnc.com (موسوعة الأحاديث النبوية)',
    'snapshotVersion': '1.0.0',
    'snapshotDate': '2026-10-17',
    'lastUpstreamCheckDate': '2026-10-17',
    'officialContact': 'info@hadeethenc.com',
    'officialWebsite': 'https://hadeethenc.com/en/',
    'licenseTermsUrl': 'https://hadeethenc.com/en/page/3',
    'licenseConditions': [
      '1. No modification, addition, or deletion of the content.',
      '2. Clearly refer to the publisher (Rowwad Translation Center) and source (HadeethEnc.com).',
      '3. Mention the specific version number (v1.0.0) upon republication.',
      '4. Keep the transcript information intact inside the document / full detail sheet.',
      '5. Notify source (info@hadeethenc.com) of notes.',
      '6. Update translation according to latest version.',
      '7. Strictly no inappropriate advertisements.',
    ],
    'clarificationNote': 'Interpretation of Condition 4 ("inside the document") in a mobile application context: NOOR provides the verbatim translation preview in collection cards and provides the 100% complete, unedited transcript, commentary, grade, takhrij, and deduced hints inside HadeethEncDetailSheet. Formal clarification inquiry logged with info@hadeethenc.com.',
    'totalEntries': snapshotEntries.length,
    'entries': snapshotEntries,
  };

  final outFile = File('assets/database/hadeethenc_supplications_snapshot.json');
  outFile.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(snapshotJson));
  print('Successfully wrote snapshot to ${outFile.path} (${outFile.lengthSync()} bytes).');
}
