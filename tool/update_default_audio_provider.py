import os

target_path = 'c:/noor3/noor-flutter-scaffold-fixed/noor/lib/services/audio/default_audio_provider.dart'

with open(target_path, 'r', encoding='utf-8') as f:
    content = f.read()

# 1. Add import
target_import = "import 'anas_adam_catalog.dart';"
replacement_import = "import 'anas_adam_catalog.dart';\nimport 'kfgqpc_audio_catalog.dart';"
if target_import in content:
    content = content.replace(target_import, replacement_import, 1)

# 2. _getRemoteAyahUrl
target_ayah = "    if (reciterId.startsWith('qf_')) {"
replacement_ayah = """    if (reciterId.startsWith('kfgqpc_')) {
      throw AudioLicensingException(
        'King Fahd Complex official recitations on quran-audios are provided as complete Surahs, not sliced individual Ayahs.',
      );
    }
    if (reciterId.startsWith('qf_')) {"""
if target_ayah in content:
    content = content.replace(target_ayah, replacement_ayah, 1)

# 3. _getRemoteAudioUrl
target_surah = "    if (reciterId == 'aaqib_azeez_cc0') {"
replacement_surah = """    if (reciterId.startsWith('kfgqpc_')) {
      _assertReciterCleared(reciterId);
      return KfgqpcAudioCatalog.getSurahUrl(reciterId, surahNumber);
    }
    if (reciterId == 'aaqib_azeez_cc0') {"""
if target_surah in content:
    content = content.replace(target_surah, replacement_surah, 1)

# 4. downloadSurahAudio
target_dl_surah = "  Future<String> downloadSurahAudio({\n    required String reciterId,\n    required int surahNumber,\n    void Function(double progress)? onProgress,\n  }) async {\n    _assertReciterCleared(reciterId);"
replacement_dl_surah = """  Future<String> downloadSurahAudio({
    required String reciterId,
    required int surahNumber,
    void Function(double progress)? onProgress,
  }) async {
    _assertReciterCleared(reciterId);
    if (reciterId.startsWith('kfgqpc_')) {
      throw AudioLicensingException(
        'Offline audio download is disabled for King Fahd Complex recitations. '
        'Official terms authorize in-app streaming; offline bulk storage is withheld pending written clarification.',
      );
    }"""
target_dl_surah_crlf = target_dl_surah.replace('\n', '\r\n')
if target_dl_surah_crlf in content:
    content = content.replace(target_dl_surah_crlf, replacement_dl_surah.replace('\n', '\r\n'), 1)
elif target_dl_surah in content:
    content = content.replace(target_dl_surah, replacement_dl_surah, 1)

# 5. downloadAyahAudio
target_dl_ayah = "  Future<String> downloadAyahAudio({\n    required String reciterId,\n    required int surahNumber,\n    required int ayahNumber,\n    void Function(double progress)? onProgress,\n  }) async {\n    _assertReciterCleared(reciterId);"
replacement_dl_ayah = """  Future<String> downloadAyahAudio({
    required String reciterId,
    required int surahNumber,
    required int ayahNumber,
    void Function(double progress)? onProgress,
  }) async {
    _assertReciterCleared(reciterId);
    if (reciterId.startsWith('kfgqpc_')) {
      throw AudioLicensingException(
        'Offline audio download is disabled for King Fahd Complex recitations. '
        'Official terms authorize in-app streaming; offline bulk storage is withheld pending written clarification.',
      );
    }"""
target_dl_ayah_crlf = target_dl_ayah.replace('\n', '\r\n')
if target_dl_ayah_crlf in content:
    content = content.replace(target_dl_ayah_crlf, replacement_dl_ayah.replace('\n', '\r\n'), 1)
elif target_dl_ayah in content:
    content = content.replace(target_dl_ayah, replacement_dl_ayah, 1)

with open(target_path, 'w', encoding='utf-8') as f:
    f.write(content)

print('Updated default_audio_provider.dart successfully!')
