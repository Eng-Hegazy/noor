import re

path = "c:/noor3/noor-flutter-scaffold-fixed/noor/lib/services/audio/default_audio_provider.dart"
with open(path, "r", encoding="utf-8") as f:
    text = f.read()

# 1. Update unverified reciters to include all 4
new_unverified = """  static const Reciter husaryReciter = Reciter(
    id: 'husary',
    name: 'Mahmoud Khalil Al-Husary',
    nameArabic: 'محمود خليل الحصري (مرتل)',
    sourceName: 'Egyptian State Radio (Unverified Rights - Pending Clearance)',
    sourceAttributionUrl: 'https://everyayah.com/data/Husary_128kbps/',
    quality: '128 kbps',
    estimatedSizeMb: 1100,
    supportsAyahPlayback: true,
  );

  static const Reciter minshawyReciter = Reciter(
    id: 'minshawy',
    name: 'Mohamed Siddiq Al-Minshawi',
    nameArabic: 'محمد صديق المنشاوي (مرتل)',
    sourceName: 'Egyptian State Radio (Unverified Rights - Pending Clearance)',
    sourceAttributionUrl: 'https://everyayah.com/data/Minshawy_Murattal_128kbps/',
    quality: '128 kbps',
    estimatedSizeMb: 1100,
    supportsAyahPlayback: true,
  );

  static const Reciter abdulbasetReciter = Reciter(
    id: 'abdulbaset',
    name: 'AbdulBaset AbdulSamad',
    nameArabic: 'عبد الباسط عبد الصمد (مرتل)',
    sourceName: 'Egyptian State Radio (Unverified Rights - Pending Clearance)',
    sourceAttributionUrl: 'https://everyayah.com/data/Abdul_Basit_Murattal_192kbps/',
    quality: '192 kbps',
    estimatedSizeMb: 1200,
    supportsAyahPlayback: true,
  );

  static const Reciter alafasyReciter = Reciter(
    id: 'alafasy',
    name: 'Mishary Rashid Alafasy',
    nameArabic: 'مشاري راشد العفاسي',
    sourceName: 'EveryAyah (Unverified Rights - Pending Clearance)',
    sourceAttributionUrl: 'https://everyayah.com/data/Alafasy_128kbps/',
    quality: '128 kbps',
    estimatedSizeMb: 1100,
    supportsAyahPlayback: true,
  );

  static const List<Reciter> unverifiedRecitersPendingClearance = [
    husaryReciter,
    minshawyReciter,
    abdulbasetReciter,
    alafasyReciter,
  ];"""

text = re.sub(
    r"  static const Reciter husaryReciter = Reciter\(.*?unverifiedRecitersPendingClearance = \[.*?\];",
    lambda m: new_unverified,
    text,
    flags=re.DOTALL,
)

# 2. Update getAyahAudioUrl check for supportsAyahPlayback
new_get_ayah = """  @override
  Future<String> getAyahAudioUrl({
    required String reciterId,
    required int surahNumber,
    required int ayahNumber,
  }) async {
    _assertReciterCleared(reciterId);
    final reciter = _clearedReciters.firstWhere((r) => r.id == reciterId);
    if (!reciter.supportsAyahPlayback) {
      throw AudioLicensingException(
        'Reciter \\'$reciterId\\' does not support individual verse playback. '
        'Verified recordings for this reciter are available at continuous surah level.',
      );
    }
    final localFile = await _getLocalAyahFile(reciterId, surahNumber, ayahNumber);
    if (localFile.existsSync() && localFile.lengthSync() > 0) {
      return localFile.path;
    }
    return _getRemoteAyahUrl(reciterId, surahNumber, ayahNumber);
  }"""

text = re.sub(
    r"  @override\s+Future<String> getAyahAudioUrl\(\{.*?\}\) async \{.*?\n  \}\n",
    lambda m: new_get_ayah + "\n",
    text,
    flags=re.DOTALL,
)

# 3. Update _getRemoteAyahUrl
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
    final s = surahNumber.toString().padLeft(3, '0');
    final a = ayahNumber.toString().padLeft(3, '0');
    if (reciterId == 'husary') {
      return 'https://everyayah.com/data/Husary_128kbps/$s$a.mp3';
    }
    if (reciterId == 'alafasy') {
      return 'https://everyayah.com/data/Alafasy_128kbps/$s$a.mp3';
    }
    if (reciterId == 'abdulbaset') {
      return 'https://everyayah.com/data/Abdul_Basit_Murattal_192kbps/$s$a.mp3';
    }
    if (reciterId == 'minshawy') {
      return 'https://everyayah.com/data/Minshawy_Murattal_128kbps/$s$a.mp3';
    }
    throw AudioLicensingException(
      'Reciter \\'$reciterId\\' does not support individual verse playback. '
      'Verified recordings for this reciter are available at continuous surah level.',
    );
  }"""

text = re.sub(
    r"  String _getRemoteAyahUrl\(String reciterId, int surahNumber, int ayahNumber\) \{.*?\n  \}\n",
    lambda m: new_remote_ayah + "\n",
    text,
    flags=re.DOTALL,
)

with open(path, "w", encoding="utf-8") as f:
    f.write(text)

print("Applied 3 fixes to default_audio_provider.dart")
