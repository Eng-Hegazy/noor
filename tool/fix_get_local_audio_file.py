with open('lib/services/audio/default_audio_provider.dart', 'r', encoding='utf-8') as f:
    lines = f.readlines()

new_lines = [
    '  Future<File> _getLocalAudioFile(String reciterId, int surahNumber) async {\n',
    '    final baseDir = await _getBaseDirectory();\n',
    "    final audioDir = Directory(p.join(baseDir.path, 'noor_audio', reciterId));\n",
    '    if (!await audioDir.exists()) {\n',
    '      await audioDir.create(recursive: true);\n',
    '    }\n',
    "    final paddedSurah = surahNumber.toString().padLeft(3, '0');\n",
    "    for (final ext in ['.ogg', '.oga', '.mp3']) {\n",
    "      final f = File(p.join(audioDir.path, '$paddedSurah$ext'));\n",
    '      if (f.existsSync() && f.lengthSync() > 0) return f;\n',
    '    }\n',
    "    if (reciterId == 'anas_adam_cc_by_sa') {\n",
    '      final remoteUrl = anasAdamSurahUrls[surahNumber];\n',
    "      if (remoteUrl != null && remoteUrl.endsWith('.oga')) {\n",
    "        return File(p.join(audioDir.path, '$paddedSurah.oga'));\n",
    '      }\n',
    "      return File(p.join(audioDir.path, '$paddedSurah.ogg'));\n",
    '    }\n',
    "    return File(p.join(audioDir.path, '$paddedSurah.mp3'));\n",
    '  }\n',
]

# replace lines 170 to 179 (index 170 to 179)
start_idx = None
for i, l in enumerate(lines):
    if 'Future<File> _getLocalAudioFile(' in l:
        start_idx = i
        break

end_idx = None
for i in range(start_idx, len(lines)):
    if lines[i].strip() == '}':
        end_idx = i + 1
        break

print(f"Replacing lines {start_idx} to {end_idx}")
lines = lines[:start_idx] + new_lines + lines[end_idx:]

with open('lib/services/audio/default_audio_provider.dart', 'w', encoding='utf-8') as f:
    f.writelines(lines)

print("Replaced _getLocalAudioFile successfully!")
