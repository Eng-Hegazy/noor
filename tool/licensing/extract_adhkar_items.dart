import 'dart:io';

void main() {
  final file = File('lib/features/adhkar/presentation/screens/adhkar_home_screen.dart');
  final lines = file.readAsLinesSync();

  String? currentId;
  String? arabic;
  String? attr;
  String? licensed;

  print('ID | Attribution | Licensed? | Arabic');
  print('---|---|---|---');

  for (var i = 0; i < lines.length; i++) {
    final line = lines[i];
    if (line.contains("id: '")) {
      final match = RegExp(r"id:\s*'([^']+)'").firstMatch(line);
      currentId = match?.group(1);
    }
    if (line.contains('arabicText:')) {
      final match = RegExp(r"arabicText:\s*'([^']+)'").firstMatch(line);
      arabic = match?.group(1);
    }
    if (line.contains('attribution:')) {
      final match = RegExp(r"attribution:\s*'([^']+)'").firstMatch(line);
      attr = match?.group(1);
    }
    if (line.contains('licensedTranslation:')) {
      licensed = 'YES';
    }
    if (line.contains('),') && currentId != null) {
      print('$currentId | $attr | ${licensed ?? "NO"} | ${arabic?.substring(0, arabic.length > 40 ? 40 : arabic.length)}...');
      currentId = null;
      arabic = null;
      attr = null;
      licensed = null;
    }
  }
}
