import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  final client = HttpClient()..userAgent = 'NOOR-Audit/1.0';
  final files = {
    37: 'File:Chapter 37, As-Saaffat (Mujawwad) - Recitation of the Holy Qur\'an.mp3',
    38: 'File:Chapter 38, Sad (Mujawwad) - Recitation of the Holy Qur\'an.mp3',
  };

  for (final e in files.entries) {
    final s = e.key;
    final title = e.value;
    final uri = Uri.parse(
      'https://commons.wikimedia.org/w/api.php?action=query&titles=${Uri.encodeComponent(title)}&prop=imageinfo&iiprop=url|extmetadata&format=json',
    );
    try {
      final req = await client.getUrl(uri);
      final resp = await req.close();
      final json = jsonDecode(await resp.transform(utf8.decoder).join()) as Map<String, dynamic>;
      final pages = json['query']?['pages'] as Map<String, dynamic>? ?? {};
      for (final p in pages.values) {
        final ii = (p['imageinfo'] as List<dynamic>?)?.first as Map<String, dynamic>?;
        if (ii != null) {
          final meta = ii['extmetadata'] as Map<String, dynamic>?;
          final lic = meta?['LicenseShortName']?['value']?.toString() ?? 'Unknown';
          final url = ii['url'] as String? ?? '';
          final artist = meta?['Artist']?['value']?.toString() ?? '';
          print('Surah $s: License=$lic | Artist=$artist | URL=$url');
        }
      }
    } catch (err) {
      print('Surah $s error: $err');
    }
    await Future<void>.delayed(const Duration(milliseconds: 300));
  }
  client.close();
}
