// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

class NoorAdhkarRef {
  const NoorAdhkarRef(this.id, this.category, this.reference, this.arabicPrefix);
  final String id;
  final String category;
  final String reference;
  final String arabicPrefix;
}

const noorAdhkarList = [
  NoorAdhkarRef('m1', 'Morning', 'Sahih Muslim 2723', 'أصبحنا وأصبح الملك'),
  NoorAdhkarRef('m2', 'Morning', 'Sahih al-Bukhari 6306', 'اللهم أنت ربي لا إله إلا أنت'),
  NoorAdhkarRef('m3', 'Morning', 'Jami` at-Tirmidhi 3391', 'اللهم بك أصبحنا'),
  NoorAdhkarRef('m4', 'Morning', 'Sunan Abi Dawood 5088', 'بسم الله الذي لا يضر مع اسمه شيء'),
  NoorAdhkarRef('m5', 'Morning', 'Sunan Abi Dawood 5072', 'رضيت بالله ربا'),
  NoorAdhkarRef('m6', 'Morning', 'Sahih Muslim 2726', 'سبحان الله وبحمده عدد خلقه'),
  NoorAdhkarRef('m7', 'Morning', 'Sunan an-Nasa\'i (al-Kubra 10405)', 'يا حي يا قيوم برحمتك أستغيث'),
  NoorAdhkarRef('m8', 'Morning', 'Sahih al-Bukhari 6405', 'سبحان الله وبحمده'),
  NoorAdhkarRef('e1', 'Evening', 'Sahih Muslim 2723', 'أمسينا وأمسى الملك'),
  NoorAdhkarRef('e2', 'Evening', 'Sahih al-Bukhari 6306', 'اللهم أنت ربي لا إله إلا أنت'),
  NoorAdhkarRef('e3', 'Evening', 'Jami` at-Tirmidhi 3391', 'اللهم بك أمسينا'),
  NoorAdhkarRef('e4', 'Evening', 'Sahih Muslim 2709', 'أعوذ بكلمات الله التامات'),
  NoorAdhkarRef('e5', 'Evening', 'Sunan Abi Dawood 5088', 'بسم الله الذي لا يضر مع اسمه شيء'),
  NoorAdhkarRef('e6', 'Evening', 'Sahih al-Bukhari 6405', 'سبحان الله وبحمده'),
  NoorAdhkarRef('p1', 'Post-Prayer', 'Sahih Muslim 591', 'أستغفر الله'),
  NoorAdhkarRef('p2', 'Post-Prayer', 'Sahih al-Bukhari 844', 'لا مانع لما أعطيت'),
  NoorAdhkarRef('p3', 'Post-Prayer', 'Sahih Muslim 597', 'سبحان الله'),
  NoorAdhkarRef('p4', 'Post-Prayer', 'Sahih Muslim 597', 'الحمد لله'),
  NoorAdhkarRef('p5', 'Post-Prayer', 'Sahih Muslim 597', 'الله أكبر'),
  NoorAdhkarRef('p6', 'Post-Prayer', 'Sahih Muslim 597', 'لا إله إلا الله وحده لا شريك له'),
  NoorAdhkarRef('p7', 'Post-Prayer', 'Sunan an-Nasa\'i (al-Kubra 9928)', 'الله لا إله إلا هو الحي القيوم'),
  NoorAdhkarRef('s1', 'Sleep', 'Sahih al-Bukhari 6320', 'باسمك ربي وضعت جنبي'),
  NoorAdhkarRef('s2', 'Sleep', 'Sahih al-Bukhari 6314', 'باسمك اللهم أموت وأحيا'),
  NoorAdhkarRef('s3', 'Sleep', 'Sunan Abi Dawood 5045', 'اللهم قني عذابك يوم تبعث عبادك'),
  NoorAdhkarRef('s4', 'Sleep', 'Sahih al-Bukhari 3705', 'سبحان الله (٣٣)'),
  NoorAdhkarRef('w1', 'Waking', 'Sahih al-Bukhari 6312', 'الحمد لله الذي أحيانا بعد ما أماتنا'),
  NoorAdhkarRef('w2', 'Waking', 'Jami` at-Tirmidhi 3401', 'الحمد لله الذي عافاني في جسدي'),
  NoorAdhkarRef('w3', 'Waking', 'Sahih al-Bukhari 1154', 'لا إله إلا الله وحده لا شريك له'),
];

void main() async {
  print('================================================================');
  print('HadeethEnc Supplications Fetcher & Exact Matcher');
  print('================================================================');

  final client = HttpClient()..badCertificateCallback = (c, h, p) => true;

  // Key supplication IDs across categories 301, 302, 465, 308, 313:
  final candidateIds = [
    // Cat 301: Morning & Evening
    5490, 5503, 6093, 3008, 5508, 6082, 6274,
    // Cat 302: Timeless Dhikr
    3567, 5475, 5507, 6211, 5477, 65906, 6405,
    // Cat 465: Prayer & Post-Prayer
    10947, 65102, 10948, 6259, 10950, 3518, 6203,
    // Cat 308: Special Occasions & Sleep/Waking
    6112, 6113, 6114, 6115, 6117, 5556, 5504,
  ];

  final uniqueIds = candidateIds.toSet().toList()..sort();
  print('Fetching full details for ${uniqueIds.length} candidate supplications...');

  final fetchedEntries = <Map<String, dynamic>>[];

  for (final id in uniqueIds) {
    try {
      final req = await client.getUrl(Uri.parse('https://hadeethenc.com/api/v1/hadeeths/one/?language=en&id=$id'));
      final res = await req.close();
      if (res.statusCode == 200) {
        final body = await res.transform(utf8.decoder).join();
        final item = jsonDecode(body) as Map<String, dynamic>;
        fetchedEntries.add(item);
        print('  Fetched [$id]: "${item['title']}"');
      } else {
        print('  Failed [$id]: HTTP ${res.statusCode}');
      }
    } catch (e) {
      print('  Error [$id]: $e');
    }
  }

  print('\nAnalyzing Matches against NOOR 28 Adhkar:');
  print('----------------------------------------------------------------');

  for (final item in fetchedEntries) {
    final id = item['id'];
    final title = item['title'] as String? ?? '';
    final arText = item['hadeeth_ar'] as String? ?? '';
    final enText = item['hadeeth'] as String? ?? '';
    final attr = item['attribution'] as String? ?? '';
    final grade = item['grade'] as String? ?? '';
    final explanation = item['explanation'] as String? ?? '';
    final hints = (item['hints'] as List<dynamic>? ?? []).cast<String>();

    // Test for exact or related match
    String matchType = 'SEPARATE_ITEM';
    String matchedNoorId = '';

    for (final noor in noorAdhkarList) {
      // Normalizing Arabic
      final cleanAr = arText.replaceAll(RegExp(r'[\u064B-\u065F\u0670]'), '');
      final cleanPrefix = noor.arabicPrefix.replaceAll(RegExp(r'[\u064B-\u065F\u0670]'), '');

      if (cleanAr.contains(cleanPrefix)) {
        // Check attribution
        final attrLower = attr.toLowerCase();
        final refLower = noor.reference.toLowerCase();

        if (attrLower.contains('bukhari') && refLower.contains('bukhari') ||
            attrLower.contains('muslim') && refLower.contains('muslim') ||
            attrLower.contains('tirmidhi') && refLower.contains('tirmidhi') ||
            attrLower.contains('dawood') && refLower.contains('dawood') ||
            attrLower.contains('nasa') && refLower.contains('nasa')) {
          matchType = 'EXACT_MATCH';
          matchedNoorId = noor.id;
          break;
        } else {
          matchType = 'PARTIAL_OR_RELATED';
          matchedNoorId = noor.id;
        }
      }
    }

    print('ID: $id | Type: $matchType | Noor: $matchedNoorId');
    print('  Title: "$title"');
    print('  Reference: $attr | Grade: $grade');
    print('  AR snippet: ${arText.length > 60 ? arText.substring(0, 60) : arText}...');
    print('  EN snippet: ${enText.length > 60 ? enText.substring(0, 60) : enText}...');
    print('  Sharh len: ${explanation.length} chars | Hints count: ${hints.length}');
    print('');
  }

  // Save candidate analysis to file
  final outputFile = File('tool/licensing/hadeethenc_supplications_analysis.json');
  outputFile.writeAsStringSync(const JsonEncoder.withIndent('  ').convert({
    'generatedAt': DateTime.now().toIso8601String(),
    'publisher': 'Rowwad Translation Center',
    'source': 'HadeethEnc.com',
    'totalCandidates': fetchedEntries.length,
    'entries': fetchedEntries,
  },),);
  print('Saved analysis payload to ${outputFile.path}');

  client.close();
}
