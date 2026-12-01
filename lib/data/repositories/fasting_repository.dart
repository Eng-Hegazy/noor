import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/providers/database_providers.dart';
import '../database/drift/noor_database.dart';
import '../models/fasting_record.dart';

final fastingRepositoryProvider = Provider<FastingRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return FastingRepository(db);
});

final fastingRecordsProvider =
    StateNotifierProvider<FastingRecordsNotifier, List<FastingRecord>>((ref) {
  final repo = ref.watch(fastingRepositoryProvider);
  return FastingRecordsNotifier(repo);
});

class FastingRepository {
  FastingRepository(this._db, {SharedPreferences? prefs}) : _prefs = prefs;

  final NoorDatabase _db;
  final SharedPreferences? _prefs;

  static const String _prefKey = 'noor_fasting_records_v1';
  bool _initialized = false;

  Future<void> _ensureInit() async {
    if (_initialized || NoorDatabase.auxiliaryTablesCreated) {
      _initialized = true;
      return;
    }
    try {
      await _db.customStatement('''
        CREATE TABLE IF NOT EXISTS fasting_records (
          date_string TEXT PRIMARY KEY,
          fast_type TEXT NOT NULL,
          is_completed INTEGER NOT NULL DEFAULT 1,
          note TEXT
        )
      ''');
    } catch (_) {}
    _initialized = true;
  }

  Future<List<FastingRecord>> getRecords() async {
    await _ensureInit();
    try {
      final rows = await _db.customSelect(
        'SELECT date_string, fast_type, is_completed, note FROM fasting_records ORDER BY date_string DESC',
      ).get();

      if (rows.isNotEmpty) {
        return rows.map((r) {
          return FastingRecord(
            dateString: r.data['date_string'] as String,
            type: FastingType.values.firstWhere(
              (e) => e.name == r.data['fast_type'],
              orElse: () => FastingType.custom,
            ),
            isCompleted: (r.data['is_completed'] as int) == 1,
            note: r.data['note'] as String?,
          );
        }).toList();
      }
    } catch (_) {}

    // Fallback: SharedPreferences
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_prefKey);
    if (jsonStr != null && jsonStr.isNotEmpty) {
      try {
        final list = (jsonDecode(jsonStr) as List)
            .map((e) => FastingRecord.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
        return list;
      } catch (_) {}
    }

    return [];
  }

  Future<bool> isDateFasted(String dateString) async {
    final records = await getRecords();
    return records.any((r) => r.dateString == dateString && r.isCompleted);
  }

  Future<void> logFast(FastingRecord record) async {
    await _ensureInit();
    try {
      final noteSql = record.note != null ? "'${record.note!.replaceAll("'", "''")}'" : 'NULL';
      await _db.customStatement('''
        INSERT INTO fasting_records (date_string, fast_type, is_completed, note)
        VALUES ('${record.dateString}', '${record.type.name}', ${record.isCompleted ? 1 : 0}, $noteSql)
        ON CONFLICT(date_string) DO UPDATE SET
          fast_type = '${record.type.name}',
          is_completed = ${record.isCompleted ? 1 : 0},
          note = $noteSql
      ''');
    } catch (_) {}

    final records = await getRecords();
    final index = records.indexWhere((r) => r.dateString == record.dateString);
    if (index >= 0) {
      records[index] = record;
    } else {
      records.insert(0, record);
    }
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setString(
      _prefKey,
      jsonEncode(records.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> removeFast(String dateString) async {
    await _ensureInit();
    try {
      await _db.customStatement(
        "DELETE FROM fasting_records WHERE date_string = '$dateString'",
      );
    } catch (_) {}

    final records = await getRecords();
    records.removeWhere((r) => r.dateString == dateString);
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setString(
      _prefKey,
      jsonEncode(records.map((e) => e.toJson()).toList()),
    );
  }
}

class FastingRecordsNotifier extends StateNotifier<List<FastingRecord>> {
  FastingRecordsNotifier(this._repo) : super([]) {
    _load();
  }

  final FastingRepository _repo;

  Future<void> _load() async {
    final list = await _repo.getRecords();
    state = list;
  }

  Future<void> toggleFast(String dateString, FastingType type) async {
    final isFasted = state.any((r) => r.dateString == dateString && r.isCompleted);
    if (isFasted) {
      await _repo.removeFast(dateString);
    } else {
      await _repo.logFast(FastingRecord(dateString: dateString, type: type));
    }
    await _load();
  }
}
