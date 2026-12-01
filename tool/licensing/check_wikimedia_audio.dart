import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  final client = HttpClient()..userAgent = 'NOOR-Audit/1.0';

  final candidateFiles = {
    1: 'Chapter_1,_Al-Fatiha_(Murattal)_-_Recitation_of_the_Holy_Qur\'an.mp3',
    67: 'Chapter_67,_Al-Mulk_(Murattal)_-_Recitation_of_the_Holy_Qur\'an.mp3',
    78: 'Chapter_78,_An-Naba_(Murattal)_-_Recitation_of_the_Holy_Qur\'an.mp3',
    103: 'Chapter_103,_Al-Asr_(Murattal)_-_Recitation_of_the_Holy_Qur\'an.mp3',
    108: 'Chapter_108,_Al-Kawthar_(Murattal)_-_Recitation_of_the_Holy_Qur\'an.mp3',
    112: 'Chapter_112,_Al-Ikhlas_(Murattal)_-_Recitation_of_the_Holy_Qur\'an.mp3',
    113: 'Chapter_113,_Al-Falaq_(Murattal)_-_Recitation_of_the_Holy_Qur\'an.mp3',
    114: 'Chapter_114,_Al-Nas_(Murattal)_-_Recitation_of_the_Holy_Qur\'an.mp3',
  };

  print('Surah | File | License | LicenseURL | UsageTerms');
  print('------------------------------------------------');

  for (final entry in candidateFiles.entries) {
    final surah = entry.key;
    final fileName = entry.value;
    final uri = Uri.parse(
      'https://commons.wikimedia.org/w/api.php?action=query&titles=File:${Uri.encodeComponent(fileName)}&prop=imageinfo&iiprop=extmetadata|url|size&format=json',
    );
    try {
      final req = await client.getUrl(uri);
      final resp = await req.close();
      final body = await resp.transform(utf8.decoder).join();
      final json = jsonDecode(body) as Map<String, dynamic>;
      final pages = json['query']['pages'] as Map<String, dynamic>;
      final page = pages.values.first;
      final imageInfo = (page['imageinfo'] as List<dynamic>?)?.first as Map<String, dynamic>?;
      if (imageInfo == null) {
        print('$surah | $fileName | NOT FOUND');
        continue;
      }
      final meta = imageInfo['extmetadata'] as Map<String, dynamic>?;
      final licenseShort = meta?['LicenseShortName']?['value'] ?? 'Unknown';
      final licenseUrl = meta?['LicenseUrl']?['value'] ?? 'None';
      final usageTerms = meta?['UsageTerms']?['value'] ?? 'None';
      final credit = meta?['Credit']?['value'] ?? 'None';
      print('$surah | $fileName | $licenseShort | $licenseUrl | $usageTerms | $credit');
    } catch (e) {
      print('$surah | ERROR: $e');
    }
  }

  client.close();
}
