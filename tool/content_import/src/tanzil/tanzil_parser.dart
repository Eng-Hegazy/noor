import '../pipeline_stage.dart';
import 'tanzil_models.dart';

/// Pure parser for Tanzil Quran text and metadata files.
class TanzilParser {
  const TanzilParser();

  /// Parses Tanzil's `quran-data.xml` into structured [TanzilMetadata].
  TanzilMetadata parseMetadataXml(String xmlContent) {
    if (xmlContent.trim().isEmpty) {
      throw PipelineValidationError(
        'validate_structure',
        'quran-data.xml content is empty',
      );
    }

    final surahs = <TanzilSurahMeta>[];
    final juzs = <TanzilBoundaryEntry>[];
    final pages = <TanzilBoundaryEntry>[];

    // Parse <sura .../>
    final suraRegex = RegExp(r'<sura\s+([^>]+?)\s*/>');
    for (final match in suraRegex.allMatches(xmlContent)) {
      final attrs = _parseAttributes(match.group(1)!);
      final indexStr = attrs['index'];
      final ayasStr = attrs['ayas'];
      final nameArabic = attrs['name'];
      final nameTranslit = attrs['tname'];
      final nameEnglish = attrs['ename'];
      final type = attrs['type'];

      if (indexStr == null ||
          ayasStr == null ||
          nameArabic == null ||
          nameTranslit == null ||
          nameEnglish == null ||
          type == null) {
        throw PipelineValidationError(
          'validate_metadata',
          'Incomplete <sura> attributes: ${match.group(0)}',
        );
      }

      final index = int.tryParse(indexStr);
      final ayas = int.tryParse(ayasStr);
      if (index == null || ayas == null) {
        throw PipelineValidationError(
          'validate_metadata',
          'Invalid integer in <sura> attributes: ${match.group(0)}',
        );
      }

      surahs.add(
        TanzilSurahMeta(
          index: index,
          ayas: ayas,
          nameArabic: nameArabic,
          nameTransliteration: nameTranslit,
          nameEnglish: nameEnglish,
          revelationPlace: type.toLowerCase(),
        ),
      );
    }

    // Parse <juz .../>
    final juzRegex = RegExp(r'<juz\s+([^>]+?)\s*/>');
    for (final match in juzRegex.allMatches(xmlContent)) {
      final attrs = _parseAttributes(match.group(1)!);
      final index = int.tryParse(attrs['index'] ?? '');
      final sura = int.tryParse(attrs['sura'] ?? '');
      final aya = int.tryParse(attrs['aya'] ?? '');
      if (index == null || sura == null || aya == null) {
        throw PipelineValidationError(
          'validate_metadata',
          'Invalid <juz> entry: ${match.group(0)}',
        );
      }
      juzs.add(TanzilBoundaryEntry(index: index, surah: sura, ayah: aya));
    }

    // Parse <page .../>
    final pageRegex = RegExp(r'<page\s+([^>]+?)\s*/>');
    for (final match in pageRegex.allMatches(xmlContent)) {
      final attrs = _parseAttributes(match.group(1)!);
      final index = int.tryParse(attrs['index'] ?? '');
      final sura = int.tryParse(attrs['sura'] ?? '');
      final aya = int.tryParse(attrs['aya'] ?? '');
      if (index == null || sura == null || aya == null) {
        throw PipelineValidationError(
          'validate_metadata',
          'Invalid <page> entry: ${match.group(0)}',
        );
      }
      pages.add(TanzilBoundaryEntry(index: index, surah: sura, ayah: aya));
    }

    return TanzilMetadata(
      surahs: List.unmodifiable(surahs),
      juzs: List.unmodifiable(juzs),
      pages: List.unmodifiable(pages),
    );
  }

  /// Parses Tanzil's `quran-uthmani.txt` (format `surah|ayah|text`) into raw ayahs.
  List<TanzilRawAyah> parseText(String rawText) {
    if (rawText.trim().isEmpty) {
      throw PipelineValidationError(
        'validate_structure',
        'Tanzil text source is empty',
      );
    }

    final lines = rawText.split(RegExp(r'\r?\n'));
    final ayahs = <TanzilRawAyah>[];

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].trim();
      // Skip comments and blank lines
      if (line.isEmpty || line.startsWith('#')) {
        continue;
      }

      final parts = line.split('|');
      if (parts.length != 3) {
        throw PipelineValidationError(
          'validate_structure',
          'Malformed line ${i + 1} (expected surah|ayah|text): "$line"',
        );
      }

      final surahNumber = int.tryParse(parts[0].trim());
      final ayahNumberInSurah = int.tryParse(parts[1].trim());
      final arabicText = parts[2].trim();

      if (surahNumber == null || surahNumber <= 0) {
        throw PipelineValidationError(
          'validate_structure',
          'Invalid surah number on line ${i + 1}: "${parts[0]}"',
        );
      }

      if (ayahNumberInSurah == null || ayahNumberInSurah <= 0) {
        throw PipelineValidationError(
          'validate_structure',
          'Invalid ayah number on line ${i + 1}: "${parts[1]}"',
        );
      }

      if (arabicText.isEmpty) {
        throw PipelineValidationError(
          'validate_structure',
          'Empty Arabic text on line ${i + 1} for $surahNumber:$ayahNumberInSurah',
        );
      }

      ayahs.add(
        TanzilRawAyah(
          surahNumber: surahNumber,
          ayahNumberInSurah: ayahNumberInSurah,
          arabicText: arabicText,
        ),
      );
    }

    return List.unmodifiable(ayahs);
  }

  /// Resolves each raw ayah against metadata boundaries to compute `juz` and `page`,
  /// generating deterministic `contentId` and `reference`.
  List<TanzilAyahRecord> resolveAyahsWithBoundaries({
    required List<TanzilRawAyah> rawAyahs,
    required TanzilMetadata metadata,
  }) {
    final records = <TanzilAyahRecord>[];

    int juzIndex = 0;
    int pageIndex = 0;

    for (final raw in rawAyahs) {
      // Advance juz pointer if current ayah has reached or passed the next juz boundary
      while (juzIndex + 1 < metadata.juzs.length) {
        final nextJuz = metadata.juzs[juzIndex + 1];
        if (_isAtOrAfter(raw.surahNumber, raw.ayahNumberInSurah, nextJuz.surah, nextJuz.ayah)) {
          juzIndex++;
        } else {
          break;
        }
      }

      // Advance page pointer if current ayah has reached or passed the next page boundary
      while (pageIndex + 1 < metadata.pages.length) {
        final nextPage = metadata.pages[pageIndex + 1];
        if (_isAtOrAfter(raw.surahNumber, raw.ayahNumberInSurah, nextPage.surah, nextPage.ayah)) {
          pageIndex++;
        } else {
          break;
        }
      }

      final resolvedJuz = metadata.juzs.isNotEmpty ? metadata.juzs[juzIndex].index : 1;
      final resolvedPage = metadata.pages.isNotEmpty ? metadata.pages[pageIndex].index : 1;

      records.add(
        TanzilAyahRecord(
          contentId: 'quran:${raw.surahNumber}:${raw.ayahNumberInSurah}',
          surahNumber: raw.surahNumber,
          ayahNumberInSurah: raw.ayahNumberInSurah,
          arabicText: raw.arabicText,
          reference: 'Q${raw.surahNumber}:${raw.ayahNumberInSurah}',
          juz: resolvedJuz,
          page: resolvedPage,
        ),
      );
    }

    return List.unmodifiable(records);
  }

  static bool _isAtOrAfter(int surahA, int ayahA, int surahB, int ayahB) {
    if (surahA > surahB) return true;
    if (surahA == surahB && ayahA >= ayahB) return true;
    return false;
  }

  static Map<String, String> _parseAttributes(String raw) {
    final result = <String, String>{};
    final attrRegex = RegExp(r'([a-zA-Z_]+)="([^"]*)"');
    for (final match in attrRegex.allMatches(raw)) {
      result[match.group(1)!] = match.group(2)!;
    }
    return result;
  }
}
