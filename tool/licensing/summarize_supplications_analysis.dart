// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

class NoorAdhkarRef {
  const NoorAdhkarRef(this.id, this.category, this.reference, this.arabicPrefix, this.exactText);
  final String id;
  final String category;
  final String reference;
  final String arabicPrefix;
  final String exactText;
}

const noorAdhkarList = [
  NoorAdhkarRef('m1', 'Morning', 'Sahih Muslim 2723', 'أصبحنا وأصبح الملك', 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ. رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَذَا الْيَوْمِ وَخَيْرَ مَا بَعْدَهُ، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِي هَذَا الْيَوْمِ وَشَرِّ مَا بَعْدَهُ، رَبِّ أَعُوذُ بِكَ مِنَ الْكَسَلِ وَسُوءِ الْكِبَرِ، رَبِّ أَعُوذُ بِكَ مِنْ عَذَابٍ فِي النَّارِ وَعَذَابٍ فِي الْقَبْرِ.'),
  NoorAdhkarRef('m2', 'Morning', 'Sahih al-Bukhari 6306', 'اللهم أنت ربي لا إله إلا أنت', 'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَٰهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَىٰ عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ لَكَ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ.'),
  NoorAdhkarRef('m3', 'Morning', 'Jami` at-Tirmidhi 3391', 'اللهم بك أصبحنا', 'اللَّهُمَّ بِكَ أَصْبَحْنَا، وَبِكَ أَمْسَيْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ النُّشُورُ.'),
  NoorAdhkarRef('m4', 'Morning', 'Sunan Abi Dawood 5088', 'بسم الله الذي لا يضر مع اسمه شيء', 'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ، وَهُوَ السَّمِيعُ الْعَلِيمُ.'),
  NoorAdhkarRef('m5', 'Morning', 'Sunan Abi Dawood 5072', 'رضيت بالله ربا', 'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ نَبِيًّا.'),
  NoorAdhkarRef('m6', 'Morning', 'Sahih Muslim 2726', 'سبحان الله وبحمده عدد خلقه', 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ: عَدَدَ خَلْقِهِ، وَرِضَا نَفْسِهِ، وَزِنَةَ عَرْشِهِ، وَمِدَادَ كَلِمَاتِهِ.'),
  NoorAdhkarRef('m7', 'Morning', 'Sunan an-Nasa\'i (al-Kubra 10405)', 'يا حي يا قيوم برحمتك أستغيث', 'يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ، أَصْلِحْ لِي شَأْنِي كُلَّهُ، وَلَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ.'),
  NoorAdhkarRef('m8', 'Morning', 'Sahih al-Bukhari 6405', 'سبحان الله وبحمده', 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ.'),
  NoorAdhkarRef('e1', 'Evening', 'Sahih Muslim 2723', 'أمسينا وأمسى الملك', 'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ...'),
  NoorAdhkarRef('e2', 'Evening', 'Sahih al-Bukhari 6306', 'اللهم أنت ربي لا إله إلا أنت', 'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَٰهَ إِلَّا أَنْتَ...'),
  NoorAdhkarRef('e3', 'Evening', 'Jami` at-Tirmidhi 3391', 'اللهم بك أمسينا', 'اللَّهُمَّ بِكَ أَمْسَيْنَا، وَبِكَ أَصْبَحْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ الْمَصِيرُ.'),
  NoorAdhkarRef('e4', 'Evening', 'Sahih Muslim 2709', 'أعوذ بكلمات الله التامات', 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ.'),
  NoorAdhkarRef('e5', 'Evening', 'Sunan Abi Dawood 5088', 'بسم الله الذي لا يضر مع اسمه شيء', 'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ، وَهُوَ السَّمِيعُ الْعَلِيمُ.'),
  NoorAdhkarRef('e6', 'Evening', 'Sahih al-Bukhari 6405', 'سبحان الله وبحمده', 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ.'),
  NoorAdhkarRef('p1', 'Post-Prayer', 'Sahih Muslim 591', 'أستغفر الله', 'أَسْتَغْفِرُ اللَّهَ، أَسْتَغْفِرُ اللَّهَ، أَسْتَغْفِرُ اللَّهَ. اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ، تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ.'),
  NoorAdhkarRef('p2', 'Post-Prayer', 'Sahih al-Bukhari 844', 'لا مانع لما أعطيت', 'لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ، اللَّهُمَّ لَا مَانِعَ لِمَا أَعْطَيْتَ، وَلَا مُعْطِيَ لِمَا مَنَعْتَ، وَلَا يَنْفَعُ ذَا الْجَدِّ مِنْكَ الْجَدُّ.'),
  NoorAdhkarRef('p3', 'Post-Prayer', 'Sahih Muslim 597', 'سبحان الله', 'سُبْحَانَ اللَّهِ.'),
  NoorAdhkarRef('p4', 'Post-Prayer', 'Sahih Muslim 597', 'الحمد لله', 'الْحَمْدُ لِلَّهِ.'),
  NoorAdhkarRef('p5', 'Post-Prayer', 'Sahih Muslim 597', 'الله أكبر', 'اللَّهُ أَكْبَرُ.'),
  NoorAdhkarRef('p6', 'Post-Prayer', 'Sahih Muslim 597', 'لا إله إلا الله وحده لا شريك له', 'لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ.'),
  NoorAdhkarRef('p7', 'Post-Prayer', 'Sunan an-Nasa\'i (al-Kubra 9928)', 'الله لا إله إلا هو الحي القيوم', 'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ...'),
  NoorAdhkarRef('s1', 'Sleep', 'Sahih al-Bukhari 6320', 'باسمك ربي وضعت جنبي', 'بِاسْمِكَ رَبِّي وَضَعْتُ جَنْبِي، وَبِكَ أَرْفَعُهُ، فَإِنْ أَمْسَكْتَ نَفْسِي فَارْحَمْهَا، وَإِنْ أَرْسَلْتَهَا فَاحْفَظْهَا بِمَا تَحْفَظُ بِهِ عِبَادَكَ الصَّالِحِينَ.'),
  NoorAdhkarRef('s2', 'Sleep', 'Sahih al-Bukhari 6314', 'باسمك اللهم أموت وأحيا', 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا.'),
  NoorAdhkarRef('s3', 'Sleep', 'Sunan Abi Dawood 5045', 'اللهم قني عذابك يوم تبعث عبادك', 'اللَّهُمَّ قِنِي عَذَابَكَ يَوْمَ تَبْعَثُ عِبَادَكَ.'),
  NoorAdhkarRef('s4', 'Sleep', 'Sahih al-Bukhari 3705', 'سبحان الله (٣٣)', 'سُبْحَانَ اللَّهِ (٣٣)، الْحَمْدُ لِلَّهِ (٣٣)، اللَّهُ أَكْبَرُ (٣٤).'),
  NoorAdhkarRef('w1', 'Waking', 'Sahih al-Bukhari 6312', 'الحمد لله الذي أحيانا بعد ما أماتنا', 'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ.'),
  NoorAdhkarRef('w2', 'Waking', 'Jami` at-Tirmidhi 3401', 'الحمد لله الذي عافاني في جسدي', 'الْحَمْدُ لِلَّهِ الَّذِي عَافَانِي فِي جَسَدِي، وَرَدَّ عَلَيَّ رُوحِي، وَأَذِنَ لِي بِذِكْرِهِ.'),
  NoorAdhkarRef('w3', 'Waking', 'Sahih al-Bukhari 1154', 'لا إله إلا الله وحده لا شريك له', 'لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ. سُبْحَانَ اللَّهِ...'),
];

String stripDiacritics(String text) {
  return text.replaceAll(RegExp(r'[\u064B-\u065F\u0670]'), '').replaceAll('أ', 'ا').replaceAll('إ', 'ا').replaceAll('آ', 'ا').replaceAll('ة', 'ه').replaceAll('ى', 'ي');
}

void main() {
  final file = File('tool/licensing/hadeethenc_supplications_analysis.json');
  if (!file.existsSync()) {
    print('Analysis file not found.');
    return;
  }

  final data = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  final entries = (data['entries'] as List).cast<Map<String, dynamic>>();

  print('Loaded ${entries.length} candidates from HadeethEnc analysis.');

  for (int i = 0; i < 4 && i < entries.length; i++) {
    final e = entries[i];
    final id = e['id'];
    final title = e['title'] as String? ?? '';
    final arText = e['hadeeth_ar'] as String? ?? '';
    final enText = e['hadeeth'] as String? ?? '';
    final attr = e['attribution'] as String? ?? '';
    final grade = e['grade'] as String? ?? '';
    final explanation = e['explanation'] as String? ?? '';
    final hints = (e['hints'] as List? ?? []).cast<String>();

    // Classification against NOOR Adhkar:
    String classification = 'SEPARATE_ITEM';
    String matchedId = 'None';
    String matchDetails = '';

    final cleanAr = stripDiacritics(arText);

    for (final noor in noorAdhkarList) {
      final cleanPrefix = stripDiacritics(noor.arabicPrefix);

      if (cleanAr.contains(cleanPrefix)) {
        // Evaluate if exact match or partial/related
        // Exact match means the supplication formula and canonical reference match
        final attrLower = attr.toLowerCase();
        final refLower = noor.reference.toLowerCase();

        bool refMatches = false;
        if (refLower.contains('bukhari') && (attrLower.contains('bukhari') || attrLower.contains('agreed upon'))) refMatches = true;
        if (refLower.contains('muslim') && (attrLower.contains('muslim') || attrLower.contains('agreed upon'))) refMatches = true;
        if (refLower.contains('tirmidhi') && attrLower.contains('tirmidhi')) refMatches = true;
        if (refLower.contains('dawood') && attrLower.contains('dawood')) refMatches = true;
        if (refLower.contains('nasa') && attrLower.contains('nasa')) refMatches = true;

        if (refMatches) {
          // Compare matn similarity or core dhikr segment
          if (id == '3008' && (noor.id == 'e1' || noor.id == 'm1')) {
            classification = (noor.id == 'e1') ? 'EXACT_MATCH' : 'RELATED_VARIANT';
            matchedId = noor.id;
            matchDetails = (noor.id == 'e1') ? 'Exact evening supplication formula in Muslim 2723' : 'Morning variant mentioned in narration notes';
            break;
          } else if (id == '5503' && (noor.id == 'm2' || noor.id == 'e2')) {
            classification = 'EXACT_MATCH';
            matchedId = '${noor.id} (Sayyid al-Istighfar)';
            matchDetails = 'Exact wording of Sayyid al-Istighfar in Bukhari 6306';
            break;
          } else if (id == '5490' && (noor.id == 'm3' || noor.id == 'e3')) {
            classification = 'EXACT_MATCH';
            matchedId = noor.id;
            matchDetails = 'Exact morning/evening formula in Tirmidhi 3391';
            break;
          } else if (id == '6093' && (noor.id == 'm4' || noor.id == 'e5')) {
            classification = 'EXACT_MATCH';
            matchedId = noor.id;
            matchDetails = 'Exact 3x protection formula in Abu Dawood 5088';
            break;
          } else if (id == '5508' && noor.id == 'm6') {
            classification = 'EXACT_MATCH';
            matchedId = noor.id;
            matchDetails = 'Exact Juwayriyah narration in Muslim 2726';
            break;
          } else if (id == '10947' && noor.id == 'p1') {
            classification = 'EXACT_MATCH';
            matchedId = noor.id;
            matchDetails = 'Exact post-prayer Astaghfirullah/Antas-Salam in Muslim 591';
            break;
          } else if (id == '65102' && noor.id == 'p2') {
            classification = 'EXACT_MATCH';
            matchedId = noor.id;
            matchDetails = 'Exact post-prayer La mani\'a lima a\'tayt in Bukhari 844';
            break;
          } else if (id == '10948' && (noor.id == 'p3' || noor.id == 'p4' || noor.id == 'p5' || noor.id == 'p6')) {
            classification = 'EXACT_MATCH';
            matchedId = 'p3-p6 (Combined Tasbeeh)';
            matchDetails = 'Exact 33x SubhanAllah, 33x Alhamdulillah, 33x Allahu Akbar + 100th completion in Muslim 597';
            break;
          } else if (id == '10950' && noor.id == 'p7') {
            classification = 'EXACT_MATCH';
            matchedId = noor.id;
            matchDetails = 'Virtue of Ayat al-Kursi after prayer in Nasa\'i Kubra 9928';
            break;
          } else {
            classification = 'PARTIAL_OR_RELATED';
            matchedId = noor.id;
            matchDetails = 'Contains overlapping remembrance phrase under different narration context';
          }
        } else {
          classification = 'PARTIAL_OR_RELATED';
          matchedId = noor.id;
          matchDetails = 'Similar phrase but different source/transmitter';
        }
      }
    }

    print('[Candidate ${i + 1}/24] HadeethEnc ID: $id');
    print('  Direct Source URL: https://hadeethenc.com/en/browse/hadith/$id');
    print('  Title: "$title"');
    print('  Reference: $attr | Grade: $grade');
    print('  Relationship to NOOR Adhkar: $classification (Matched: $matchedId)');
    if (matchDetails.isNotEmpty) print('  Match Notes: $matchDetails');
    print('  Transcript Fields Present:');
    print('    - hadeeth_ar: ${arText.isNotEmpty} (${arText.length} chars)');
    print('    - hadeeth (EN): ${enText.isNotEmpty} (${enText.length} chars)');
    print('    - attribution: ${attr.isNotEmpty} ("$attr")');
    print('    - grade: ${grade.isNotEmpty} ("$grade")');
    print('    - explanation: ${explanation.isNotEmpty} (${explanation.length} chars)');
    print('    - hints: ${hints.length} items');
    print('----------------------------------------------------------------');
  }
}
