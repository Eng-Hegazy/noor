import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/providers/database_providers.dart';
import '../database/drift/noor_database.dart';
import '../models/qada_record.dart';

final qadaRepositoryProvider = Provider<QadaRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return QadaRepository(db);
});

final qadaCounterProvider =
    StateNotifierProvider<QadaCounterNotifier, QadaCounterState>((ref) {
  final repo = ref.watch(qadaRepositoryProvider);
  return QadaCounterNotifier(repo);
});

class QadaRepository {
  QadaRepository(this._db, {SharedPreferences? prefs}) : _prefs = prefs;

  final NoorDatabase _db;
  final SharedPreferences? _prefs;

  static const String _prefKey = 'noor_qada_counters_v1';
  bool _initialized = false;

  Future<void> _ensureInit() async {
    if (_initialized || NoorDatabase.auxiliaryTablesCreated) {
      _initialized = true;
      return;
    }
    try {
      await _db.customStatement('''
        CREATE TABLE IF NOT EXISTS qada_counters (
          counter_key TEXT PRIMARY KEY,
          count INTEGER NOT NULL DEFAULT 0
        )
      ''');
    } catch (_) {}
    _initialized = true;
  }

  Future<QadaCounterState> getCounters() async {
    await _ensureInit();
    try {
      final rows = await _db.customSelect(
        'SELECT counter_key, count FROM qada_counters',
      ).get();

      if (rows.isNotEmpty) {
        int fajr = 0, dhuhr = 0, asr = 0, maghrib = 0, isha = 0, fastingDays = 0;
        for (final r in rows) {
          final k = r.data['counter_key'] as String;
          final c = r.data['count'] as int;
          switch (k) {
            case 'fajr':
              fajr = c;
              break;
            case 'dhuhr':
              dhuhr = c;
              break;
            case 'asr':
              asr = c;
              break;
            case 'maghrib':
              maghrib = c;
              break;
            case 'isha':
              isha = c;
              break;
            case 'fastingDays':
              fastingDays = c;
              break;
          }
        }
        return QadaCounterState(
          fajr: fajr,
          dhuhr: dhuhr,
          asr: asr,
          maghrib: maghrib,
          isha: isha,
          fastingDays: fastingDays,
        );
      }
    } catch (_) {}

    // Fallback: SharedPreferences
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_prefKey);
    if (jsonStr != null && jsonStr.isNotEmpty) {
      try {
        return QadaCounterState.fromJson(
          Map<String, dynamic>.from(jsonDecode(jsonStr) as Map),
        );
      } catch (_) {}
    }

    return const QadaCounterState();
  }

  Future<void> saveCounters(QadaCounterState state) async {
    await _ensureInit();
    final map = {
      'fajr': state.fajr,
      'dhuhr': state.dhuhr,
      'asr': state.asr,
      'maghrib': state.maghrib,
      'isha': state.isha,
      'fastingDays': state.fastingDays,
    };

    try {
      for (final entry in map.entries) {
        await _db.customStatement('''
          INSERT INTO qada_counters (counter_key, count)
          VALUES ('${entry.key}', ${entry.value})
          ON CONFLICT(counter_key) DO UPDATE SET count = ${entry.value}
        ''');
      }
    } catch (_) {}

    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, jsonEncode(state.toJson()));
  }
}

class QadaCounterNotifier extends StateNotifier<QadaCounterState> {
  QadaCounterNotifier(this._repo) : super(const QadaCounterState()) {
    _load();
  }

  final QadaRepository _repo;

  Future<void> _load() async {
    final s = await _repo.getCounters();
    state = s;
  }

  Future<void> increment(String key) async {
    switch (key) {
      case 'fajr':
        state = state.copyWith(fajr: state.fajr + 1);
        break;
      case 'dhuhr':
        state = state.copyWith(dhuhr: state.dhuhr + 1);
        break;
      case 'asr':
        state = state.copyWith(asr: state.asr + 1);
        break;
      case 'maghrib':
        state = state.copyWith(maghrib: state.maghrib + 1);
        break;
      case 'isha':
        state = state.copyWith(isha: state.isha + 1);
        break;
      case 'fastingDays':
        state = state.copyWith(fastingDays: state.fastingDays + 1);
        break;
    }
    await _repo.saveCounters(state);
  }

  Future<void> decrement(String key) async {
    switch (key) {
      case 'fajr':
        if (state.fajr > 0) state = state.copyWith(fajr: state.fajr - 1);
        break;
      case 'dhuhr':
        if (state.dhuhr > 0) state = state.copyWith(dhuhr: state.dhuhr - 1);
        break;
      case 'asr':
        if (state.asr > 0) state = state.copyWith(asr: state.asr - 1);
        break;
      case 'maghrib':
        if (state.maghrib > 0) state = state.copyWith(maghrib: state.maghrib - 1);
        break;
      case 'isha':
        if (state.isha > 0) state = state.copyWith(isha: state.isha - 1);
        break;
      case 'fastingDays':
        if (state.fastingDays > 0) state = state.copyWith(fastingDays: state.fastingDays - 1);
        break;
    }
    await _repo.saveCounters(state);
  }

  Future<void> setCount(String key, int count) async {
    final valid = count >= 0 ? count : 0;
    switch (key) {
      case 'fajr':
        state = state.copyWith(fajr: valid);
        break;
      case 'dhuhr':
        state = state.copyWith(dhuhr: valid);
        break;
      case 'asr':
        state = state.copyWith(asr: valid);
        break;
      case 'maghrib':
        state = state.copyWith(maghrib: valid);
        break;
      case 'isha':
        state = state.copyWith(isha: valid);
        break;
      case 'fastingDays':
        state = state.copyWith(fastingDays: valid);
        break;
    }
    await _repo.saveCounters(state);
  }
}
