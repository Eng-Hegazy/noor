import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  final client = HttpClient()
    ..userAgent = 'NOOR-License-Verification/1.0 (https://noor.org; audit@noor.org)';

  final files = <int, String>{
    36: 'File:Chapter 36, Ya-Sin (Murattal) - Recitation of the Holy Qur\'an.mp3',
    56: 'File:Chapter 56, Al-Waqi\'a (Murattal) - Recitation of the Holy Qur\'an.mp3',
    87: 'File:Chapter 87, Al-Ala (Murattal) - Recitation of the Holy Qur\'an.mp3',
    89: 'File:Chapter 89. Al-Fajr (Murattal) - Recitation of the Holy Qur\'an.mp3',
    93: 'File:Chapter 93, Ad-Dhuha (Murattal) - Recitation of the Holy Qur\'an.mp3',
    95: 'File:Chapter 95, At-Tin (Murattal) - Recitation of the Holy Qur\'an.mp3',
    97: 'File:Chapter 97, Al-Qadr (Murattal) - Recitation of the Holy Qur\'an.mp3',
    99: 'File:Chapter 99, Al-Zalzalah (Murattal) - Recitation of the Holy Qur\'an.mp3',
  };

  for (final entry in files.entries) {
    final uri = Uri.parse(
      'https://commons.wikimedia.org/w/api.php?action=query&titles=${Uri.encodeComponent(entry.value)}&prop=imageinfo&iiprop=url|extmetadata|size&format=json',
    );
    final req = await client.getUrl(uri);
    final resp = await req.close();
    final body = await resp.transform(utf8.decoder).join();
    final json = jsonDecode(body) as Map<String, dynamic>;
    final pages = json['query']?['pages'] as Map<String, dynamic>? ?? {};
    for (final p in pages.values) {
      final ii = (p['imageinfo'] as List<dynamic>?)?.first as Map<String, dynamic>?;
      if (ii != null) {
        final url = ii['url'] as String? ?? '';
        final size = ii['size'] as int? ?? 0;
        final meta = ii['extmetadata'] as Map<String, dynamic>?;
        final license = meta?['LicenseShortName']?['value']?.toString() ?? 'Unknown';
        print('Surah ${entry.key}: License=$license | Size=$size | URL=$url');
      } else {
        print('Surah ${entry.key}: NOT FOUND');
      }
    }
    await Future<void>.delayed(const Duration(milliseconds: 1500));
  }
  client.close();
}
