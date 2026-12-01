import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/providers/database_providers.dart';
import '../database/drift/noor_database.dart';
import '../models/mosque_profile.dart';

final mosqueProfileRepositoryProvider = Provider<MosqueProfileRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return MosqueProfileRepository(db);
});

final mosqueProfilesProvider =
    StateNotifierProvider<MosqueProfilesNotifier, List<MosqueProfile>>((ref) {
  final repo = ref.watch(mosqueProfileRepositoryProvider);
  return MosqueProfilesNotifier(repo);
});

class MosqueProfileRepository {
  MosqueProfileRepository(this._db, {SharedPreferences? prefs}) : _prefs = prefs;

  final NoorDatabase _db;
  final SharedPreferences? _prefs;

  static const String _prefKey = 'noor_mosque_profiles_v1';
  bool _initialized = false;

  Future<void> _ensureInit() async {
    if (_initialized || NoorDatabase.auxiliaryTablesCreated) {
      _initialized = true;
      return;
    }
    try {
      await _db.customStatement('''
        CREATE TABLE IF NOT EXISTS mosque_profiles (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          fajr_iqama TEXT,
          dhuhr_iqama TEXT,
          asr_iqama TEXT,
          maghrib_iqama TEXT,
          isha_iqama TEXT,
          jummah_time TEXT,
          reminder_minutes INTEGER DEFAULT 15,
          notes TEXT,
          updated_at TEXT NOT NULL
        )
      ''');
    } catch (_) {}
    _initialized = true;
  }

  Future<List<MosqueProfile>> getProfiles() async {
    await _ensureInit();
    try {
      final rows = await _db.customSelect(
        'SELECT id, name, fajr_iqama, dhuhr_iqama, asr_iqama, maghrib_iqama, isha_iqama, jummah_time, reminder_minutes, notes, updated_at FROM mosque_profiles',
      ).get();

      if (rows.isNotEmpty) {
        return rows.map((r) {
          return MosqueProfile(
            id: r.data['id'] as String,
            name: r.data['name'] as String,
            fajrIqama: r.data['fajr_iqama'] as String? ?? '',
            dhuhrIqama: r.data['dhuhr_iqama'] as String? ?? '',
            asrIqama: r.data['asr_iqama'] as String? ?? '',
            maghribIqama: r.data['maghrib_iqama'] as String? ?? '',
            ishaIqama: r.data['isha_iqama'] as String? ?? '',
            jummahTime: r.data['jummah_time'] as String? ?? '',
            reminderMinutes: r.data['reminder_minutes'] as int? ?? 15,
            notes: r.data['notes'] as String? ?? '',
            updatedAt: DateTime.tryParse(r.data['updated_at'] as String? ?? '') ?? DateTime.now(),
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
            .map((e) => MosqueProfile.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
        return list;
      } catch (_) {}
    }

    return [];
  }

  Future<void> saveProfile(MosqueProfile profile) async {
    await _ensureInit();
    try {
      await _db.customStatement('''
        INSERT INTO mosque_profiles (
          id, name, fajr_iqama, dhuhr_iqama, asr_iqama, maghrib_iqama, isha_iqama,
          jummah_time, reminder_minutes, notes, updated_at
        ) VALUES (
          '${profile.id}',
          '${profile.name.replaceAll("'", "''")}',
          '${profile.fajrIqama}',
          '${profile.dhuhrIqama}',
          '${profile.asrIqama}',
          '${profile.maghribIqama}',
          '${profile.ishaIqama}',
          '${profile.jummahTime}',
          ${profile.reminderMinutes},
          '${profile.notes.replaceAll("'", "''")}',
          '${profile.updatedAt.toIso8601String()}'
        )
        ON CONFLICT(id) DO UPDATE SET
          name = '${profile.name.replaceAll("'", "''")}',
          fajr_iqama = '${profile.fajrIqama}',
          dhuhr_iqama = '${profile.dhuhrIqama}',
          asr_iqama = '${profile.asrIqama}',
          maghrib_iqama = '${profile.maghribIqama}',
          isha_iqama = '${profile.ishaIqama}',
          jummah_time = '${profile.jummahTime}',
          reminder_minutes = ${profile.reminderMinutes},
          notes = '${profile.notes.replaceAll("'", "''")}',
          updated_at = '${profile.updatedAt.toIso8601String()}'
      ''');
    } catch (_) {}

    final list = await getProfiles();
    final index = list.indexWhere((p) => p.id == profile.id);
    if (index >= 0) {
      list[index] = profile;
    } else {
      list.add(profile);
    }
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setString(
      _prefKey,
      jsonEncode(list.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> deleteProfile(String id) async {
    await _ensureInit();
    try {
      await _db.customStatement("DELETE FROM mosque_profiles WHERE id = '$id'");
    } catch (_) {}

    final list = await getProfiles();
    list.removeWhere((p) => p.id == id);
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setString(
      _prefKey,
      jsonEncode(list.map((e) => e.toJson()).toList()),
    );
  }
}

class MosqueProfilesNotifier extends StateNotifier<List<MosqueProfile>> {
  MosqueProfilesNotifier(this._repo) : super([]) {
    _load();
  }

  final MosqueProfileRepository _repo;

  Future<void> _load() async {
    final list = await _repo.getProfiles();
    state = list;
  }

  Future<void> save(MosqueProfile profile) async {
    await _repo.saveProfile(profile);
    await _load();
  }

  Future<void> delete(String id) async {
    await _repo.deleteProfile(id);
    await _load();
  }

  Future<void> setDefault(String id) async {
    for (final p in state) {
      final updated = p.copyWith(isDefault: p.id == id);
      await _repo.saveProfile(updated);
    }
    await _load();
  }
}
