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
