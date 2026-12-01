import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/providers/database_providers.dart';
import '../database/drift/noor_database.dart';

/// Single day worship record.
class DailyWorshipRecord {
  const DailyWorshipRecord({
    required this.dateString,
    this.fajr = false,
    this.dhuhr = false,
    this.asr = false,
    this.maghrib = false,
    this.isha = false,
    this.quranPagesRead = 0,
    this.morningAdhkar = false,
    this.eveningAdhkar = false,
    this.sleepAdhkar = false,
    this.isExcused = false,
  });

  final String dateString; // YYYY-MM-DD
  final bool fajr;
  final bool dhuhr;
  final bool asr;
  final bool maghrib;
  final bool isha;
  final int quranPagesRead;
  final bool morningAdhkar;
  final bool eveningAdhkar;
  final bool sleepAdhkar;
  final bool isExcused;

  int get completedPrayersCount {
    int count = 0;
    if (fajr) count++;
    if (dhuhr) count++;
    if (asr) count++;
    if (maghrib) count++;
    if (isha) count++;
    return count;
  }

  int get completedAdhkarCount {
    int count = 0;
    if (morningAdhkar) count++;
    if (eveningAdhkar) count++;
    if (sleepAdhkar) count++;
    return count;
  }

  DailyWorshipRecord copyWith({
    bool? fajr,
    bool? dhuhr,
    bool? asr,
    bool? maghrib,
    bool? isha,
    int? quranPagesRead,
    bool? morningAdhkar,
    bool? eveningAdhkar,
    bool? sleepAdhkar,
    bool? isExcused,
  }) {
    return DailyWorshipRecord(
      dateString: dateString,
      fajr: fajr ?? this.fajr,
      dhuhr: dhuhr ?? this.dhuhr,
      asr: asr ?? this.asr,
      maghrib: maghrib ?? this.maghrib,
      isha: isha ?? this.isha,
      quranPagesRead: quranPagesRead ?? this.quranPagesRead,
      morningAdhkar: morningAdhkar ?? this.morningAdhkar,
      eveningAdhkar: eveningAdhkar ?? this.eveningAdhkar,
      sleepAdhkar: sleepAdhkar ?? this.sleepAdhkar,
      isExcused: isExcused ?? this.isExcused,
    );
  }

  Map<String, dynamic> toJson() => {
        'date': dateString,
        'fajr': fajr,
        'dhuhr': dhuhr,
        'asr': asr,
        'maghrib': maghrib,
        'isha': isha,
        'pages': quranPagesRead,
        'morningAdhkar': morningAdhkar,
        'eveningAdhkar': eveningAdhkar,
        'sleepAdhkar': sleepAdhkar,
        'isExcused': isExcused,
      };

  factory DailyWorshipRecord.fromJson(Map<String, dynamic> json) {
    return DailyWorshipRecord(
      dateString: json['date'] as String? ?? '',
      fajr: json['fajr'] as bool? ?? false,
      dhuhr: json['dhuhr'] as bool? ?? false,
      asr: json['asr'] as bool? ?? false,
      maghrib: json['maghrib'] as bool? ?? false,
      isha: json['isha'] as bool? ?? false,
      quranPagesRead: json['pages'] as int? ?? 0,
      morningAdhkar: json['morningAdhkar'] as bool? ?? false,
      eveningAdhkar: json['eveningAdhkar'] as bool? ?? false,
      sleepAdhkar: json['sleepAdhkar'] as bool? ?? false,
      isExcused: json['isExcused'] as bool? ?? false,
    );
  }

  factory DailyWorshipRecord.empty(String dateString) {
    return DailyWorshipRecord(dateString: dateString);
  }
}

/// Aggregated local statistics for reflection.
class WorshipStats {
  const WorshipStats({
    required this.periodDays,
    required this.totalPrayersCompleted,
    required this.maxPrayersPossible,
    required this.prayerCompletionRate,
    required this.totalPagesRead,
    required this.totalAdhkarCompleted,
    this.excusedDaysCount = 0,
  });

  final int periodDays;
  final int totalPrayersCompleted;
  final int maxPrayersPossible;
  final double prayerCompletionRate; // 0.0 to 1.0
  final int totalPagesRead;
  final int totalAdhkarCompleted;
  final int excusedDaysCount;
}

class WorshipTrackingRepository {
  WorshipTrackingRepository({NoorDatabase? db}) : _db = db;

  final NoorDatabase? _db;
  static const _prefix = 'worship_record_';

  String _formatDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<DailyWorshipRecord> getRecordForDate(DateTime date) async {
    final dateKey = _formatDate(date);
    if (_db != null) {
      final rows = await (_db.select(_db.dailyWorshipRecords)
            ..where((t) => t.dateString.equals(dateKey)))
          .get();
      if (rows.isNotEmpty) {
        final row = rows.first;
        return DailyWorshipRecord(
          dateString: row.dateString,
          fajr: row.fajr,
          dhuhr: row.dhuhr,
          asr: row.asr,
          maghrib: row.maghrib,
          isha: row.isha,
          quranPagesRead: row.quranPagesRead,
          morningAdhkar: row.morningAdhkar,
          eveningAdhkar: row.eveningAdhkar,
          sleepAdhkar: row.sleepAdhkar,
          isExcused: row.isExcused,
        );
      }
    }

    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_prefix$dateKey');
    if (raw == null) {
      return DailyWorshipRecord.empty(dateKey);
    }
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return DailyWorshipRecord.fromJson(json);
    } catch (_) {
      return DailyWorshipRecord.empty(dateKey);
    }
  }

  Future<void> saveRecord(DailyWorshipRecord record) async {
    if (_db != null) {
      await _db.into(_db.dailyWorshipRecords).insertOnConflictUpdate(
            DailyWorshipRecordsCompanion.insert(
              dateString: record.dateString,
              fajr: Value(record.fajr),
              dhuhr: Value(record.dhuhr),
              asr: Value(record.asr),
              maghrib: Value(record.maghrib),
              isha: Value(record.isha),
              quranPagesRead: Value(record.quranPagesRead),
              morningAdhkar: Value(record.morningAdhkar),
              eveningAdhkar: Value(record.eveningAdhkar),
              sleepAdhkar: Value(record.sleepAdhkar),
              isExcused: Value(record.isExcused),
            ),
          );
    }
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(record.toJson());
    await prefs.setString('$_prefix${record.dateString}', raw);
  }

  /// Calculates statistics for the past N days.
  Future<WorshipStats> getStats({int days = 7}) async {
    final now = DateTime.now();
    int totalPrayers = 0;
    int totalPages = 0;
    int totalAdhkar = 0;
    int excusedDays = 0;

    for (int i = 0; i < days; i++) {
      final date = DateTime(now.year, now.month, now.day - i);
      final rec = await getRecordForDate(date);
      if (rec.isExcused) {
        excusedDays++;
      } else {
        totalPrayers += rec.completedPrayersCount;
      }
      totalPages += rec.quranPagesRead;
      totalAdhkar += rec.completedAdhkarCount;
    }

    final activeDays = days - excusedDays;
    final maxPrayers = activeDays * 5;
    // If all days in the period were paused, completion rate is 0.0
    // (omits active tracking rather than asserting an unsupported 100% completion claim).
    final rate = maxPrayers > 0
        ? (totalPrayers / maxPrayers).clamp(0.0, 1.0)
        : 0.0;

    return WorshipStats(
      periodDays: days,
      totalPrayersCompleted: totalPrayers,
      maxPrayersPossible: maxPrayers,
      prayerCompletionRate: rate,
      totalPagesRead: totalPages,
      totalAdhkarCompleted: totalAdhkar,
      excusedDaysCount: excusedDays,
    );
  }
}

class WorshipTrackingNotifier extends StateNotifier<DailyWorshipRecord> {
  WorshipTrackingNotifier(this._repository)
      : super(DailyWorshipRecord.empty(_formatToday())) {
    loadToday();
  }

  final WorshipTrackingRepository _repository;

  static String _formatToday() {
    final now = DateTime.now();
    final y = now.year.toString().padLeft(4, '0');
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<void> loadToday() async {
    final rec = await _repository.getRecordForDate(DateTime.now());
    state = rec;
  }

  Future<void> togglePrayer(String prayerKey) async {
    DailyWorshipRecord updated;
    switch (prayerKey.toLowerCase()) {
      case 'fajr':
        updated = state.copyWith(fajr: !state.fajr);
        break;
      case 'dhuhr':
        updated = state.copyWith(dhuhr: !state.dhuhr);
        break;
      case 'asr':
        updated = state.copyWith(asr: !state.asr);
        break;
      case 'maghrib':
        updated = state.copyWith(maghrib: !state.maghrib);
        break;
      case 'isha':
        updated = state.copyWith(isha: !state.isha);
        break;
      default:
        return;
    }
    state = updated;
    await _repository.saveRecord(state);
  }

  Future<void> toggleExcusedMode() async {
    final updated = state.copyWith(isExcused: !state.isExcused);
    state = updated;
    await _repository.saveRecord(state);
  }

  Future<void> toggleAdhkar(String type) async {
    DailyWorshipRecord updated;
    switch (type.toLowerCase()) {
      case 'morning':
        updated = state.copyWith(morningAdhkar: !state.morningAdhkar);
        break;
      case 'evening':
        updated = state.copyWith(eveningAdhkar: !state.eveningAdhkar);
        break;
      case 'sleep':
        updated = state.copyWith(sleepAdhkar: !state.sleepAdhkar);
        break;
      default:
        return;
    }
    state = updated;
    await _repository.saveRecord(state);
  }

  Future<void> addPagesRead(int count) async {
    final updated = state.copyWith(quranPagesRead: state.quranPagesRead + count);
    state = updated;
    await _repository.saveRecord(state);
  }

  Future<WorshipStats> getWeeklyStats() => _repository.getStats(days: 7);
  Future<WorshipStats> getMonthlyStats() => _repository.getStats(days: 30);
}

final worshipTrackingRepositoryProvider =
    Provider<WorshipTrackingRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return WorshipTrackingRepository(db: db);
});

final worshipTrackingProvider =
    StateNotifierProvider<WorshipTrackingNotifier, DailyWorshipRecord>((ref) {
  final repo = ref.watch(worshipTrackingRepositoryProvider);
  return WorshipTrackingNotifier(repo);
});
