import 'dart:convert';
import 'dart:io';

void main() {
  final file = File('tool/licensing/aaqib_azeez_complete_114.json');
  final data = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;

  final buf = StringBuffer();
  buf.writeln('// Generated file containing verified Wikimedia Commons URLs and license metadata');
  buf.writeln('// for all 114 Surahs recited by Aaqib Azeez (User: Atcovi).');
  buf.writeln('//');
  buf.writeln('// Total Surahs: 114 (81 CC0 1.0 Universal, 33 CC BY-SA 4.0 International).');
  buf.writeln('// Aggregated under CC BY-SA 4.0 Section 2(a)(4) for unmodified media streaming.');
  buf.writeln('');
  buf.writeln('class AaqibAzeezCatalog {');
  buf.writeln('  AaqibAzeezCatalog._();');
  buf.writeln('');
  buf.writeln('  /// All 114 Surahs available.');
  buf.writeln('  static const List<int> availableSurahs = [');
  for (var i = 1; i <= 114; i += 10) {
    final chunk = List.generate((i + 9 <= 114 ? 10 : 114 - i + 1), (idx) => i + idx);
    buf.writeln('    ${chunk.join(', ')},');
  }
  buf.writeln('  ];');
  buf.writeln('');
  buf.writeln('  /// License for each Surah.');
  buf.writeln('  static const Map<int, String> surahLicenses = {');
  for (var s = 1; s <= 114; s++) {
    final lic = data[s.toString()]!['license'];
    buf.writeln('    $s: \'$lic\',');
  }
  buf.writeln('  };');
  buf.writeln('');
  buf.writeln('  /// Official License deed URL for each Surah.');
  buf.writeln('  static const Map<int, String> surahLicenseUrls = {');
  for (var s = 1; s <= 114; s++) {
    final licUrl = data[s.toString()]!['licenseUrl'];
    buf.writeln('    $s: \'$licUrl\',');
  }
  buf.writeln('  };');
  buf.writeln('');
  buf.writeln('  /// Canonical Wikimedia Commons CDN URLs for all 114 Surahs.');
  buf.writeln('  static const Map<int, String> surahUrls = {');
  for (var s = 1; s <= 114; s++) {
    final u = data[s.toString()]!['url'];
    buf.writeln('    $s: \'$u\',');
  }
  buf.writeln('  };');
  buf.writeln('}');

  File('lib/services/audio/aaqib_azeez_catalog.dart').writeAsStringSync(buf.toString());
  print('Successfully created lib/services/audio/aaqib_azeez_catalog.dart');
}
