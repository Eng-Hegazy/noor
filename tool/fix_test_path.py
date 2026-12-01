with open('test/services/audio/default_audio_provider_test.dart', 'r', encoding='utf-8') as f:
    c = f.read()

if "import 'package:path/path.dart' as p;" not in c:
    c = c.replace("import 'dart:io';", "import 'dart:io';\nimport 'package:path/path.dart' as p;")

c = c.replace(
    "final audioFile = File('${tempDir.path}/noor_audio/anas_adam_cc_by_sa/001.ogg');",
    "final audioFile = File(p.join(tempDir.path, 'noor_audio', 'anas_adam_cc_by_sa', '001.ogg'));"
)
c = c.replace(
    "final sidecar = File('${tempDir.path}/noor_audio/anas_adam_cc_by_sa/001.attribution.json');",
    "final sidecar = File(p.join(tempDir.path, 'noor_audio', 'anas_adam_cc_by_sa', '001.attribution.json'));"
)
c = c.replace(
    "expect(downloadedPath, equals(audioFile.path));",
    "expect(p.canonicalize(downloadedPath), equals(p.canonicalize(audioFile.path)));"
)

with open('test/services/audio/default_audio_provider_test.dart', 'w', encoding='utf-8') as f:
    f.write(c)

print('Updated test path comparison successfully')
