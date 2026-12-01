with open('lib/services/audio/default_audio_provider.dart', 'r', encoding='utf-8') as f:
    c = f.read()

correct_fn = """  Future<File> _getLocalAudioFile(String reciterId, int surahNumber) async {
    final baseDir = await _getBaseDirectory();
    final audioDir = Directory(p.join(baseDir.path, 'noor_audio', reciterId));
    if (!await audioDir.exists()) {
      await audioDir.create(recursive: true);
    }
    final paddedSurah = surahNumber.toString().padLeft(3, '0');
    for (final ext in ['.ogg', '.oga', '.mp3']) {
      final f = File(p.join(audioDir.path, '$paddedSurah$ext'));
      if (f.existsSync() && f.lengthSync() > 0) return f;
    }
    if (reciterId == 'anas_adam_cc_by_sa') {
      final remoteUrl = anasAdamSurahUrls[surahNumber];
      if (remoteUrl != null && remoteUrl.endsWith('.oga')) {
        return File(p.join(audioDir.path, '$paddedSurah.oga'));
      }
      return File(p.join(audioDir.path, '$paddedSurah.ogg'));
    }
    return File(p.join(audioDir.path, '$paddedSurah.mp3'));
  }"""

import re
c = re.sub(
    r"  Future<File> _getLocalAudioFile\(String reciterId, int surahNumber\) async \{.*?return File\(p\.join\(audioDir\.path, '\$paddedSurah\.mp3'\)\);\n  \}",
    correct_fn,
    c,
    flags=re.DOTALL
)

with open('lib/services/audio/default_audio_provider.dart', 'w', encoding='utf-8') as f:
    f.write(c)

print('Cleaned and fixed _getLocalAudioFile')
