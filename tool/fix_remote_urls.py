import re

path = "c:/noor3/noor-flutter-scaffold-fixed/noor/lib/services/audio/default_audio_provider.dart"
with open(path, "r", encoding="utf-8") as f:
    text = f.read()

new_remote_ayah = """  String _getRemoteAyahUrl(String reciterId, int surahNumber, int ayahNumber) {
    if (reciterId.startsWith('qf_')) {
      throw AudioLicensingException(
        'Quran Foundation reciter \\'$reciterId\\' is not license-verified for audio distribution.',
      );
    }
    _assertReciterCleared(reciterId);
    final ayahUrlBuilder = _ayahUrlBuilder;
    if (ayahUrlBuilder != null) {
      return ayahUrlBuilder(reciterId, surahNumber, ayahNumber);
    }
    throw AudioLicensingException(
      'Reciter \\'$reciterId\\' has continuous Surah-level recordings only. '
      'Individual verse-level audio is not available under verified open licensing.',
    );
  }"""

text = re.sub(
    r"  String _getRemoteAyahUrl\(String reciterId, int surahNumber, int ayahNumber\) \{.*?\n  \}\n",
    lambda m: new_remote_ayah + "\n",
    text,
    flags=re.DOTALL,
)

new_remote_audio = """  String _getRemoteAudioUrl(String reciterId, int surahNumber) {
    final surahUrlBuilder = _surahUrlBuilder;
    if (surahUrlBuilder != null) {
      return surahUrlBuilder(reciterId, surahNumber);
    }
    if (reciterId == 'aaqib_azeez_cc0') {
      final url = aaqibAzeezSurahUrls[surahNumber];
      if (url == null) {
        throw AudioLicensingException(
          'Surah $surahNumber is not available for reciter \\'$reciterId\\'.',
        );
      }
      return url;
    }
    if (reciterId == 'anas_adam_cc_by_sa') {
      final url = anasAdamSurahUrls[surahNumber];
      if (url == null) {
        throw AudioLicensingException(
          'Surah $surahNumber is not available for reciter \\'$reciterId\\'.',
        );
      }
      return url;
    }
    _assertReciterCleared(reciterId);
    final paddedSurah = surahNumber.toString().padLeft(3, '0');
    return 'https://everyayah.com/data/$reciterId/$paddedSurah.mp3';
  }"""

text = re.sub(
    r"  String _getRemoteAudioUrl\(String reciterId, int surahNumber\) \{.*?\n  \}\n",
    lambda m: new_remote_audio + "\n",
    text,
    flags=re.DOTALL,
)

with open(path, "w", encoding="utf-8") as f:
    f.write(text)

print("Updated _getRemoteAyahUrl and _getRemoteAudioUrl")
