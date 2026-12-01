import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  final client = HttpClient()
    ..userAgent = 'NOOR-Licensing-Audit/1.0 (https://noor.org; contact@noor.org)';

  // 1. Get all members of category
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
    if (!body.startsWith('{')) {
      print('Rate limited or error on list: $body');
      break;
    }
    final json = jsonDecode(body) as Map<String, dynamic>;
    final members = json['query']?['categorymembers'] as List<dynamic>? ?? [];
    for (final m in members) {
      allTitles.add(m['title'] as String);
    }
    cmcontinue = json['continue']?['cmcontinue'] as String?;
  } while (cmcontinue != null);

  print('Total category files: ${allTitles.length}');

  // Filter to mp3 audio files
  final audioFiles = allTitles.where((t) => t.endsWith('.mp3') || t.endsWith('.ogg') || t.endsWith('.wav')).toList();
  print('Audio files: ${audioFiles.length}');

  // Batch in chunks of 20 with 2s delay
  final results = <String, Map<String, String>>{};

  for (var i = 0; i < audioFiles.length; i += 20) {
    final chunk = audioFiles.sublist(i, (i + 20 > audioFiles.length) ? audioFiles.length : i + 20);
    final titlesParam = chunk.map((t) => Uri.encodeComponent(t)).join('|');
    final queryUrl = 'https://commons.wikimedia.org/w/api.php?action=query&titles=$titlesParam&prop=imageinfo&iiprop=extmetadata|url&format=json';

    await Future<void>.delayed(const Duration(milliseconds: 2000));
    final req = await client.getUrl(Uri.parse(queryUrl));
    final resp = await req.close();
    final body = await resp.transform(utf8.decoder).join();
    if (!body.startsWith('{')) {
      print('Rate limit on chunk $i: $body');
      continue;
    }
    final json = jsonDecode(body) as Map<String, dynamic>;
    final pages = json['query']?['pages'] as Map<String, dynamic>? ?? {};

    for (final p in pages.values) {
      final title = p['title'] as String? ?? '';
      final ii = (p['imageinfo'] as List<dynamic>?)?.first as Map<String, dynamic>?;
      if (ii != null) {
        final meta = ii['extmetadata'] as Map<String, dynamic>?;
        final license = meta?['LicenseShortName']?['value']?.toString() ?? 'Unknown';
        final url = ii['url'] as String? ?? '';
        results[title] = {'license': license, 'url': url};
      }
    }
  }

  print('\n=== License Distribution across ${results.length} files ===');
  final dist = <String, int>{};
  results.forEach((_, info) {
    final l = info['license']!;
    dist[l] = (dist[l] ?? 0) + 1;
  });
  dist.forEach((k, v) => print('  $k: $v files'));

  print('\n=== Murattal Surah Files with CC0 (${results.values.where((v) => v['license']!.contains('CC0') && results.keys.firstWhere((k) => results[k] == v).contains('Murattal')).length}) ===');
  results.forEach((title, info) {
    if (info['license']!.contains('CC0') && title.contains('Murattal')) {
      print('$title => ${info['license']}');
    }
  });

  print('\n=== Murattal Surah Files with CC BY-SA (${results.values.where((v) => v['license']!.contains('CC BY-SA') && results.keys.firstWhere((k) => results[k] == v).contains('Murattal')).length}) ===');
  results.forEach((title, info) {
    if (info['license']!.contains('CC BY-SA') && title.contains('Murattal')) {
      print('$title => ${info['license']}');
    }
  });

  client.close();
}
