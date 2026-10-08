import 'package:drift/drift.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../content_providers/quran_content_provider.dart';
import '../database/drift/noor_database.dart';
import '../../domain/entities/ayah.dart';
import '../../domain/entities/content_provenance.dart';
import '../../domain/entities/translation.dart';

/// Reads Qur'an content from the local database and implements
/// [QuranContentProvider]. This is the *only* concrete implementation
/// features should ever be wired to — swapping the underlying source
/// (e.g. re-importing from a different verified edition) means changing
/// the content pipeline's output, not this class's call sites.
class DatabaseQuranRepository implements QuranContentProvider {
  DatabaseQuranRepository(this._db);

  final NoorDatabase _db;
  Map<int, List<TranslationText>>? _cachedTranslations;

  @override
  Future<List<Ayah>> getSurah(int surahNumber) async {
    final query = _db.select(_db.quranAyahs).join([
      innerJoin(
        _db.religiousContentItems,
        _db.religiousContentItems.contentId.equalsExp(
          _db.quranAyahs.contentId,
        ),
      ),
      innerJoin(
        _db.contentSources,
        _db.contentSources.id.equalsExp(
          _db.religiousContentItems.sourceId,
        ),
      ),
    ])
      ..where(_db.quranAyahs.surahNumber.equals(surahNumber))
      ..orderBy([OrderingTerm.asc(_db.quranAyahs.ayahNumberInSurah)]);

    final rows = await query.get();
    return rows.map(_rowToAyah).toList(growable: false);
  }

  @override
  Future<Ayah> getAyah(int surahNumber, int ayahNumberInSurah) async {
    final query = _db.select(_db.quranAyahs).join([
      innerJoin(
        _db.religiousContentItems,
        _db.religiousContentItems.contentId.equalsExp(
          _db.quranAyahs.contentId,
        ),
      ),
      innerJoin(
        _db.contentSources,
        _db.contentSources.id.equalsExp(
          _db.religiousContentItems.sourceId,
        ),
      ),
    ])
      ..where(
        _db.quranAyahs.surahNumber.equals(surahNumber) &
            _db.quranAyahs.ayahNumberInSurah.equals(ayahNumberInSurah),
      );

    final row = await query.getSingle();
    return _rowToAyah(row);
  }

  @override
  Future<List<TranslationText>> getTranslationsForSurah(
    int surahNumber,
    String languageCode,
  ) async {
    if (_cachedTranslations == null) {
      final map = <int, List<TranslationText>>{};
      try {
        final content = await rootBundle
            .loadString('assets/database/en.sahih.txt')
            .timeout(const Duration(milliseconds: 300));
        final lines = content.split('\n');
        for (final line in lines) {
          final trimmed = line.trim();
          if (trimmed.isEmpty) continue;
          final parts = trimmed.split('|');
          if (parts.length >= 3) {
            final sNum = int.tryParse(parts[0]);
            final aNum = int.tryParse(parts[1]);
            final text = parts.sublist(2).join('|');
            if (sNum != null && aNum != null) {
              map.putIfAbsent(sNum, () => []).add(
                TranslationText(
                  contentId: 'quran:$sNum:$aNum',
                  languageCode: 'en',
                  translator: 'Saheeh International',
                  text: text,
                  sourceName: 'Tanzil Project (tanzil.net)',
                  translationVersion: '1.0',
                ),
              );
            }
          }
        }
        _cachedTranslations = map;
      } catch (_) {
        return [];
      }
    }
    return _cachedTranslations?[surahNumber] ?? [];
  }

  Ayah _rowToAyah(TypedResult row) {
    final ayahRow = row.readTable(_db.quranAyahs);
    final contentRow = row.readTable(_db.religiousContentItems);
    final sourceRow = row.readTableOrNull(_db.contentSources);

    if (sourceRow == null) {
      throw StateError(
        'Missing content source provenance for contentId: ${contentRow.contentId}. '
        'Every religious content item must link to a valid ContentSources record.',
      );
    }

    return Ayah(
      contentId: contentRow.contentId,
      surahNumber: ayahRow.surahNumber,
      ayahNumberInSurah: ayahRow.ayahNumberInSurah,
      arabicText: contentRow.arabicText ?? '',
      juz: ayahRow.juz,
      page: ayahRow.page,
      provenance: ContentProvenance(
        sourceName: sourceRow.name,
        license: sourceRow.license,
        attributionText: sourceRow.attributionText,
        licenseDocUrl: sourceRow.licenseDocUrl,
        verificationStatus: contentRow.verificationStatus.name,
      ),
    );
  }

  Future<List<Surah>> getAllSurahs() async {
    final query = _db.select(_db.surahs)
      ..orderBy([(t) => OrderingTerm.asc(t.number)]);
    return query.get();
  }

  Future<Surah?> getSurahMetadata(int surahNumber) async {
    final query = _db.select(_db.surahs)
      ..where((t) => t.number.equals(surahNumber));
    return query.getSingleOrNull();
  }

  Future<QuranAyah?> getAyahMetadata(int surahNumber, int ayahNumberInSurah) async {
    final query = _db.select(_db.quranAyahs)
      ..where(
        (t) =>
            t.surahNumber.equals(surahNumber) &
            t.ayahNumberInSurah.equals(ayahNumberInSurah),
      );
    return query.getSingleOrNull();
  }

  Future<KhatmahProgressData?> getLastRead() async {
    final query = _db.select(_db.khatmahProgress)
      ..orderBy([(t) => OrderingTerm.desc(t.id)])
      ..limit(1);
    return query.getSingleOrNull();
  }

  Future<void> saveLastRead({
    required int surahNumber,
    required int ayahNumber,
  }) async {
    final existing = await getLastRead();
    if (existing != null) {
      await (_db.update(_db.khatmahProgress)
            ..where((t) => t.id.equals(existing.id)))
          .write(
        KhatmahProgressCompanion(
          lastReadSurah: Value(surahNumber),
          lastReadAyah: Value(ayahNumber),
        ),
      );
    } else {
      await _db.into(_db.khatmahProgress).insert(
            KhatmahProgressCompanion.insert(
              startedAt: DateTime.now(),
              lastReadSurah: Value(surahNumber),
              lastReadAyah: Value(ayahNumber),
            ),
          );
    }
  }

  Future<List<Bookmark>> getBookmarks() async {
    final query = _db.select(_db.bookmarks)
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    return query.get();
  }

  Future<void> addBookmark({
    required String contentId,
    String? note,
  }) async {
    await _db.into(_db.bookmarks).insert(
          BookmarksCompanion.insert(
            contentId: contentId,
            note: Value(note),
          ),
        );
  }

  Future<void> removeBookmark(String contentId) async {
    await (_db.delete(_db.bookmarks)..where((t) => t.contentId.equals(contentId))).go();
  }

  Future<bool> isBookmarked(String contentId) async {
    final query = _db.select(_db.bookmarks)
      ..where((t) => t.contentId.equals(contentId));
    final result = await query.getSingleOrNull();
    return result != null;
  }

  /// Searches for Ayahs containing the Arabic query string.
  Future<List<Ayah>> searchAyahs(String query) async {
    final clean = query.trim();
    if (clean.isEmpty) return [];

    final q = _db.select(_db.quranAyahs).join([
      innerJoin(
        _db.religiousContentItems,
        _db.religiousContentItems.contentId.equalsExp(_db.quranAyahs.contentId),
      ),
      innerJoin(
        _db.contentSources,
        _db.contentSources.id.equalsExp(_db.religiousContentItems.sourceId),
      ),
    ])
      ..where(_db.religiousContentItems.arabicText.like('%$clean%'))
      ..limit(100);

    final rows = await q.get();
    return rows.map(_rowToAyah).toList();
  }
}

