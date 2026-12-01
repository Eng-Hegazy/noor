import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  final client = HttpClient()..userAgent = 'NOOR-Audit/1.0 (contact@noor.org)';

  // Search Wikimedia Commons for CC0 audio files for Surah 112 or 78
  final searches = [
    'Surah Al-Ikhlas audio',
    'Surah 112 audio',
    'Surah An-Naba audio',
    'Surah 78 audio',
  ];

  for (final q in searches) {
    final uri = Uri.parse(
      'https://commons.wikimedia.org/w/api.php?action=query&list=search&srsearch=${Uri.encodeComponent('$q filetype:audio')}&srnamespace=6&srlimit=10&format=json',
    );
    final req = await client.getUrl(uri);
    final resp = await req.close();
    final body = await resp.transform(utf8.decoder).join();
    final json = jsonDecode(body) as Map<String, dynamic>;
    final sr = json['query']?['search'] as List<dynamic>? ?? [];
    print('Query: $q -> ${sr.length} results');
    for (final item in sr) {
      final title = item['title'] as String;
      // get license
      final infoUri = Uri.parse(
        'https://commons.wikimedia.org/w/api.php?action=query&titles=${Uri.encodeComponent(title)}&prop=imageinfo&iiprop=extmetadata|url&format=json',
      );
      final req2 = await client.getUrl(infoUri);
      final resp2 = await req2.close();
      final body2 = await resp2.transform(utf8.decoder).join();
      final json2 = jsonDecode(body2) as Map<String, dynamic>;
      final pages = json2['query']['pages'] as Map<String, dynamic>;
      final meta = pages.values.first['imageinfo']?[0]?['extmetadata'] as Map<String, dynamic>?;
      final lic = meta?['LicenseShortName']?['value'] ?? 'Unknown';
      print('  - $title => $lic');
    }
  }
  client.close();
}
