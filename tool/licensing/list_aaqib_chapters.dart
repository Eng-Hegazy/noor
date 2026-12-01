import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  final client = HttpClient()
    ..userAgent = 'NOOR-License-Verification/1.0 (https://noor.org; audit@noor.org)';

  final allTitles = <String>[];
  String? cmcontinue;

  do {
    var url = 'https://commons.wikimedia.org/w/api.php?action=query&list=categorymembers&cmtitle=Category:Recitations_of_the_Qur%27an_by_Aaqib_Azeez&cmlimit=500&format=json';
    if (cmcontinue != null) {
      url += '&cmcontinue=${Uri.encodeComponent(cmcontinue)}';
    }
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    final req = await client.getUrl(Uri.parse(url));
    final resp = await req.close();
    final body = await resp.transform(utf8.decoder).join();
    final json = jsonDecode(body) as Map<String, dynamic>;
    final members = json['query']?['categorymembers'] as List<dynamic>? ?? [];
    for (final m in members) {
      allTitles.add(m['title'] as String);
    }
    cmcontinue = json['continue']?['cmcontinue'] as String?;
  } while (cmcontinue != null);

  final chapterFiles = allTitles.where((t) => t.contains('Chapter') && t.endsWith('.mp3')).toList();
  print('Total Chapter MP3 files: ${chapterFiles.length}');
  chapterFiles.sort();
  for (final t in chapterFiles) {
    print(t);
  }

  client.close();
}
