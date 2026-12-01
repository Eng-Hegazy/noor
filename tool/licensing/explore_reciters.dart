import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  final client = HttpClient()..userAgent = 'NOOR-Audit/1.0 (contact@noor.org)';

  final categories = [
    'Category:Quran reciters from Egypt',
    'Category:Quran reciters from Indonesia',
    'Category:Quran reciters from Iran',
    'Category:Quran reciters from Pakistan',
    'Category:Audio files of the Qur\'an',
  ];

  for (final cat in categories) {
    final uri = Uri.parse(
      'https://commons.wikimedia.org/w/api.php?action=query&list=categorymembers&cmtitle=${Uri.encodeComponent(cat)}&cmlimit=100&format=json',
    );
    try {
      final req = await client.getUrl(uri);
      final resp = await req.close();
      final body = await resp.transform(utf8.decoder).join();
      final json = jsonDecode(body) as Map<String, dynamic>;
      final members = json['query']?['categorymembers'] as List<dynamic>? ?? [];
      print('=== $cat (${members.length}) ===');
      for (final m in members) {
        print('  * [${m['type']}] ${m['title']}');
      }
    } catch (e) {
      print('Err $cat: $e');
    }
  }

  client.close();
}
