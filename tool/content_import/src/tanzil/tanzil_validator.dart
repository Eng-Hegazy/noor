import '../pipeline_stage.dart';
import 'tanzil_models.dart';

/// Validates Tanzil Quran source content and metadata with fail-closed semantics.
class TanzilValidator {
  const TanzilValidator();

  /// Validates structural integrity of the parsed metadata.
  void validateMetadata(
    TanzilMetadata metadata, {
    int expectedSurahs = 114,
    int? expectedJuzs = 30,
    int? expectedPages = 604,
  }) {
    if (metadata.surahs.length != expectedSurahs) {
      throw PipelineValidationError(
        'validate_metadata',
        'Expected exactly $expectedSurahs surahs in metadata, found ${metadata.surahs.length}',
      );
    }

    final seenIndices = <int>{};
    for (int i = 0; i < metadata.surahs.length; i++) {
      final surah = metadata.surahs[i];
      final expectedIndex = i + 1;

      if (surah.index != expectedIndex) {
        throw PipelineValidationError(
          'validate_metadata',
          'Surah index out of sequence at position $i: expected $expectedIndex, found ${surah.index}',
        );
      }

      if (seenIndices.contains(surah.index)) {
        throw PipelineValidationError(
          'reject_duplicates',
          'Duplicate surah index in metadata: ${surah.index}',
        );
      }
      seenIndices.add(surah.index);

      if (surah.nameArabic.trim().isEmpty) {
        throw PipelineValidationError(
          'validate_metadata',
          'Empty Arabic name for surah ${surah.index}',
        );
      }
      if (surah.nameTransliteration.trim().isEmpty) {
        throw PipelineValidationError(
          'validate_metadata',
          'Empty transliterated name for surah ${surah.index}',
        );
      }
      if (surah.nameEnglish.trim().isEmpty) {
        throw PipelineValidationError(
          'validate_metadata',
          'Empty English name for surah ${surah.index}',
        );
      }
      if (surah.ayas <= 0) {
        throw PipelineValidationError(
          'validate_metadata',
          'Invalid ayah count (${surah.ayas}) for surah ${surah.index}',
        );
      }
      if (surah.revelationPlace != 'meccan' && surah.revelationPlace != 'medinan') {
        throw PipelineValidationError(
          'validate_metadata',
          'Unexpected revelation place "${surah.revelationPlace}" for surah ${surah.index}',
        );
      }
    }

    if (expectedJuzs != null && metadata.juzs.length != expectedJuzs) {
      throw PipelineValidationError(
        'validate_metadata',
        'Expected exactly $expectedJuzs juz entries, found ${metadata.juzs.length}',
      );
    }

    for (int i = 0; i < metadata.juzs.length; i++) {
      final juz = metadata.juzs[i];
      if (juz.index != i + 1) {
        throw PipelineValidationError(
          'validate_metadata',
          'Juz index out of sequence: expected ${i + 1}, found ${juz.index}',
        );
      }
    }

    if (expectedPages != null && metadata.pages.length != expectedPages) {
      throw PipelineValidationError(
        'validate_metadata',
        'Expected exactly $expectedPages page entries, found ${metadata.pages.length}',
      );
    }


    for (int i = 0; i < metadata.pages.length; i++) {
      final page = metadata.pages[i];
      if (page.index != i + 1) {
        throw PipelineValidationError(
          'validate_metadata',
          'Page index out of sequence: expected ${i + 1}, found ${page.index}',
        );
      }
    }
  }

  /// Validates structural integrity, ordering, counts, and completeness of resolved ayahs.
  void validateAyahs(
    List<TanzilAyahRecord> ayahs,
    TanzilMetadata metadata, {
    int? expectedTotalAyahs = 6236,
    int expectedSurahCount = 114,
  }) {
    if (expectedTotalAyahs != null && ayahs.length != expectedTotalAyahs) {
      throw PipelineValidationError(
        'validate_structure',
        'Total ayah count mismatch: expected $expectedTotalAyahs, found ${ayahs.length}',
      );
    }

    // Group ayahs by surah
    final ayahsBySurah = <int, List<TanzilAyahRecord>>{};
    final seenAyahPositions = <String>{};

    int lastSurahNumber = 0;
    int lastAyahNumber = 0;

    for (final ayah in ayahs) {
      final posKey = '${ayah.surahNumber}:${ayah.ayahNumberInSurah}';
      if (seenAyahPositions.contains(posKey)) {
        throw PipelineValidationError(
          'reject_duplicates',
          'Duplicate ayah position detected: $posKey',
          contentId: ayah.contentId,
        );
      }
      seenAyahPositions.add(posKey);

      // Verify ordering
      if (ayah.surahNumber < lastSurahNumber) {
        throw PipelineValidationError(
          'validate_structure',
          'Surahs out of order: surah ${ayah.surahNumber} appeared after surah $lastSurahNumber',
          contentId: ayah.contentId,
        );
      } else if (ayah.surahNumber == lastSurahNumber) {
        if (ayah.ayahNumberInSurah <= lastAyahNumber) {
          throw PipelineValidationError(
            'validate_structure',
            'Ayahs out of order in surah ${ayah.surahNumber}: ayah ${ayah.ayahNumberInSurah} appeared after ayah $lastAyahNumber',
            contentId: ayah.contentId,
          );
        }
        if (ayah.ayahNumberInSurah != lastAyahNumber + 1) {
          throw PipelineValidationError(
            'validate_structure',
            'Missing ayah in surah ${ayah.surahNumber}: expected ${lastAyahNumber + 1}, found ${ayah.ayahNumberInSurah}',
            contentId: ayah.contentId,
          );
        }
      } else {
        // New surah
        if (lastSurahNumber > 0 && ayah.surahNumber != lastSurahNumber + 1) {
          throw PipelineValidationError(
            'validate_structure',
            'Missing surah: expected ${lastSurahNumber + 1}, found ${ayah.surahNumber}',
            contentId: ayah.contentId,
          );
        }
        if (ayah.ayahNumberInSurah != 1) {
          throw PipelineValidationError(
            'validate_structure',
            'First ayah of surah ${ayah.surahNumber} must be 1, found ${ayah.ayahNumberInSurah}',
            contentId: ayah.contentId,
          );
        }
      }

      lastSurahNumber = ayah.surahNumber;
      lastAyahNumber = ayah.ayahNumberInSurah;

      // Verify deterministic IDs and text
      final expectedContentId = 'quran:${ayah.surahNumber}:${ayah.ayahNumberInSurah}';
      if (ayah.contentId != expectedContentId) {
        throw PipelineValidationError(
          'generate_deterministic_ids',
          'Non-deterministic contentId: expected $expectedContentId, found ${ayah.contentId}',
          contentId: ayah.contentId,
        );
      }

      final expectedRef = 'Q${ayah.surahNumber}:${ayah.ayahNumberInSurah}';
      if (ayah.reference != expectedRef) {
        throw PipelineValidationError(
          'validate_references',
          'Invalid reference format: expected $expectedRef, found ${ayah.reference}',
          contentId: ayah.contentId,
        );
      }

      if (ayah.arabicText.trim().isEmpty) {
        throw PipelineValidationError(
          'validate_structure',
          'Empty Arabic text for ayah ${ayah.contentId}',
          contentId: ayah.contentId,
        );
      }

      if (ayah.juz < 1 || ayah.juz > 30) {
        throw PipelineValidationError(
          'validate_structure',
          'Invalid juz ${ayah.juz} for ayah ${ayah.contentId}',
          contentId: ayah.contentId,
        );
      }

      if (ayah.page < 1 || ayah.page > 604) {
        throw PipelineValidationError(
          'validate_structure',
          'Invalid page ${ayah.page} for ayah ${ayah.contentId}',
          contentId: ayah.contentId,
        );
      }

      ayahsBySurah.putIfAbsent(ayah.surahNumber, () => []).add(ayah);
    }

    if (ayahsBySurah.length != expectedSurahCount) {
      throw PipelineValidationError(
        'validate_structure',
        'Expected ayahs for exactly $expectedSurahCount surahs, found ${ayahsBySurah.length}',
      );
    }

    // Verify ayah counts match surah metadata
    for (final meta in metadata.surahs) {
      final surahAyahs = ayahsBySurah[meta.index];
      if (surahAyahs == null) {
        throw PipelineValidationError(
          'validate_structure',
          'No ayahs found for surah ${meta.index} (${meta.nameEnglish})',
        );
      }
      if (surahAyahs.length != meta.ayas) {
        throw PipelineValidationError(
          'validate_structure',
          'Ayah count mismatch for surah ${meta.index} (${meta.nameEnglish}): '
          'metadata declared ${meta.ayas}, parsed ${surahAyahs.length}',
        );
      }
    }
  }

  /// Validates that source licensing metadata is complete and verified.
  void validateProvenance(TanzilSourceInfo provenance) {
    if (provenance.name.trim().isEmpty) {
      throw PipelineValidationError(
        'reject_missing_provenance',
        'Missing source name',
      );
    }
    if (provenance.sourceUrl.trim().isEmpty || !provenance.sourceUrl.startsWith('http')) {
      throw PipelineValidationError(
        'reject_missing_provenance',
        'Invalid source URL: ${provenance.sourceUrl}',
      );
    }
    if (provenance.license.trim().isEmpty) {
      throw PipelineValidationError(
        'reject_missing_provenance',
        'Missing license definition',
      );
    }
    if (provenance.attributionText.trim().isEmpty) {
      throw PipelineValidationError(
        'reject_missing_provenance',
        'Missing attribution text',
      );
    }
    if (provenance.licenseDocUrl.trim().isEmpty || !provenance.licenseDocUrl.startsWith('http')) {
      throw PipelineValidationError(
        'reject_missing_provenance',
        'Invalid license doc URL: ${provenance.licenseDocUrl}',
      );
    }
    if (provenance.contentVersion.trim().isEmpty) {
      throw PipelineValidationError(
        'reject_missing_provenance',
        'Missing content version',
      );
    }
  }
}
