import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  final client = HttpClient()
    ..userAgent = 'NOOR-License-Verification/1.0 (https://noor.org; audit@noor.org)';

  // Candidates for CC0 expansion from Aaqib Azeez
  final candidates = <int, String>{
    18: 'File:Chapter 18, Al-Kahf (Murattal) - Recitation of the Holy Qur\'an.mp3',
    36: 'File:Chapter 36, Ya-Seen (Murattal) - Recitation of the Holy Qur\'an.mp3',
    55: 'File:Chapter 55, Ar-Rahman (Murattal) - Recitation of the Holy Qur\'an.mp3',
    56: 'File:Chapter 56, Al-Waqi\'ah (Murattal) - Recitation of the Holy Qur\'an.mp3',
    62: 'File:Chapter 62, Al-Jumu\'ah (Murattal) - Recitation of the Holy Qur\'an.mp3',
    73: 'File:Chapter 73, Al-Muzzammil (Murattal) - Recitation of the Holy Qur\'an.mp3',
    87: 'File:Chapter 87, Al-A\'la (Murattal) - Recitation of the Holy Qur\'an.mp3',
    89: 'File:Chapter 89, Al-Fajr (Murattal) - Recitation of the Holy Qur\'an.mp3',
    91: 'File:Chapter 91, Ash-Shams (Murattal) - Recitation of the Holy Qur\'an.mp3',
    92: 'File:Chapter 92, Al-Layl (Murattal) - Recitation of the Holy Qur\'an.mp3',
    94: 'File:Chapter 94, Ash-Sharh (Murattal) - Recitation of the Holy Qur\'an.mp3',
  };

  print('Verifying CC0 candidate surahs on Wikimedia Commons:');

  for (final entry in candidates.entries) {
    final surah = entry.key;
    final title = entry.value;

    final uri = Uri.parse(
      'https://commons.wikimedia.org/w/api.php?action=query&titles=${Uri.encodeComponent(title)}&prop=imageinfo&iiprop=url|extmetadata|size&format=json',
    );

    try {
      final req = await client.getUrl(uri);
      final resp = await req.close();
      final body = await resp.transform(utf8.decoder).join();
      final json = jsonDecode(body) as Map<String, dynamic>;
      final pages = json['query']?['pages'] as Map<String, dynamic>? ?? {};

      for (final p in pages.values) {
        final ii = (p['imageinfo'] as List<dynamic>?)?.first as Map<String, dynamic>?;
        if (ii == null) {
          print('Surah $surah ($title): NOT FOUND');
          continue;
        }
        final url = ii['url'] as String? ?? '';
        final size = ii['size'] as int? ?? 0;
        final meta = ii['extmetadata'] as Map<String, dynamic>?;
        final license = meta?['LicenseShortName']?['value']?.toString() ?? 'Unknown';
        final licenseUrl = meta?['LicenseUrl']?['value']?.toString() ?? 'None';
        print('Surah $surah: License=$license | Size=$size bytes | URL=$url | LicenseUrl=$licenseUrl');
      }
    } catch (e) {
      print('Surah $surah: Error $e');
    }

    await Future<void>.delayed(const Duration(milliseconds: 1500));
  }

  client.close();
}
