// Data models for the Tanzil Quran content import pipeline.

class TanzilSurahMeta {
  const TanzilSurahMeta({
    required this.index,
    required this.ayas,
    required this.nameArabic,
    required this.nameTransliteration,
    required this.nameEnglish,
    required this.revelationPlace,
  });

  final int index;
  final int ayas;
  final String nameArabic;
  final String nameTransliteration;
  final String nameEnglish;
  final String revelationPlace; // 'meccan' | 'medinan'
}

class TanzilBoundaryEntry {
  const TanzilBoundaryEntry({
    required this.index,
    required this.surah,
    required this.ayah,
  });

  final int index;
  final int surah;
  final int ayah;
}

class TanzilMetadata {
  const TanzilMetadata({
    required this.surahs,
    required this.juzs,
    required this.pages,
  });

  final List<TanzilSurahMeta> surahs;
  final List<TanzilBoundaryEntry> juzs;
  final List<TanzilBoundaryEntry> pages;
}

class TanzilRawAyah {
  const TanzilRawAyah({
    required this.surahNumber,
    required this.ayahNumberInSurah,
    required this.arabicText,
  });

  final int surahNumber;
  final int ayahNumberInSurah;
  final String arabicText;
}

class TanzilAyahRecord {
  const TanzilAyahRecord({
    required this.contentId,
    required this.surahNumber,
    required this.ayahNumberInSurah,
    required this.arabicText,
    required this.reference,
    required this.juz,
    required this.page,
  });

  final String contentId;
  final int surahNumber;
  final int ayahNumberInSurah;
  final String arabicText;
  final String reference;
  final int juz;
  final int page;
}

class TanzilSourceInfo {
  const TanzilSourceInfo({
    required this.name,
    required this.sourceUrl,
    required this.license,
    required this.attributionText,
    required this.licenseDocUrl,
    required this.contentVersion,
    required this.importedAt,
  });

  final String name;
  final String sourceUrl;
  final String license;
  final String attributionText;
  final String licenseDocUrl;
  final String contentVersion;
  final DateTime importedAt;

  static final TanzilSourceInfo canonical = TanzilSourceInfo(
    name: 'Tanzil Project',
    sourceUrl: 'https://tanzil.net',
    license: 'CC BY 3.0',
    attributionText: 'Arabic text: Tanzil Project (tanzil.net)',
    licenseDocUrl: 'https://tanzil.net/docs/text_license',
    contentVersion: 'tanzil-uthmani-1.1',
    // February 2021: Version 1.1 published date, constant for byte-level determinism.
    importedAt: DateTime.utc(2021, 2, 1, 0, 0, 0),
  );
}

class TanzilImportResult {
  const TanzilImportResult({
    required this.dbPath,
    required this.surahCount,
    required this.ayahCount,
    required this.sourceName,
    required this.license,
    required this.sha256Text,
    required this.sha256Meta,
  });

  final String dbPath;
  final int surahCount;
  final int ayahCount;
  final String sourceName;
  final String license;
  final String sha256Text;
  final String sha256Meta;
}
