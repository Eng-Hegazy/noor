import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  final client = HttpClient()..userAgent = 'NOOR-License-Verification/1.0';

  final testIds = ['3008', '65906', '5504', '6112', '6114', '6113', '6115', '6117', '5556', '5507', '6211'];

  for (final id in testIds) {
    final uri = Uri.parse('https://hadeethenc.com/api/v1/hadeeths/one/?language=en&id=$id');
    try {
      final req = await client.getUrl(uri);
      final resp = await req.close();
      final body = await resp.transform(utf8.decoder).join();
      if (body.startsWith('{')) {
        final data = jsonDecode(body) as Map<String, dynamic>;
        print('ID $id: Title: ${data['title']} | Grade: ${data['grade']}');
        final ar = data['hadeeth_ar']?.toString() ?? '';
        final en = data['hadeeth']?.toString() ?? '';
        final arSnippet = ar.length > 60 ? ar.substring(0, 60) : ar;
        final enSnippet = en.length > 80 ? en.substring(0, 80) : en;
        print('  Arabic: $arSnippet...');
        print('  English: $enSnippet...');
        print('  Attribution: ${data['attribution']}');
      } else {
        print('ID $id: Non-JSON response');
      }
    } catch (e) {
      print('ID $id: Error $e');
    }
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }

  client.close();
}
