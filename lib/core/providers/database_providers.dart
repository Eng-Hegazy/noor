import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/drift/noor_database.dart';
import '../../data/repositories/quran_repository.dart';
import '../../services/prayer/prayer_time_service.dart';
import '../../services/quran/quran_search_service.dart';

/// Single provider for the app-wide local SQLite database.
final databaseProvider = Provider<NoorDatabase>((ref) {
  final db = NoorDatabase();
  ref.onDispose(() => db.close());
  return db;
});

/// Repository for reading verified Qur'an content and reading state.
final quranRepositoryProvider = Provider<DatabaseQuranRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return DatabaseQuranRepository(db);
});

/// Service for diacritic-insensitive Arabic & English translation search.
final quranSearchServiceProvider = Provider<QuranSearchService>((ref) {
  final repo = ref.watch(quranRepositoryProvider);
  return QuranSearchService(repo);
});

/// Service for calculating offline astronomical prayer times.
final prayerTimeServiceProvider = Provider<PrayerTimeService>((ref) {
  return PrayerTimeService();
});

class LastReadInfo {
  const LastReadInfo({
    required this.surahNumber,
    required this.ayahNumber,
    required this.surahNameArabic,
    required this.surahNameEnglish,
    required this.juzNumber,
    required this.pageNumber,
  });

  final int surahNumber;
  final int ayahNumber;
  final String surahNameArabic;
  final String surahNameEnglish;
  final int juzNumber;
  final int pageNumber;
}

class BookmarksNotifier extends StateNotifier<List<Bookmark>> {
  BookmarksNotifier(this._repo) : super(const []) {
    load();
  }

  final DatabaseQuranRepository _repo;

  Future<void> load() async {
    final list = await _repo.getBookmarks();
    if (mounted) {
      state = list;
    }
  }

  Future<void> addBookmark({required String contentId, String? note}) async {
    await _repo.addBookmark(contentId: contentId, note: note);
    await load();
  }

  Future<void> removeBookmark(String contentId) async {
    await _repo.removeBookmark(contentId);
    await load();
  }
}

final bookmarksProvider = StateNotifierProvider<BookmarksNotifier, List<Bookmark>>((ref) {
  final repo = ref.watch(quranRepositoryProvider);
  return BookmarksNotifier(repo);
});

class LastReadNotifier extends StateNotifier<AsyncValue<LastReadInfo>> {
  LastReadNotifier(this._repo) : super(const AsyncValue.loading()) {
    load();
  }

  final DatabaseQuranRepository _repo;

  Future<void> load() async {
    try {
      final lastRead = await _repo.getLastRead();
      final surahNum = lastRead?.lastReadSurah ?? 1;
      final ayahNum = lastRead?.lastReadAyah ?? 1;
      final surah = await _repo.getSurahMetadata(surahNum);
      final ayahMeta = await _repo.getAyahMetadata(surahNum, ayahNum);
      if (mounted) {
        state = AsyncValue.data(LastReadInfo(
          surahNumber: surahNum,
          ayahNumber: ayahNum,
          surahNameArabic: surah?.nameArabic ?? 'الفاتحة',
          surahNameEnglish: surah?.nameTransliteration ?? 'Al-Fatihah',
          juzNumber: ayahMeta?.juz ?? 1,
          pageNumber: ayahMeta?.page ?? 1,
        ),);
      }
    } catch (e, st) {
      if (mounted) {
        state = AsyncValue.error(e, st);
      }
    }
  }

  Future<void> saveLastRead({required int surahNumber, required int ayahNumber}) async {
    final current = state.valueOrNull;
    if (current != null && current.surahNumber == surahNumber && current.ayahNumber == ayahNumber) {
      return;
    }
    await _repo.saveLastRead(surahNumber: surahNumber, ayahNumber: ayahNumber);
    await load();
  }
}

final lastReadAyahProvider = StateNotifierProvider<LastReadNotifier, AsyncValue<LastReadInfo>>((ref) {
  final repo = ref.watch(quranRepositoryProvider);
  return LastReadNotifier(repo);
});

