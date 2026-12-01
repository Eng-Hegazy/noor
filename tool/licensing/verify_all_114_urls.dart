import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  final file = File('tool/licensing/aaqib_azeez_complete_114.json');
  final data = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;

  print('Verifying sample of 114 Surah URLs on Wikimedia CDN...');
  final samples = [1, 10, 25, 37, 42, 50, 60, 75, 95, 105, 114];
  final client = HttpClient()..userAgent = 'NOOR-License-Verification/1.0 (https://noor.org; audit@noor.org)';

  var passCount = 0;
  for (final s in samples) {
    final info = data[s.toString()] as Map<String, dynamic>;
    final url = info['url'] as String;
    final lic = info['license'] as String;

    try {
      final req = await client.getUrl(Uri.parse(url));
      req.headers.set('Range', 'bytes=0-1024'); // sample first 1KB
      final resp = await req.close();
      if (resp.statusCode == 200 || resp.statusCode == 206) {
        final cl = resp.headers.value('content-length') ?? 'unknown';
        print('Surah $s [HTTP ${resp.statusCode}]: OK ($lic) - Content-Length: $cl');
        passCount++;
      } else {
        print('Surah $s [HTTP ${resp.statusCode}]: FAILED - $url');
      }
      await resp.drain<void>();
    } catch (e) {
      print('Surah $s: Error $e');
    }
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }

  print('\nSample Check Result: $passCount / ${samples.length} OK');
  client.close();
}
