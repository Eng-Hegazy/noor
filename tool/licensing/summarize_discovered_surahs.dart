import 'dart:convert';
import 'dart:io';

void main() {
  final file = File('tool/licensing/atcovi_discovered_surahs.json');
  if (!file.existsSync()) {
    print('File not found');
    return;
  }

  final data = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  final surahs = data.map((k, v) => MapEntry(int.parse(k), v as Map<String, dynamic>));

  print('Total Surahs discovered: ${surahs.length}');

  final cc0Surahs = <int>[];
  final ccBySaSurahs = <int>[];
  final otherSurahs = <int, String>{};

  for (final s in surahs.keys.toList()..sort()) {
    final info = surahs[s]!;
    final lic = info['license'] as String? ?? 'Unknown';
    if (lic.contains('CC0')) {
      cc0Surahs.add(s);
    } else if (lic.contains('CC BY-SA')) {
      ccBySaSurahs.add(s);
    } else {
      otherSurahs[s] = lic;
    }
  }

  print('\n=== License Breakdown ===');
  print('CC0: ${cc0Surahs.length} surahs: $cc0Surahs');
  print('CC BY-SA 4.0: ${ccBySaSurahs.length} surahs: $ccBySaSurahs');
  if (otherSurahs.isNotEmpty) {
    print('Other licenses: ${otherSurahs.length}: $otherSurahs');
  }

  final all114 = List<int>.generate(114, (i) => i + 1);
  final missing = all114.where((s) => !surahs.containsKey(s)).toList();
  print('\nMissing Surahs (${missing.length}): $missing');
}
