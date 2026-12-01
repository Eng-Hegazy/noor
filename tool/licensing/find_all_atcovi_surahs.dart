import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  final client = HttpClient()
    ..userAgent = 'NOOR-License-Verification/1.0 (https://noor.org; audit@noor.org)';

  print('Searching all uploads by user Atcovi on Wikimedia Commons...');

  // Use list=allimages with aiuser=Atcovi&aisort=timestamp
  String? aicontinue;
  final allMedia = <Map<String, dynamic>>[];

  do {
    var url = 'https://commons.wikimedia.org/w/api.php?action=query&list=allimages&aiuser=Atcovi&aisort=timestamp&aidir=newer&ailimit=100&aiprop=url|extmetadata&format=json';
    if (aicontinue != null) {
      url += '&aicontinue=${Uri.encodeComponent(aicontinue)}';
    }

    try {
      final req = await client.getUrl(Uri.parse(url));
      final resp = await req.close();
      final body = await resp.transform(utf8.decoder).join();
      final json = jsonDecode(body) as Map<String, dynamic>;
      final images = json['query']?['allimages'] as List<dynamic>? ?? [];
      for (final img in images) {
        allMedia.add(img as Map<String, dynamic>);
      }
      aicontinue = json['continue']?['aicontinue'] as String?;
      await Future<void>.delayed(const Duration(milliseconds: 500));
    } catch (e) {
      print('Error querying allimages: $e');
      break;
    }
  } while (aicontinue != null);

  print('Total uploads by Atcovi found: ${allMedia.length}');

  // Filter for Murattal Qur'an recitations
  final surahFiles = <int, Map<String, dynamic>>{};

  for (final item in allMedia) {
    final title = item['title'] as String? ?? '';
    final name = item['name'] as String? ?? '';
    // Look for Chapter X or Surah X
    final match = RegExp(r'Chapter[ _](\d+)', caseSensitive: false).firstMatch(title) ??
                  RegExp(r'Chapter[ _](\d+)', caseSensitive: false).firstMatch(name);

    if (match != null && (title.contains('Murattal') || name.contains('Murattal'))) {
      final surahNum = int.tryParse(match.group(1)!);
      if (surahNum != null && surahNum >= 1 && surahNum <= 114) {
        final url = item['url'] as String? ?? '';
        final meta = item['extmetadata'] as Map<String, dynamic>?;
        final license = meta?['LicenseShortName']?['value']?.toString() ??
                        meta?['License']?['value']?.toString() ?? 'Unknown';
        final licenseUrl = meta?['LicenseUrl']?['value']?.toString() ?? '';
        
        // prefer mp3 over ogg/wav if both exist
        if (!surahFiles.containsKey(surahNum) || title.endsWith('.mp3')) {
          surahFiles[surahNum] = {
            'title': title,
            'url': url,
            'license': license,
            'licenseUrl': licenseUrl,
          };
        }
      }
    }
  }

  print('\n=== Discovered Murattal Surahs from Atcovi (${surahFiles.length} surahs) ===');
  final sortedKeys = surahFiles.keys.toList()..sort();
  for (final s in sortedKeys) {
    final info = surahFiles[s]!;
    print('Surah $s: ${info['title']}');
    print('   License: ${info['license']} (${info['licenseUrl']})');
    print('   URL: ${info['url']}');
  }

  File('tool/licensing/atcovi_discovered_surahs.json').writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert(
      surahFiles.map((k, v) => MapEntry(k.toString(), v)),
    ),
  );
  print('\nSuccessfully saved ${surahFiles.length} discovered surahs to tool/licensing/atcovi_discovered_surahs.json');
  client.close();
}
