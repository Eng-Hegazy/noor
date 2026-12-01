import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/providers/database_providers.dart';
import '../database/drift/noor_database.dart';

/// Represents an active or pending Quran Khatmah (reading plan).
class KhatmahPlan {
  const KhatmahPlan({
    this.isActive = false,
    this.targetDays = 30,
    required this.startDate,
    this.startPage = 1,
    this.currentPage = 1,
    this.dailyPagesReadToday = 0,
    required this.lastReadDate,
  });

  final bool isActive;
  final int targetDays;
  final DateTime startDate;
  final int startPage;
  final int currentPage;
  final int dailyPagesReadToday;
  final DateTime lastReadDate;

  int get totalPages => 604;
  int get pagesRemaining => (totalPages - currentPage).clamp(0, totalPages);
  
  int get daysElapsed {
    final now = DateTime.now();
    final diff = now.difference(startDate).inDays;
    return diff < 0 ? 0 : diff;
  }

  int get daysRemaining {
    final rem = targetDays - daysElapsed;
    return rem < 1 ? 1 : rem;
  }

  int get dailyTargetPages {
    if (pagesRemaining <= 0) return 0;
    return (pagesRemaining / daysRemaining).ceil().clamp(1, totalPages);
  }

  double get progressPercent {
    if (totalPages == 0) return 0.0;
    return (currentPage / totalPages.toDouble()).clamp(0.0, 1.0);
  }

  bool get isCompleted => currentPage >= totalPages;

  KhatmahPlan copyWith({
    bool? isActive,
    int? targetDays,
    DateTime? startDate,
    int? startPage,
    int? currentPage,
    int? dailyPagesReadToday,
    DateTime? lastReadDate,
  }) {
    return KhatmahPlan(
      isActive: isActive ?? this.isActive,
      targetDays: targetDays ?? this.targetDays,
      startDate: startDate ?? this.startDate,
      startPage: startPage ?? this.startPage,
      currentPage: currentPage ?? this.currentPage,
      dailyPagesReadToday: dailyPagesReadToday ?? this.dailyPagesReadToday,
      lastReadDate: lastReadDate ?? this.lastReadDate,
    );
  }

  factory KhatmahPlan.initial() {
    final now = DateTime.now();
    return KhatmahPlan(
      isActive: false,
      targetDays: 30,
      startDate: now,
      startPage: 1,
      currentPage: 1,
      dailyPagesReadToday: 0,
      lastReadDate: now,
    );
  }
}

class KhatmahRepository {
  KhatmahRepository({NoorDatabase? db}) : _db = db;

  final NoorDatabase? _db;
  static const _keyIsActive = 'khatmah_active';
  static const _keyTargetDays = 'khatmah_target_days';
  static const _keyStartDate = 'khatmah_start_date';
  static const _keyStartPage = 'khatmah_start_page';
  static const _keyCurrentPage = 'khatmah_current_page';
  static const _keyDailyPages = 'khatmah_daily_pages';
  static const _keyLastReadDate = 'khatmah_last_read_date';

  Future<KhatmahPlan> getPlan() async {
    if (_db != null) {
      final rows = await _db.select(_db.khatmahPlans).get();
      if (rows.isNotEmpty) {
        final row = rows.last;
        final now = DateTime.now();
        final isSameDay = now.year == row.lastReadDate.year &&
            now.month == row.lastReadDate.month &&
            now.day == row.lastReadDate.day;
        final dailyPages = isSameDay ? row.dailyPagesReadToday : 0;

        return KhatmahPlan(
          isActive: row.isActive,
          targetDays: row.targetDays,
          startDate: row.startDate,
          startPage: row.startPage,
          currentPage: row.currentPage,
          dailyPagesReadToday: dailyPages,
          lastReadDate: row.lastReadDate,
        );
      }
    }

    final prefs = await SharedPreferences.getInstance();
    final isActive = prefs.getBool(_keyIsActive) ?? false;
    final targetDays = prefs.getInt(_keyTargetDays) ?? 30;
    final startMillis = prefs.getInt(_keyStartDate);
    final startDate = startMillis != null
        ? DateTime.fromMillisecondsSinceEpoch(startMillis)
        : DateTime.now();
    final startPage = prefs.getInt(_keyStartPage) ?? 1;
    final currentPage = prefs.getInt(_keyCurrentPage) ?? 1;

    final lastReadMillis = prefs.getInt(_keyLastReadDate);
    final lastReadDate = lastReadMillis != null
        ? DateTime.fromMillisecondsSinceEpoch(lastReadMillis)
        : DateTime.now();

    // Check if daily pages were read today or reset on new day
    final now = DateTime.now();
    final isSameDay = now.year == lastReadDate.year &&
        now.month == lastReadDate.month &&
        now.day == lastReadDate.day;

    final dailyPages = isSameDay ? (prefs.getInt(_keyDailyPages) ?? 0) : 0;

    return KhatmahPlan(
      isActive: isActive,
      targetDays: targetDays,
      startDate: startDate,
      startPage: startPage,
      currentPage: currentPage,
      dailyPagesReadToday: dailyPages,
      lastReadDate: lastReadDate,
    );
  }

  Future<void> savePlan(KhatmahPlan plan) async {
    if (_db != null) {
      await _db.transaction(() async {
        await _db.delete(_db.khatmahPlans).go();
        await _db.into(_db.khatmahPlans).insert(
              KhatmahPlansCompanion.insert(
                isActive: Value(plan.isActive),
                targetDays: Value(plan.targetDays),
                startDate: plan.startDate,
                startPage: Value(plan.startPage),
                currentPage: Value(plan.currentPage),
                dailyPagesReadToday: Value(plan.dailyPagesReadToday),
                lastReadDate: plan.lastReadDate,
              ),
            );
      });
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsActive, plan.isActive);
    await prefs.setInt(_keyTargetDays, plan.targetDays);
    await prefs.setInt(_keyStartDate, plan.startDate.millisecondsSinceEpoch);
    await prefs.setInt(_keyStartPage, plan.startPage);
    await prefs.setInt(_keyCurrentPage, plan.currentPage);
    await prefs.setInt(_keyDailyPages, plan.dailyPagesReadToday);
    await prefs.setInt(
      _keyLastReadDate,
      plan.lastReadDate.millisecondsSinceEpoch,
    );
  }

  Future<void> clearPlan() async {
    if (_db != null) {
      await _db.delete(_db.khatmahPlans).go();
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyIsActive);
    await prefs.remove(_keyTargetDays);
    await prefs.remove(_keyStartDate);
    await prefs.remove(_keyStartPage);
    await prefs.remove(_keyCurrentPage);
    await prefs.remove(_keyDailyPages);
    await prefs.remove(_keyLastReadDate);
  }
}

class KhatmahNotifier extends StateNotifier<KhatmahPlan> {
  KhatmahNotifier(this._repository) : super(KhatmahPlan.initial()) {
    load();
  }

  final KhatmahRepository _repository;
  bool _initialized = false;

  Future<void> load() async {
    final plan = await _repository.getPlan();
    if (!_initialized) {
      state = plan;
      _initialized = true;
    }
  }

  Future<void> startKhatmah({required int targetDays, int startPage = 1}) async {
    _initialized = true;
    final now = DateTime.now();
    state = KhatmahPlan(
      isActive: true,
      targetDays: targetDays,
      startDate: now,
      startPage: startPage,
      currentPage: startPage,
      dailyPagesReadToday: 0,
      lastReadDate: now,
    );
    await _repository.savePlan(state);
  }

  Future<void> updateCurrentPage(int page) async {
    if (!state.isActive) return;
    final clampedPage = page.clamp(1, 604);
    final previousPage = state.currentPage;
    final pagesDelta = (clampedPage - previousPage).clamp(0, 604);

    final now = DateTime.now();
    final isSameDay = now.year == state.lastReadDate.year &&
        now.month == state.lastReadDate.month &&
        now.day == state.lastReadDate.day;

    final newDailyPages = isSameDay
        ? state.dailyPagesReadToday + pagesDelta
        : pagesDelta;

    state = state.copyWith(
      currentPage: clampedPage,
      dailyPagesReadToday: newDailyPages,
      lastReadDate: now,
    );
    await _repository.savePlan(state);
  }

  Future<void> incrementTodayPages(int delta) async {
    if (!state.isActive) return;
    final targetPage = (state.currentPage + delta).clamp(1, 604);
    await updateCurrentPage(targetPage);
  }

  Future<void> cancelKhatmah() async {
    state = KhatmahPlan.initial();
    await _repository.clearPlan();
  }
}

final khatmahRepositoryProvider = Provider<KhatmahRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return KhatmahRepository(db: db);
});

final khatmahProvider = StateNotifierProvider<KhatmahNotifier, KhatmahPlan>((ref) {
  final repo = ref.watch(khatmahRepositoryProvider);
  return KhatmahNotifier(repo);
});
