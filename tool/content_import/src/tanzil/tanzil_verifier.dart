import 'package:sqlite3/sqlite3.dart';

import '../pipeline_stage.dart';

/// Verifies database integrity, foreign keys, row counts, and sample content
/// against the produced SQLite seed database.
class TanzilVerifier {
  const TanzilVerifier();

  /// Runs all post-generation verification checks against [db].
  void verifyDatabase(
    Database db, {
    int expectedSurahs = 114,
    int expectedAyahs = 6236,
  }) {
    // 1. PRAGMA integrity_check
    final integrityRows = db.select('PRAGMA integrity_check;');
    final integrityResult = integrityRows.first.values.first as String;
    if (integrityResult.toLowerCase() != 'ok') {
      throw PipelineValidationError(
        'write_sqlite',
        'SQLite integrity check failed: $integrityResult',
      );
    }

    // 2. PRAGMA foreign_key_check
    final fkRows = db.select('PRAGMA foreign_key_check;');
    if (fkRows.isNotEmpty) {
      throw PipelineValidationError(
        'write_sqlite',
        'Foreign key violations detected: ${fkRows.length} violations found',
      );
    }

    // 3. ContentSources row count and fields
    final sourceRows = db.select('SELECT id, name, source_url, license FROM content_sources;');
    if (sourceRows.length != 1) {
      throw PipelineValidationError(
        'write_sqlite',
        'Expected exactly 1 ContentSources record, found ${sourceRows.length}',
      );
    }
    final source = sourceRows.first;
    if (source['name'] != 'Tanzil Project') {
      throw PipelineValidationError(
        'write_sqlite',
        'Unexpected ContentSources name: ${source['name']}',
      );
    }

    // 4. Surahs count
    final surahCountRows = db.select('SELECT COUNT(*) AS count FROM surahs;');
    final actualSurahCount = surahCountRows.first['count'] as int;
    if (actualSurahCount != expectedSurahs) {
      throw PipelineValidationError(
        'write_sqlite',
        'Expected $expectedSurahs surahs in database, found $actualSurahCount',
      );
    }

    // 5. QuranAyahs and ReligiousContentItems counts
    final ayahCountRows = db.select('SELECT COUNT(*) AS count FROM quran_ayahs;');
    final actualAyahCount = ayahCountRows.first['count'] as int;
    if (actualAyahCount != expectedAyahs) {
      throw PipelineValidationError(
        'write_sqlite',
        'Expected $expectedAyahs QuranAyahs in database, found $actualAyahCount',
      );
    }

    final contentCountRows = db.select(
      "SELECT COUNT(*) AS count FROM religious_content_items WHERE type = 'quranAyah';",
    );
    final actualContentCount = contentCountRows.first['count'] as int;
    if (actualContentCount != expectedAyahs) {
      throw PipelineValidationError(
        'write_sqlite',
        'Expected $expectedAyahs ReligiousContentItems in database, found $actualContentCount',
      );
    }

    // 6. Check for duplicate positions
    final duplicateRows = db.select(
      'SELECT surah_number, ayah_number_in_surah, COUNT(*) AS count '
      'FROM quran_ayahs '
      'GROUP BY surah_number, ayah_number_in_surah '
      'HAVING count > 1;',
    );
    if (duplicateRows.isNotEmpty) {
      throw PipelineValidationError(
        'reject_duplicates',
        'Duplicate ayah positions found in database: ${duplicateRows.length}',
      );
    }

    // 7. Check for orphans
    final orphanAyahs = db.select(
      'SELECT COUNT(*) AS count FROM quran_ayahs q '
      'LEFT JOIN religious_content_items r ON q.content_id = r.content_id '
      'WHERE r.content_id IS NULL;',
    );
    if ((orphanAyahs.first['count'] as int) > 0) {
      throw PipelineValidationError(
        'validate_references',
        'Orphaned QuranAyahs rows detected with no matching ReligiousContentItems',
      );
    }

    final unlinkedSources = db.select(
      'SELECT COUNT(*) AS count FROM religious_content_items r '
      'LEFT JOIN content_sources s ON r.source_id = s.id '
      'WHERE s.id IS NULL;',
    );
    if ((unlinkedSources.first['count'] as int) > 0) {
      throw PipelineValidationError(
        'reject_missing_provenance',
        'ReligiousContentItems rows detected with invalid source_id',
      );
    }

    // 8. Spot-check first and last ayah of select surahs if full dataset
    if (expectedSurahs == 114 && expectedAyahs == 6236) {
      _verifySpotCheck(
        db,
        surah: 1,
        ayah: 1,
        expectedContentId: 'quran:1:1',
        textContains: 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
        expectedJuz: 1,
        expectedPage: 1,
      );
      _verifySpotCheck(
        db,
        surah: 1,
        ayah: 7,
        expectedContentId: 'quran:1:7',
        textContains: 'ٱلضَّآلِّينَ',
        expectedJuz: 1,
        expectedPage: 1,
      );
      _verifySpotCheck(
        db,
        surah: 2,
        ayah: 1,
        expectedContentId: 'quran:2:1',
        textContains: 'الٓمٓ',
        expectedJuz: 1,
        expectedPage: 2,
      );
      _verifySpotCheck(
        db,
        surah: 2,
        ayah: 255,
        expectedContentId: 'quran:2:255',
        textContains: 'ٱللَّهُ لَآ إِلَٰهَ إِلَّا هُوَ ٱلْحَىُّ ٱلْقَيُّومُ',
        expectedJuz: 3,
        expectedPage: 42,
      );
      _verifySpotCheck(
        db,
        surah: 114,
        ayah: 6,
        expectedContentId: 'quran:114:6',
        textContains: 'مِنَ ٱلْجِنَّةِ وَٱلنَّاسِ',
        expectedJuz: 30,
        expectedPage: 604,
      );
    }
  }

  static void _verifySpotCheck(
    Database db, {
    required int surah,
    required int ayah,
    required String expectedContentId,
    required String textContains,
    required int expectedJuz,
    required int expectedPage,
  }) {
    final rows = db.select(
      'SELECT q.content_id, q.juz, q.page, r.arabic_text, r.verification_status '
      'FROM quran_ayahs q '
      'JOIN religious_content_items r ON q.content_id = r.content_id '
      'WHERE q.surah_number = ? AND q.ayah_number_in_surah = ?;',
      [surah, ayah],
    );

    if (rows.isEmpty) {
      throw PipelineValidationError(
        'validate_structure',
        'Spot check failed: Ayah $surah:$ayah not found in database',
      );
    }

    final row = rows.first;
    if (row['content_id'] != expectedContentId) {
      throw PipelineValidationError(
        'generate_deterministic_ids',
        'Spot check contentId mismatch at $surah:$ayah: expected $expectedContentId, got ${row['content_id']}',
      );
    }

    final text = row['arabic_text'] as String;
    if (!text.contains(textContains)) {
      throw PipelineValidationError(
        'validate_structure',
        'Spot check text mismatch at $surah:$ayah: expected text to contain "$textContains", got "$text"',
      );
    }

    if (row['juz'] != expectedJuz) {
      throw PipelineValidationError(
        'validate_structure',
        'Spot check juz mismatch at $surah:$ayah: expected $expectedJuz, got ${row['juz']}',
      );
    }

    if (row['page'] != expectedPage) {
      throw PipelineValidationError(
        'validate_structure',
        'Spot check page mismatch at $surah:$ayah: expected $expectedPage, got ${row['page']}',
      );
    }
  }
}
