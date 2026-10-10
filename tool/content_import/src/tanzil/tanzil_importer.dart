import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:sqlite3/sqlite3.dart';

import '../pipeline_stage.dart';
import 'tanzil_models.dart';
import 'tanzil_parser.dart';
import 'tanzil_validator.dart';
import 'tanzil_verifier.dart';

/// Complete, fail-closed pipeline importer for Tanzil Arabic Quran data.
class TanzilImporter {
  const TanzilImporter({
    this.parser = const TanzilParser(),
    this.validator = const TanzilValidator(),
    this.verifier = const TanzilVerifier(),
  });

  final TanzilParser parser;
  final TanzilValidator validator;
  final TanzilVerifier verifier;

  /// Runs the full 10-stage Tanzil import pipeline.
  ///
  /// Guarantees:
  /// - Fail-closed: If any validation fails, the output database is never created or overwritten.
  /// - Deterministic: Produces identical database content across executions.
  /// - Provenance preserved: Every religious content item links to the Tanzil [ContentSources] row.
  Future<TanzilImportResult> run({
    String textFilePath = 'tool/content_import/data/quran-uthmani.txt',
    String metaFilePath = 'tool/content_import/data/quran-data.xml',
    String outputDbPath = 'tool/content_import/output/noor.sqlite',
    TanzilSourceInfo? provenance,
    int expectedSurahs = 114,
    int? expectedTotalAyahs = 6236,
    int? expectedJuzs = 30,
    int? expectedPages = 604,
  }) async {
    final effectiveProvenance = provenance ?? TanzilSourceInfo.canonical;

    // Stage 1: Validate input files exist
    final textFile = File(textFilePath);
    final metaFile = File(metaFilePath);

    if (!textFile.existsSync()) {
      throw PipelineValidationError(
        'fetch',
        'Tanzil text file not found at: $textFilePath',
      );
    }
    if (!metaFile.existsSync()) {
      throw PipelineValidationError(
        'fetch',
        'Tanzil metadata file not found at: $metaFilePath',
      );
    }

    // Compute input hashes
    final textBytes = await textFile.readAsBytes();
    final metaBytes = await metaFile.readAsBytes();
    final sha256Text = sha256.convert(textBytes).toString();
    final sha256Meta = sha256.convert(metaBytes).toString();

    final rawText = utf8.decode(textBytes);
    final rawXml = utf8.decode(metaBytes);

    // Stage 2 & 3: Parse and validate structure & metadata
    final metadata = parser.parseMetadataXml(rawXml);
    validator.validateMetadata(
      metadata,
      expectedSurahs: expectedSurahs,
      expectedJuzs: expectedJuzs,
      expectedPages: expectedPages,
    );


    final rawAyahs = parser.parseText(rawText);
    final ayahs = parser.resolveAyahsWithBoundaries(
      rawAyahs: rawAyahs,
      metadata: metadata,
    );
    validator.validateAyahs(
      ayahs,
      metadata,
      expectedTotalAyahs: expectedTotalAyahs,
      expectedSurahCount: expectedSurahs,
    );

    // Stage 4 & 6: Validate licensing & reject missing provenance
    validator.validateProvenance(effectiveProvenance);

    // Stage 9: Write SQLite database atomically
    final outputFile = File(outputDbPath);
    if (!outputFile.parent.existsSync()) {
      outputFile.parent.createSync(recursive: true);
    }

    final tempDbFile = File('$outputDbPath.tmp');
    if (tempDbFile.existsSync()) {
      tempDbFile.deleteSync();
    }

    Database? db;
    try {
      db = sqlite3.open(tempDbFile.path);

      // Enforce foreign keys and initialize schema
      db.execute('PRAGMA foreign_keys = ON;');
      db.execute('PRAGMA user_version = 1;');
      _createSchema(db);

      // Populate database inside a single atomic transaction
      db.execute('BEGIN TRANSACTION;');

      // 1. ContentSources
      final insertSourceStmt = db.prepare(
        'INSERT INTO content_sources '
        '(id, name, source_url, license, attribution_text, license_doc_url, created_at) '
        'VALUES (?, ?, ?, ?, ?, ?, ?);',
      );
      insertSourceStmt.execute([
        1,
        effectiveProvenance.name,
        effectiveProvenance.sourceUrl,
        effectiveProvenance.license,
        effectiveProvenance.attributionText,
        effectiveProvenance.licenseDocUrl,
        effectiveProvenance.importedAt.millisecondsSinceEpoch ~/ 1000,
      ]);
      insertSourceStmt.close();

      // 2. Surahs
      final insertSurahStmt = db.prepare(
        'INSERT INTO surahs '
        '(number, name_arabic, name_transliteration, name_english, ayah_count, revelation_place) '
        'VALUES (?, ?, ?, ?, ?, ?);',
      );
      for (final surah in metadata.surahs) {
        insertSurahStmt.execute([
          surah.index,
          surah.nameArabic,
          surah.nameTransliteration,
          surah.nameEnglish,
          surah.ayas,
          surah.revelationPlace,
        ]);
      }
      insertSurahStmt.close();

      // 3. ReligiousContentItems
      final insertContentStmt = db.prepare(
        'INSERT INTO religious_content_items '
        '(content_id, type, arabic_text, reference, source_id, grade, grading_scholar, content_version, imported_at, verified_at, verification_status) '
        'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?);',
      );
      final importTimestampSec = effectiveProvenance.importedAt.millisecondsSinceEpoch ~/ 1000;
      for (final ayah in ayahs) {
        insertContentStmt.execute([
          ayah.contentId,
          'quranAyah',
          ayah.arabicText,
          ayah.reference,
          1,
          null,
          null,
          effectiveProvenance.contentVersion,
          importTimestampSec,
          importTimestampSec,
          'verified',
        ]);
      }
      insertContentStmt.close();

      // 4. QuranAyahs
      final insertAyahStmt = db.prepare(
        'INSERT INTO quran_ayahs '
        '(content_id, surah_number, ayah_number_in_surah, juz, page) '
        'VALUES (?, ?, ?, ?, ?);',
      );
      for (final ayah in ayahs) {
        insertAyahStmt.execute([
          ayah.contentId,
          ayah.surahNumber,
          ayah.ayahNumberInSurah,
          ayah.juz,
          ayah.page,
        ]);
      }
      insertAyahStmt.close();

      db.execute('COMMIT;');

      // Verify the generated database before publishing
      verifier.verifyDatabase(
        db,
        expectedSurahs: metadata.surahs.length,
        expectedAyahs: ayahs.length,
      );

      db.close();
      db = null;

      // Stage 10: Atomic promote - rename temp file to final output path
      if (outputFile.existsSync()) {
        outputFile.deleteSync();
      }
      tempDbFile.renameSync(outputFile.path);

      // Write content manifest report
      final manifestFile = File('${outputFile.parent.path}/manifest.json');
      final manifestData = {
        'source': effectiveProvenance.name,
        'sourceUrl': effectiveProvenance.sourceUrl,
        'license': effectiveProvenance.license,
        'attributionText': effectiveProvenance.attributionText,
        'licenseDocUrl': effectiveProvenance.licenseDocUrl,
        'contentVersion': effectiveProvenance.contentVersion,
        'sha256Text': sha256Text,
        'sha256Meta': sha256Meta,
        'surahCount': metadata.surahs.length,
        'ayahCount': ayahs.length,
        'generatedAt': effectiveProvenance.importedAt.toIso8601String(),
      };
      manifestFile.writeAsStringSync(
        const JsonEncoder.withIndent('  ').convert(manifestData),
      );

      return TanzilImportResult(
        dbPath: outputFile.path,
        surahCount: metadata.surahs.length,
        ayahCount: ayahs.length,
        sourceName: effectiveProvenance.name,
        license: effectiveProvenance.license,
        sha256Text: sha256Text,
        sha256Meta: sha256Meta,
      );
    } catch (e) {
      db?.close();

      if (tempDbFile.existsSync()) {
        tempDbFile.deleteSync();
      }
      rethrow;
    }
  }

  static void _createSchema(Database db) {
    db.execute('''
      CREATE TABLE IF NOT EXISTS content_sources (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        source_url TEXT NOT NULL,
        license TEXT NOT NULL,
        attribution_text TEXT NOT NULL,
        license_doc_url TEXT NOT NULL,
        created_at INTEGER NOT NULL DEFAULT (strftime('%s', 'now'))
      );

      CREATE TABLE IF NOT EXISTS surahs (
        number INTEGER NOT NULL PRIMARY KEY,
        name_arabic TEXT NOT NULL,
        name_transliteration TEXT NOT NULL,
        name_english TEXT NOT NULL,
        ayah_count INTEGER NOT NULL,
        revelation_place TEXT NOT NULL
      );

      CREATE TABLE IF NOT EXISTS religious_content_items (
        content_id TEXT NOT NULL PRIMARY KEY,
        type TEXT NOT NULL,
        arabic_text TEXT,
        reference TEXT NOT NULL,
        source_id INTEGER NOT NULL REFERENCES content_sources (id),
        grade TEXT,
        grading_scholar TEXT,
        content_version TEXT NOT NULL,
        imported_at INTEGER NOT NULL,
        verified_at INTEGER,
        verification_status TEXT NOT NULL DEFAULT 'unverified'
      );

      CREATE TABLE IF NOT EXISTS quran_ayahs (
        content_id TEXT NOT NULL PRIMARY KEY REFERENCES religious_content_items (content_id),
        surah_number INTEGER NOT NULL REFERENCES surahs (number),
        ayah_number_in_surah INTEGER NOT NULL,
        juz INTEGER NOT NULL,
        page INTEGER NOT NULL,
        UNIQUE (surah_number, ayah_number_in_surah)
      );

      CREATE TABLE IF NOT EXISTS translations (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        content_id TEXT NOT NULL REFERENCES religious_content_items (content_id),
        language_code TEXT NOT NULL,
        translator TEXT NOT NULL,
        translated_text TEXT NOT NULL,
        source_id INTEGER NOT NULL REFERENCES content_sources (id),
        translation_version TEXT NOT NULL,
        last_updated INTEGER NOT NULL,
        UNIQUE (content_id, language_code, translator)
      );

      CREATE TABLE IF NOT EXISTS bookmarks (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        content_id TEXT NOT NULL REFERENCES religious_content_items (content_id),
        created_at INTEGER NOT NULL DEFAULT (strftime('%s', 'now')),
        note TEXT,
        UNIQUE (content_id)
      );

      CREATE TABLE IF NOT EXISTS khatmah_progress (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        started_at INTEGER NOT NULL,
        target_completion_date INTEGER,
        last_read_surah INTEGER,
        last_read_ayah INTEGER,
        completed_at INTEGER
      );

      CREATE TABLE IF NOT EXISTS tasbeeh_counters (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        label TEXT NOT NULL,
        count INTEGER NOT NULL DEFAULT 0,
        target_count INTEGER,
        last_reset_at INTEGER NOT NULL DEFAULT (strftime('%s', 'now'))
      );

      CREATE TABLE IF NOT EXISTS app_settings (
        id INTEGER NOT NULL PRIMARY KEY DEFAULT 1,
        language_code TEXT NOT NULL DEFAULT 'en',
        theme_mode TEXT NOT NULL DEFAULT 'system',
        calculation_method TEXT NOT NULL DEFAULT 'muslim_world_league',
        madhhab TEXT NOT NULL DEFAULT 'shafi',
        manual_adjustment_minutes REAL NOT NULL DEFAULT 0.0
      );

      CREATE TABLE IF NOT EXISTS notification_preferences (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        prayer_name TEXT NOT NULL,
        enabled INTEGER NOT NULL DEFAULT 1,
        offset_minutes INTEGER NOT NULL DEFAULT 0
      );

      CREATE TABLE IF NOT EXISTS downloaded_audio (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        reciter_id TEXT NOT NULL,
        surah_number INTEGER NOT NULL REFERENCES surahs (number),
        local_file_path TEXT NOT NULL,
        file_size_bytes INTEGER NOT NULL,
        downloaded_at INTEGER NOT NULL,
        source_id INTEGER NOT NULL REFERENCES content_sources (id),
        UNIQUE (reciter_id, surah_number)
      );
    ''');
  }
}
