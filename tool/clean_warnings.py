p1 = "c:/noor3/noor-flutter-scaffold-fixed/noor/lib/services/audio/audio_providers.dart"
with open(p1, "r", encoding="utf-8") as f:
    text = f.read()

text = text.replace("import 'quran_foundation_catalog.dart';\r\n", "")
text = text.replace("import 'quran_foundation_catalog.dart';\n", "")

with open(p1, "w", encoding="utf-8") as f:
    f.write(text)

p2 = "c:/noor3/noor-flutter-scaffold-fixed/noor/lib/services/audio/default_audio_provider.dart"
with open(p2, "r", encoding="utf-8") as f:
    lines = f.readlines()

new_lines = []
skip = False
for line in lines:
    if "String _getReciterAyahFolder(String reciterId)" in line:
        skip = True
        continue
    if skip:
        if line.strip() == "}":
            skip = False
        continue
    new_lines.append(line)

with open(p2, "w", encoding="utf-8") as f:
    f.writelines(new_lines)

print("Cleaned up unused warnings successfully")
