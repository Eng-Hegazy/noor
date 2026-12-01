import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  final client = HttpClient()..userAgent = 'NOOR-Audit/1.0';
  final missing = [37, 38, 39, 40, 41, 42, 43, 44, 45, 46];

  for (final s in missing) {
    final query = 'Chapter $s filetype:audio';
    final uri = Uri.parse(
      'https://commons.wikimedia.org/w/api.php?action=query&list=search&srsearch=${Uri.encodeComponent(query)}&srnamespace=6&srlimit=5&format=json',
    );
    try {
      final req = await client.getUrl(uri);
      final resp = await req.close();
      final json = jsonDecode(await resp.transform(utf8.decoder).join()) as Map<String, dynamic>;
      final results = json['query']?['search'] as List<dynamic>? ?? [];
      print('Surah $s query results: ${results.length}');
      for (final r in results) {
        final title = r['title'] as String;
        print('  - $title');
      }
    } catch (e) {
      print('Surah $s error: $e');
    }
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }
  client.close();
}
