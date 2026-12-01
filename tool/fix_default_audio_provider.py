import re

path = "c:/noor3/noor-flutter-scaffold-fixed/noor/lib/services/audio/default_audio_provider.dart"
with open(path, "r", encoding="utf-8") as f:
    text = f.read()

# 1. Ensure imports
if "import 'anas_adam_catalog.dart';" not in text:
    text = text.replace(
        "import 'aaqib_azeez_catalog.dart';",
        "import 'aaqib_azeez_catalog.dart';\nimport 'anas_adam_catalog.dart';",
    )

# 2. Remove AudioLicensingException duplicate definition
duplicate_exc = """/// Exception thrown when audio streaming or download is requested for a reciter
/// whose redistribution rights have not been documented and cleared.
class AudioLicensingException implements Exception {
  const AudioLicensingException(this.message);
  final String message;

  @override
  String toString() => 'AudioLicensingException: $message';
}"""
text = text.replace(duplicate_exc, "")

# 3. Add husaryReciter, alafasyReciter, anasAdamReciter, aaqibAzeezReciter definitions
old_reciters_block = """  static const List<Reciter> unverifiedRecitersPendingClearance = [
    Reciter(
      id: 'husary',
      name: 'Mahmoud Khalil Al-Husary',
      nameArabic: 'محمود خليل الحصري (مرتل)',
      sourceName: 'Egyptian State Radio (Unverified Rights - Pending Clearance)',
      sourceAttributionUrl: 'https://everyayah.com/data/Husary_128kbps/',
      quality: '128 kbps',
      estimatedSizeMb: 1100,
    ),
    Reciter(
      id: 'alafasy',
      name: 'Mishary Rashid Alafasy',
      nameArabic: 'مشاري راشد العفاسي',
      sourceName: 'EveryAyah (Unverified Rights - Pending Clearance)',
      sourceAttributionUrl: 'https://everyayah.com/data/Alafasy_128kbps/',
      quality: '128 kbps',
      estimatedSizeMb: 1100,
    ),
  ];"""

new_reciters_block = """  static const Reciter husaryReciter = Reciter(
    id: 'husary',
    name: 'Mahmoud Khalil Al-Husary',
    nameArabic: 'محمود خليل الحصري (مرتل)',
    sourceName: 'Egyptian State Radio (Unverified Rights - Pending Clearance)',
    sourceAttributionUrl: 'https://everyayah.com/data/Husary_128kbps/',
    quality: '128 kbps',
    estimatedSizeMb: 1100,
  );

  static const Reciter alafasyReciter = Reciter(
    id: 'alafasy',
    name: 'Mishary Rashid Alafasy',
    nameArabic: 'مشاري راشد العفاسي',
    sourceName: 'EveryAyah (Unverified Rights - Pending Clearance)',
    sourceAttributionUrl: 'https://everyayah.com/data/Alafasy_128kbps/',
    quality: '128 kbps',
    estimatedSizeMb: 1100,
  );

  static const List<Reciter> unverifiedRecitersPendingClearance = [
    husaryReciter,
    alafasyReciter,
  ];

  static const Reciter aaqibAzeezReciter = Reciter(
    id: 'aaqib_azeez_cc0',
    name: 'Aaqib Azeez (CC0 & CC BY-SA 4.0)',
    nameArabic: 'عاقب عزيز (مرتل - مشاع إبداعي)',
    sourceName: 'Wikimedia Commons (User: Atcovi)',
    sourceAttributionUrl: 'https://commons.wikimedia.org/wiki/Category:Recitations_of_the_Qur%27an_by_Aaqib_Azeez',
    quality: 'VBR MP3 (Public Domain & CC BY-SA)',
    estimatedSizeMb: 1150,
    isPartialCollection: false,
    availableSurahs: AaqibAzeezCatalog.availableSurahs,
    defaultLicense: 'CC0 1.0 Universal / CC BY-SA 4.0',
    defaultLicenseUrl: 'https://creativecommons.org/publicdomain/zero/1.0/',
    surahLicenses: AaqibAzeezCatalog.surahLicenses,
    surahLicenseUrls: AaqibAzeezCatalog.surahLicenseUrls,
    supportsAyahPlayback: false,
    supportsFullSurahPlayback: true,
  );

  static const Map<int, String> aaqibAzeezSurahUrls = AaqibAzeezCatalog.surahUrls;

  static const Reciter anasAdamReciter = Reciter(
    id: 'anas_adam_cc_by_sa',
    name: 'Anas Adam (CC BY-SA 4.0)',
    nameArabic: 'أنس آدم (مرتل - رخصة المشاع الإبداعي)',
    sourceName: 'Wikimedia Commons (User: Anasskoko)',
    sourceAttributionUrl: 'https://commons.wikimedia.org/wiki/Category:Recitations_of_the_Qur%27an_by_Anas_Adam',
    quality: 'OGG Vorbis (CC BY-SA 4.0)',
    estimatedSizeMb: 45,
    isPartialCollection: true,
    availableSurahs: AnasAdamCatalog.availableSurahs,
    defaultLicense: AnasAdamCatalog.defaultLicense,
    defaultLicenseUrl: AnasAdamCatalog.defaultLicenseUrl,
    supportsAyahPlayback: false,
    supportsFullSurahPlayback: true,
  );

  static const Map<int, String> anasAdamSurahUrls = AnasAdamCatalog.surahUrls;"""

# Replace old reciters block
if old_reciters_block in text:
    text = text.replace(old_reciters_block, new_reciters_block)
    print("Replaced unverifiedRecitersPendingClearance block")
else:
    print("WARNING: old_reciters_block not found directly, checking regex")

# Also remove old duplicate aaqibAzeezReciter definition if present
old_aaqib = re.search(r'  static const Reciter aaqibAzeezReciter = Reciter\(.*?surahLicenses: \{.*?\}\,\s+\);', text, re.DOTALL)
if old_aaqib:
    text = text.replace(old_aaqib.group(0), "")
    print("Removed duplicate hardcoded aaqibAzeezReciter")

with open(path, "w", encoding="utf-8") as f:
    f.write(text)

print("Finished updating default_audio_provider.dart")
