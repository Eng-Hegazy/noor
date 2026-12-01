import 'dart:io' show Platform;
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show compute, kIsWeb;
import 'package:flutter/services.dart' show rootBundle;

import '../content_providers/quran_content_provider.dart';
import '../database/drift/noor_database.dart';
import '../../domain/entities/ayah.dart';
import '../../domain/entities/content_provenance.dart';
import '../../domain/entities/translation.dart';
import '../services/quran_transliterator.dart';

/// Reads Qur'an content from the local database and implements
/// [QuranContentProvider]. This is the *only* concrete implementation
/// features should ever be wired to — swapping the underlying source
/// (e.g. re-importing from a different verified edition) means changing
/// the content pipeline's output, not this class's call sites.
/// Metadata for a verified Quran translation available in NOOR.
class QuranTranslationInfo {
  final String id;
  final String displayName;
  final String displayNameAr;
  final String translator;
  final String license;
  final String licenseSummary;
  final String attribution;
  final bool isClearedForRelease;

  const QuranTranslationInfo({
    required this.id,
    required this.displayName,
    required this.displayNameAr,
    required this.translator,
    required this.license,
    required this.licenseSummary,
    required this.attribution,
    required this.isClearedForRelease,
  });
}

class DatabaseQuranRepository implements QuranContentProvider {
  static const String clearQuranId = 'en.clearquran';
  @Deprecated('Pickthall is excluded from build and packaging. Resolves to clearQuranId.')
  static const String pickthallId = 'en.pickthall';
  static const String defaultTranslationId = clearQuranId;

  /// Verified translations cleared for release and distribution in NOOR.
  /// Historical uncleared translations (such as Pickthall 1930) are strictly
  /// excluded from packaging, assets, and selectable options.
  static const List<QuranTranslationInfo> availableTranslations = [
    QuranTranslationInfo(
      id: clearQuranId,
      displayName: 'The Clear Quran',
      displayNameAr: 'القرآن الواضح',
      translator: 'Talal Itani',
      license: 'CC BY-ND 4.0',
      licenseSummary: 'Freely distributable with verbatim wording',
      attribution: 'Translation by Talal Itani, ClearQuran.com.',
      isClearedForRelease: true,
    ),
  ];

  static String canonicalTranslationId(String? id) {
    if (id == null) return defaultTranslationId;
    final lower = id.toLowerCase().trim();
    if (lower.contains('clearquran') || lower.contains('itani')) return clearQuranId;
    // Any legacy or uncleared ID (including 'pickthall') safely resolves to clearQuranId
    return defaultTranslationId;
  }

  DatabaseQuranRepository(
    this._db, {
    Map<int, List<TranslationText>>? initialTranslations,
    Map<int, List<TranslationText>>? initialTransliterations,
  }) : _cachedTransliterations = initialTransliterations {
    if (initialTranslations != null) {
      _translationsById[clearQuranId] = initialTranslations;
      final byContentId = <String, String>{};
      for (final list in initialTranslations.values) {
        for (final item in list) {
          byContentId[item.contentId] = item.text;
        }
      }
      _byContentIdMap[clearQuranId] = byContentId;
    }
  }

  final NoorDatabase _db;
  final Map<int, List<Ayah>> _surahAyahsCache = {};
  final Map<int, Surah> _surahMetadataCache = {};
  List<Surah>? _cachedAllSurahs;
  final Map<String, Map<int, List<TranslationText>>> _translationsById = {};
  final Map<String, Map<String, String>> _byContentIdMap = {};
  Map<int, List<TranslationText>>? _cachedTransliterations;
  Map<String, String>? _allTransliterationsByContentId;

  Map<String, String>? get _allTranslationsByContentId =>
      _byContentIdMap[defaultTranslationId];

  bool get _isTest {
    try {
      return !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');
    } catch (_) {
      return false;
    }
  }

  @override
  Future<List<Ayah>> getSurah(int surahNumber) async {
    if (_surahAyahsCache.containsKey(surahNumber)) {
      return _surahAyahsCache[surahNumber]!;
    }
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
    final result = rows.map(_rowToAyah).toList(growable: false);
    _surahAyahsCache[surahNumber] = result;
    return result;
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

  Future<void>? _loadingTranslationFuture;

  Future<void> _ensureTranslationLoaded([String? translationId]) async {
    final tid = canonicalTranslationId(translationId);
    if (_translationsById.containsKey(tid)) return;
    if (_loadingTranslationFuture != null) {
      return _loadingTranslationFuture!;
    }
    if (_isTest) {
      _translationsById[tid] = {};
      _byContentIdMap[tid] = {};
      return;
    }

    final future = _loadTranslationInternal(tid);
    _loadingTranslationFuture = future;
    try {
      await future;
    } finally {
      _loadingTranslationFuture = null;
    }
  }

  Future<void> _loadTranslationInternal(String tid) async {
    try {
      const assetPath = 'assets/database/en.clearquran.txt';
      final content = await rootBundle.loadString(assetPath);
      final parsed = await compute(_parseClearQuranLines, content);
      _translationsById[tid] = parsed.translationsBySurah;
      _byContentIdMap[tid] = parsed.byContentId;
    } catch (_) {
      _translationsById[tid] = {};
      _byContentIdMap[tid] = {};
    }
  }

  Future<void> _ensureTransliterationLoaded() async {
    _cachedTransliterations ??= {};
    _allTransliterationsByContentId ??= {};
  }

  @override
  Future<List<TranslationText>> getTranslationsForSurah(
    int surahNumber,
    String languageCode, {
    String? translationId,
  }) async {
    final tid = canonicalTranslationId(translationId);
    await _ensureTranslationLoaded(tid);
    return _translationsById[tid]?[surahNumber] ?? [];
  }

  @override
  Future<List<TranslationText>> getTransliterationsForSurah(
    int surahNumber,
  ) async {
    await _ensureTransliterationLoaded();
    if (_cachedTransliterations != null &&
        _cachedTransliterations!.containsKey(surahNumber) &&
        _cachedTransliterations![surahNumber]!.isNotEmpty) {
      return _cachedTransliterations![surahNumber]!;
    }

    try {
      final ayahs = await getSurah(surahNumber);
      final list = <TranslationText>[];
      for (final ayah in ayahs) {
        final text = QuranTransliterator.transliterate(ayah.arabicText);
        final item = TranslationText(
          contentId: ayah.contentId,
          languageCode: 'en-translit',
          translator: 'Phonetic Latin Transliteration',
          text: text,
          sourceName: 'Deterministic Phonetic Transliteration (Tanzil Uthmani)',
          translationVersion: '1.0',
        );
        list.add(item);
        _allTransliterationsByContentId?[ayah.contentId] = text;
      }
      _cachedTransliterations?[surahNumber] = list;
      return list;
    } catch (_) {
      return _cachedTransliterations?[surahNumber] ?? [];
    }
  }

  Future<String?> getTransliterationForAyah(int surahNumber, int ayahNumberInSurah) async {
    await _ensureTransliterationLoaded();
    final contentId = 'quran:$surahNumber:$ayahNumberInSurah';
    if (_allTransliterationsByContentId != null &&
        _allTransliterationsByContentId!.containsKey(contentId)) {
      return _allTransliterationsByContentId![contentId];
    }
    try {
      final ayah = await getAyah(surahNumber, ayahNumberInSurah);
      final text = QuranTransliterator.transliterate(ayah.arabicText);
      _allTransliterationsByContentId?[contentId] = text;
      return text;
    } catch (_) {
      return null;
    }
  }

  Future<String?> getTranslationForAyah(
    int surahNumber,
    int ayahNumberInSurah, {
    String? translationId,
  }) async {
    final tid = canonicalTranslationId(translationId);
    await _ensureTranslationLoaded(tid);
    final direct = _byContentIdMap[tid]?['quran:$surahNumber:$ayahNumberInSurah'];
    if (direct != null) return direct;
    final list = _translationsById[tid]?[surahNumber];
    if (list != null) {
      final contentId = 'quran:$surahNumber:$ayahNumberInSurah';
      for (final item in list) {
        if (item.contentId == contentId) {
          return item.text;
        }
      }
    }
    return null;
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

  /// Pre-warms the verified offline translation layer into memory in the background.
  void prewarmTranslation([String? translationId]) {
    final tid = canonicalTranslationId(translationId);
    if (!_translationsById.containsKey(tid) && _loadingTranslationFuture == null && !_isTest) {
      _ensureTranslationLoaded(tid);
    }
  }

  Future<List<Surah>> getAllSurahs() async {
    if (_cachedAllSurahs != null) {
      return _cachedAllSurahs!;
    }
    final query = _db.select(_db.surahs)
      ..orderBy([(t) => OrderingTerm.asc(t.number)]);
    final list = await query.get();
    _cachedAllSurahs = list;
    for (final s in list) {
      _surahMetadataCache[s.number] = s;
    }
    return list;
  }

  Future<Surah?> getSurahMetadata(int surahNumber) async {
    if (_surahMetadataCache.containsKey(surahNumber)) {
      return _surahMetadataCache[surahNumber];
    }
    final query = _db.select(_db.surahs)
      ..where((t) => t.number.equals(surahNumber));
    final meta = await query.getSingleOrNull();
    if (meta != null) {
      _surahMetadataCache[surahNumber] = meta;
    }
    return meta;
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

  Future<QuranAyah?> getFirstAyahOfPage(int page) async {
    final query = _db.select(_db.quranAyahs)
      ..where((t) => t.page.equals(page))
      ..orderBy([
        (t) => OrderingTerm.asc(t.surahNumber),
        (t) => OrderingTerm.asc(t.ayahNumberInSurah),
      ])
      ..limit(1);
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

  /// Searches for Ayahs matching Arabic text or English translation.
  Future<List<Ayah>> searchAyahs(String query) async {
    final clean = query.trim();
    if (clean.isEmpty) return [];

    final hasLatin = RegExp(r'[a-zA-Z]').hasMatch(clean);
    final lowerClean = clean.toLowerCase();
    final matchingContentIds = <String>{};

    if (hasLatin) {
      await _ensureTranslationLoaded();

      if (_allTranslationsByContentId != null) {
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

class _ParsedTranslationData {
  final Map<int, List<TranslationText>> translationsBySurah;
  final Map<String, String> byContentId;

  _ParsedTranslationData(this.translationsBySurah, this.byContentId);
}

_ParsedTranslationData _parseClearQuranLines(String content) {
  final map = <int, List<TranslationText>>{};
  final byContentId = <String, String>{};
  const translator = 'Talal Itani';
  const sourceName = 'ClearQuran.com (CC BY-ND 4.0)';
  const version = 'October 9, 2026';

  final lines = content.split('\n');
  for (final line in lines) {
    final trimmed = line.trim();
    if (trimmed.isEmpty || trimmed.startsWith('#')) continue;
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
            translator: translator,
            text: text,
            sourceName: sourceName,
            translationVersion: version,
          ),
        );
      }
    }
  }
  return _ParsedTranslationData(map, byContentId);
}

