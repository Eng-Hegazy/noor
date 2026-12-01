// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

void main() async {
  print('================================================================');
  print('HadeethEnc Adhkar / Hisn al-Muslim Coverage Research');
  print('================================================================');

  final client = HttpClient();
  client.badCertificateCallback = (cert, host, port) => true;

  // 1. Fetch categories
  print('Fetching all HadeethEnc categories...');
  try {
    final catReq = await client.getUrl(Uri.parse('https://hadeethenc.com/api/v1/categories/list/?language=en'));
    final catRes = await catReq.close();
    if (catRes.statusCode == 200) {
      final body = await catRes.transform(utf8.decoder).join();
      final catList = (jsonDecode(body) as List).cast<Map<String, dynamic>>();
      print('Total categories returned: ${catList.length}');
      final relevantCats = catList.where((c) {
        final t = (c['title'] as String? ?? '').toLowerCase();
        return t.contains('dhikr') || t.contains('remembrance') || t.contains('supplication') || t.contains('dua') || t.contains('adhkar');
      }).toList();

      print('\nRelevant Adhkar/Supplication Categories (${relevantCats.length}):');
      for (final rc in relevantCats) {
        print('  ID: ${rc['id']}, Title: "${rc['title']}", Count: ${rc['hadeeths_count']}, Parent: ${rc['parent_id']}');
      }
    }
  } catch (e) {
    print('Failed to fetch categories: $e');
  }

  // 2. Fetch hadiths from relevant categories
  final targetCatIds = [301, 302];
  for (final catId in targetCatIds) {
    try {
      final req = await client.getUrl(Uri.parse('https://hadeethenc.com/api/v1/hadeeths/list/?language=en&category_id=$catId&page=1&per_page=50'));
      final res = await req.close();
      if (res.statusCode == 200) {
        final body = await res.transform(utf8.decoder).join();
        final decoded = jsonDecode(body);
        final list = (decoded is Map ? decoded['data'] : decoded) as List<dynamic>? ?? [];
        print('\n--- Category $catId (${list.length} hadiths) ---');
        for (final item in list) {
          final m = item as Map<String, dynamic>;
          print('  [ID: ${m['id']}] "${m['title']}"');
        }
      }
    } catch (e) {
      print('Category $catId fetch error: $e');
    }
  }

  client.close();
}
