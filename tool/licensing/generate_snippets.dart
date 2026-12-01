import 'dart:convert';
import 'dart:io';

void main() {
  final file = File('tool/licensing/aaqib_azeez_complete_114.json');
  final data = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;

  final buf = StringBuffer();
  buf.writeln('    // Full 114 Surahs verified from Wikimedia Commons (Aaqib Azeez / User: Atcovi)');
  buf.writeln('    availableSurahs: [${List.generate(114, (i) => i + 1).join(', ')}],');
  buf.writeln('    defaultLicense: \'CC0 1.0 Universal / CC BY-SA 4.0\',');
  buf.writeln('    defaultLicenseUrl: \'https://creativecommons.org/publicdomain/zero/1.0/\',');
  
  buf.writeln('    surahLicenses: {');
  for (var s = 1; s <= 114; s++) {
    final lic = data[s.toString()]!['license'];
    buf.writeln('      $s: \'$lic\',');
  }
  buf.writeln('    },');

  buf.writeln('    surahLicenseUrls: {');
  for (var s = 1; s <= 114; s++) {
    final licUrl = data[s.toString()]!['licenseUrl'];
    buf.writeln('      $s: \'$licUrl\',');
  }
  buf.writeln('    },');

  File('tool/licensing/reciter_def_snippet.dart').writeAsStringSync(buf.toString());

  final bufUrls = StringBuffer();
  bufUrls.writeln('  /// Canonical Wikimedia Commons CDN URLs for all 114 verified Aaqib Azeez recitations.');
  bufUrls.writeln('  static const Map<int, String> aaqibAzeezSurahUrls = {');
  for (var s = 1; s <= 114; s++) {
    final u = data[s.toString()]!['url'];
    bufUrls.writeln('    $s: \'$u\',');
  }
  bufUrls.writeln('  };');

  File('tool/licensing/urls_snippet.dart').writeAsStringSync(bufUrls.toString());
  print('Snippets written successfully.');
}
