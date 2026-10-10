import 'dart:io' show Platform;
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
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
  DatabaseQuranRepository(
    this._db, {
    Map<int, List<TranslationText>>? initialTranslations,
    Map<int, List<TranslationText>>? initialTransliterations,
  })  : _cachedTranslations = initialTranslations,
        _cachedTransliterations = initialTransliterations;

  final NoorDatabase _db;
  Map<int, List<TranslationText>>? _cachedTranslations;
  Map<int, List<TranslationText>>? _cachedTransliterations;
  Map<String, String>? _allTranslationsByContentId;
  Map<String, String>? _allTransliterationsByContentId;

  bool get _isTest {
    try {
      return !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');
    } catch (_) {
      return false;
    }
  }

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

  Future<void> _ensureTranslationLoaded() async {
    if (_cachedTranslations != null) return;
    if (_isTest) {
      _cachedTranslations = {};
      _allTranslationsByContentId = {};
      return;
    }
    final map = <int, List<TranslationText>>{};
    final byContentId = <String, String>{};
    try {
      final content = await rootBundle.loadString('assets/database/en.sahih.txt');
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
            final contentId = 'quran:$sNum:$aNum';
            byContentId[contentId] = text;
            map.putIfAbsent(sNum, () => []).add(
              TranslationText(
                contentId: contentId,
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
      _allTranslationsByContentId = byContentId;
    } catch (_) {
      _cachedTranslations = {};
      _allTranslationsByContentId = {};
    }
  }

  Future<void> _ensureTransliterationLoaded() async {
    if (_cachedTransliterations != null) return;
    if (_isTest) {
      _cachedTransliterations = {};
      _allTransliterationsByContentId = {};
      return;
    }
    final map = <int, List<TranslationText>>{};
    final byContentId = <String, String>{};
    try {
      final content = await rootBundle.loadString('assets/database/en.transliteration.txt');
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
            final contentId = 'quran:$sNum:$aNum';
            byContentId[contentId] = text;
            map.putIfAbsent(sNum, () => []).add(
              TranslationText(
                contentId: contentId,
                languageCode: 'en-translit',
                translator: 'Risan Bagja Pradana (quran-json)',
                text: text,
                sourceName: 'quran-json (CC BY-SA 4.0)',
                translationVersion: '3.1.2',
              ),
            );
          }
        }
      }
      _cachedTransliterations = map;
      _allTransliterationsByContentId = byContentId;
    } catch (_) {
      _cachedTransliterations = {};
      _allTransliterationsByContentId = {};
    }
  }

  @override
  Future<List<TranslationText>> getTranslationsForSurah(
    int surahNumber,
    String languageCode,
  ) async {
    await _ensureTranslationLoaded();
    return _cachedTranslations?[surahNumber] ?? [];
  }

  @override
  Future<List<TranslationText>> getTransliterationsForSurah(
    int surahNumber,
  ) async {
    await _ensureTransliterationLoaded();
    return _cachedTransliterations?[surahNumber] ?? [];
  }

  Future<String?> getTransliterationForAyah(int surahNumber, int ayahNumberInSurah) async {
    await _ensureTransliterationLoaded();
    return _allTransliterationsByContentId?['quran:$surahNumber:$ayahNumberInSurah'];
  }

  Future<String?> getTranslationForAyah(int surahNumber, int ayahNumberInSurah) async {
    await _ensureTranslationLoaded();
    return _allTranslationsByContentId?['quran:$surahNumber:$ayahNumberInSurah'];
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

  Stream<KhatmahProgressData?> watchLastRead() {
    final query = _db.select(_db.khatmahProgress)
      ..orderBy([(t) => OrderingTerm.desc(t.id)])
      ..limit(1);
    return query.watchSingleOrNull();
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

  Stream<List<Bookmark>> watchBookmarks() {
    final query = _db.select(_db.bookmarks)
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    return query.watch();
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
          mode: InsertMode.insertOrReplace,
        );
  }

  Future<void> removeBookmark(String contentId) async {
    await (_db.delete(_db.bookmarks)..where((t) => t.contentId.equals(contentId))).go();
  }

  Future<bool> isBookmarked(String contentId) async {
    final query = _db.select(_db.bookmarks)
      ..where((t) => t.contentId.equals(contentId))
      ..limit(1);
    final result = await query.getSingleOrNull();
    return result != null;
  }

  /// Searches for Ayahs matching Arabic text, Latin transliteration, or English translation.
  Future<List<Ayah>> searchAyahs(String query) async {
    final clean = query.trim();
    if (clean.isEmpty) return [];

    final hasLatin = RegExp(r'[a-zA-Z]').hasMatch(clean);
    final lowerClean = clean.toLowerCase();
    final matchingContentIds = <String>{};

    if (hasLatin) {
      await _ensureTransliterationLoaded();
      await _ensureTranslationLoaded();

      if (_allTransliterationsByContentId != null) {
        for (final entry in _allTransliterationsByContentId!.entries) {
          if (entry.value.toLowerCase().contains(lowerClean)) {
            matchingContentIds.add(entry.key);
            if (matchingContentIds.length >= 60) break;
          }
        }
      }

      if (_allTranslationsByContentId != null && matchingContentIds.length < 60) {
        for (final entry in _allTranslationsByContentId!.entries) {
          if (entry.value.toLowerCase().contains(lowerClean)) {
            matchingContentIds.add(entry.key);
            if (matchingContentIds.length >= 60) break;
          }
        }
      }
    }

    if (!hasLatin || matchingContentIds.isEmpty) {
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
        ..limit(60);

      final rows = await q.get();
      return rows.map(_rowToAyah).toList();
    }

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
      ..where(_db.quranAyahs.contentId.isIn(matchingContentIds))
      ..orderBy([
        OrderingTerm.asc(_db.quranAyahs.surahNumber),
        OrderingTerm.asc(_db.quranAyahs.ayahNumberInSurah),
      ])
      ..limit(60);

    final rows = await q.get();
    return rows.map(_rowToAyah).toList();
  }
}

