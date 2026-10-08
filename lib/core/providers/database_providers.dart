import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/drift/noor_database.dart';
import '../../data/repositories/quran_repository.dart';
import '../../services/prayer/prayer_time_service.dart';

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

final lastReadAyahProvider = FutureProvider<LastReadInfo>((ref) async {
  final repo = ref.watch(quranRepositoryProvider);
  final lastRead = await repo.getLastRead();
  final surahNum = lastRead?.lastReadSurah ?? 1;
  final ayahNum = lastRead?.lastReadAyah ?? 1;
  final surah = await repo.getSurahMetadata(surahNum);
  final ayahMeta = await repo.getAyahMetadata(surahNum, ayahNum);
  return LastReadInfo(
    surahNumber: surahNum,
    ayahNumber: ayahNum,
    surahNameArabic: surah?.nameArabic ?? 'الفاتحة',
    surahNameEnglish: surah?.nameTransliteration ?? 'Al-Fatihah',
    juzNumber: ayahMeta?.juz ?? 1,
    pageNumber: ayahMeta?.page ?? 1,
  );
});

