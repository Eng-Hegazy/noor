import re

path = "c:/noor3/noor-flutter-scaffold-fixed/noor/lib/services/audio/default_audio_provider.dart"
with open(path, "r", encoding="utf-8") as f:
    text = f.read()

# 1. Add catalog imports
if "import 'aaqib_azeez_catalog.dart';" not in text:
    text = text.replace(
        "import '../../data/content_providers/audio_provider.dart';",
        "import '../../data/content_providers/audio_provider.dart';\nimport 'aaqib_azeez_catalog.dart';\nimport 'anas_adam_catalog.dart';",
    )

# 2. Remove duplicate aaqibAzeezSurahUrls map and comments (lines 110-147)
dup_map = re.search(
    r"  /// Verified Creative Commons licensed partial collection by Aaqib Azeez.*?"
    r"  static const Map<int, String> aaqibAzeezSurahUrls = \{.*?\};\n",
    text,
    re.DOTALL,
)
if dup_map:
    text = text.replace(dup_map.group(0), "")
    print("Removed duplicate aaqibAzeezSurahUrls map")
else:
    print("WARNING: dup_map not matched")

# 3. Remove unused _getReciterAyahFolder
unused_fn = re.search(
    r"  String _getReciterAyahFolder\(String reciterId\) \{.*?\n  \}\n",
    text,
    re.DOTALL,
)
if unused_fn:
    text = text.replace(unused_fn.group(0), "")
    print("Removed unused _getReciterAyahFolder")

with open(path, "w", encoding="utf-8") as f:
    f.write(text)

print("Updated default_audio_provider.dart cleanly")
