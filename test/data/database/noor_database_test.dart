import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/data/database/drift/noor_database.dart';

/// Verifies the schema actually creates cleanly and that the
/// foreign-key pragma from MigrationStrategy.beforeOpen is honored — a
/// basic but real check, not a placeholder that always passes.
///
/// NOT YET RUN in this environment (no Flutter/Dart SDK available in
/// this container) — see the accompanying report for what "written but
/// unverified" means here.
void main() {
  late NoorDatabase db;

  setUp(() {
    db = NoorDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('database opens and creates all tables without error', () async {
    final tables = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table'",
        )
        .get();
    final names = tables.map((r) => r.data['name'] as String).toSet();

    for (final expected in [
      'content_sources',
      'religious_content_items',
      'translations',
      'surahs',
      'quran_ayahs',
      'bookmarks',
      'khatmah_progress',
      'tasbeeh_counters',
      'app_settings',
      'notification_preferences',
      'downloaded_audio',
    ]) {
      expect(
        names.contains(expected),
        isTrue,
        reason: 'expected table "$expected" to exist after migration',
      );
    }
  });

  test('foreign key enforcement is on', () async {
    final result = await db.customSelect('PRAGMA foreign_keys').getSingle();
    expect(result.data['foreign_keys'], 1);
  });

  test('inserting a religious_content row without a valid source_id fails',
      () async {
    // Foreign key to content_sources with no matching row 999 should be
    // rejected, not silently accepted — this is the actual provenance
    // guarantee the schema is supposed to provide.
    expect(
      () => db.customStatement(
        'INSERT INTO religious_content_items '
        '(content_id, type, reference, source_id, content_version, imported_at, verification_status) '
        "VALUES ('quran:1:1', 'quranAyah', 'Q1:1', 999, 'v1', '2026-01-01', 'unverified')",
      ),
      throwsA(anything),
    );
  });

  test('rejects duplicate QuranAyahs positions (surahNumber, ayahNumberInSurah)',
      () async {
    // 1. Seed required source & surah
    await db.customStatement(
      'INSERT INTO content_sources '
      '(id, name, source_url, license, attribution_text, license_doc_url) '
      "VALUES (1, 'Tanzil Project', 'https://tanzil.net', 'CC BY 3.0', 'Tanzil', 'https://tanzil.net/docs/license')",
    );
    await db.customStatement(
      'INSERT INTO surahs '
      '(number, name_arabic, name_transliteration, name_english, ayah_count, revelation_place) '
      "VALUES (1, 'الفاتحة', 'Al-Fatihah', 'The Opening', 7, 'meccan')",
    );

    // 2. Seed two distinct religious content rows
    await db.customStatement(
      'INSERT INTO religious_content_items '
      '(content_id, type, reference, source_id, content_version, imported_at, verification_status) '
      "VALUES ('quran:1:1:a', 'quranAyah', 'Q1:1', 1, 'v1', '2026-01-01', 'verified')",
    );
    await db.customStatement(
      'INSERT INTO religious_content_items '
      '(content_id, type, reference, source_id, content_version, imported_at, verification_status) '
      "VALUES ('quran:1:1:b', 'quranAyah', 'Q1:1', 1, 'v1', '2026-01-01', 'verified')",
    );

    // 3. First ayah at Surah 1 Ayah 1 succeeds
    await db.customStatement(
      'INSERT INTO quran_ayahs (content_id, surah_number, ayah_number_in_surah, juz, page) '
      "VALUES ('quran:1:1:a', 1, 1, 1, 1)",
    );

    // 4. Second ayah at identical (surah_number, ayah_number_in_surah) must be rejected
    expect(
      () => db.customStatement(
        'INSERT INTO quran_ayahs (content_id, surah_number, ayah_number_in_surah, juz, page) '
        "VALUES ('quran:1:1:b', 1, 1, 1, 1)",
      ),
      throwsA(anything),
    );
  });

  test('rejects duplicate DownloadedAudio entries (reciterId, surahNumber)',
      () async {
    // 1. Seed required source & surah
    await db.customStatement(
      'INSERT INTO content_sources '
      '(id, name, source_url, license, attribution_text, license_doc_url) '
      "VALUES (1, 'King Fahd Complex', 'https://qurancomplex.gov.sa', 'Permission', 'KFC', 'https://qurancomplex.gov.sa')",
    );
    await db.customStatement(
      'INSERT INTO surahs '
      '(number, name_arabic, name_transliteration, name_english, ayah_count, revelation_place) '
      "VALUES (1, 'الفاتحة', 'Al-Fatihah', 'The Opening', 7, 'meccan')",
    );

    // 2. First download record succeeds
    await db.customStatement(
      'INSERT INTO downloaded_audio '
      '(reciter_id, surah_number, local_file_path, file_size_bytes, downloaded_at, source_id) '
      "VALUES ('reciter_alafasy', 1, '/audio/001.mp3', 1048576, '2026-01-01', 1)",
    );

    // 3. Duplicate download record for same reciter + surah must be rejected
    expect(
      () => db.customStatement(
        'INSERT INTO downloaded_audio '
        '(reciter_id, surah_number, local_file_path, file_size_bytes, downloaded_at, source_id) '
        "VALUES ('reciter_alafasy', 1, '/audio/001_dup.mp3', 2097152, '2026-01-02', 1)",
      ),
      throwsA(anything),
    );
  });
}

