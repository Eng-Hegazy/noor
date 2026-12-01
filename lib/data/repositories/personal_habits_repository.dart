import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/providers/database_providers.dart';
import '../database/drift/noor_database.dart';
import '../models/personal_habit.dart';

final personalHabitsRepositoryProvider = Provider<PersonalHabitsRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return PersonalHabitsRepository(db);
});

final personalHabitsProvider =
    StateNotifierProvider<PersonalHabitsNotifier, List<PersonalHabit>>((ref) {
  final repo = ref.watch(personalHabitsRepositoryProvider);
  return PersonalHabitsNotifier(repo);
});

final dailyHabitCompletionsProvider = StateNotifierProvider.family<
    DailyHabitCompletionsNotifier, Set<String>, String>((ref, dateString) {
  final repo = ref.watch(personalHabitsRepositoryProvider);
  return DailyHabitCompletionsNotifier(repo, dateString);
});

class PersonalHabitsRepository {
  PersonalHabitsRepository(this._db, {SharedPreferences? prefs}) : _prefs = prefs;

  final NoorDatabase _db;
  final SharedPreferences? _prefs;

  static const String _habitsPrefKey = 'noor_personal_habits_v1';
  static const String _completionsPrefKey = 'noor_habit_completions_v1';
  bool _initialized = false;

  Future<void> _ensureInit() async {
    if (_initialized || NoorDatabase.auxiliaryTablesCreated) {
      _initialized = true;
      return;
    }
    try {
      await _db.customStatement('''
        CREATE TABLE IF NOT EXISTS personal_habits (
          id TEXT PRIMARY KEY,
          title TEXT NOT NULL,
          title_arabic TEXT NOT NULL,
          category TEXT NOT NULL,
          target_days INTEGER NOT NULL DEFAULT 7,
          is_archived INTEGER NOT NULL DEFAULT 0,
          created_at TEXT NOT NULL,
          icon_name TEXT NOT NULL DEFAULT 'star_outline'
        )
      ''');
      await _db.customStatement('''
        CREATE TABLE IF NOT EXISTS habit_completions (
          id TEXT PRIMARY KEY,
          habit_id TEXT NOT NULL,
          date_string TEXT NOT NULL,
          is_completed INTEGER NOT NULL DEFAULT 1
        )
      ''');
    } catch (_) {}
    _initialized = true;
  }

  Future<List<PersonalHabit>> getHabits() async {
    await _ensureInit();
    try {
      final rows = await _db.customSelect(
        'SELECT id, title, title_arabic, category, target_days, is_archived, created_at, icon_name '
        'FROM personal_habits WHERE is_archived = 0',
      ).get();

      if (rows.isNotEmpty) {
        return rows.map((r) {
          return PersonalHabit(
            id: r.data['id'] as String,
            title: r.data['title'] as String,
            titleArabic: r.data['title_arabic'] as String? ?? r.data['title'] as String,
            category: HabitCategory.values.firstWhere(
              (e) => e.name == r.data['category'],
              orElse: () => HabitCategory.worship,
            ),
            targetDaysPerWeek: r.data['target_days'] as int? ?? 7,
            isArchived: (r.data['is_archived'] as int) == 1,
            createdAt: DateTime.tryParse(r.data['created_at'] as String? ?? '') ?? DateTime.now(),
            iconName: r.data['icon_name'] as String? ?? 'star_outline',
          );
        }).toList();
      }
    } catch (_) {}

    // Fallback: SharedPreferences
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_habitsPrefKey);
    if (jsonStr != null && jsonStr.isNotEmpty) {
      try {
        final list = (jsonDecode(jsonStr) as List)
            .map((e) => PersonalHabit.fromJson(Map<String, dynamic>.from(e as Map)))
            .where((h) => !h.isArchived)
            .toList();
        return list;
      } catch (_) {}
    }

    return PersonalHabit.defaultHabits;
  }

  Future<void> saveHabit(PersonalHabit habit) async {
    await _ensureInit();
    try {
      await _db.customStatement('''
        INSERT INTO personal_habits (id, title, title_arabic, category, target_days, is_archived, created_at, icon_name)
        VALUES (
          '${habit.id}',
          '${habit.title.replaceAll("'", "''")}',
          '${habit.titleArabic.replaceAll("'", "''")}',
          '${habit.category.name}',
          ${habit.targetDaysPerWeek},
          ${habit.isArchived ? 1 : 0},
          '${habit.createdAt.toIso8601String()}',
          '${habit.iconName}'
        )
        ON CONFLICT(id) DO UPDATE SET
          title = '${habit.title.replaceAll("'", "''")}',
          title_arabic = '${habit.titleArabic.replaceAll("'", "''")}',
          category = '${habit.category.name}',
          target_days = ${habit.targetDaysPerWeek},
          is_archived = ${habit.isArchived ? 1 : 0},
          icon_name = '${habit.iconName}'
      ''');
    } catch (_) {}

    final habits = await getHabits();
    final index = habits.indexWhere((h) => h.id == habit.id);
    if (index >= 0) {
      habits[index] = habit;
    } else {
      habits.add(habit);
    }
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setString(
      _habitsPrefKey,
      jsonEncode(habits.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> archiveHabit(String id) async {
    await _ensureInit();
    try {
      await _db.customStatement(
        "UPDATE personal_habits SET is_archived = 1 WHERE id = '$id'",
      );
    } catch (_) {}

    final habits = await getHabits();
    habits.removeWhere((h) => h.id == id);
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setString(
      _habitsPrefKey,
      jsonEncode(habits.map((e) => e.toJson()).toList()),
    );
  }

  Future<Set<String>> getCompletedHabitIds(String dateString) async {
    await _ensureInit();
    final completed = <String>{};
    try {
      final rows = await _db.customSelect(
        "SELECT habit_id FROM habit_completions WHERE date_string = '$dateString' AND is_completed = 1",
      ).get();

      for (final r in rows) {
        completed.add(r.data['habit_id'] as String);
      }
      if (completed.isNotEmpty) return completed;
    } catch (_) {}

    // Fallback: SharedPreferences
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final key = '${_completionsPrefKey}_$dateString';
    final list = prefs.getStringList(key);
    if (list != null) {
      completed.addAll(list);
    }
    return completed;
  }

  Future<bool> toggleHabitCompletion(String habitId, String dateString) async {
    await _ensureInit();
    final id = '${habitId}_$dateString';
    final completedSet = await getCompletedHabitIds(dateString);
    final isCurrentlyCompleted = completedSet.contains(habitId);
    final newState = !isCurrentlyCompleted;

    try {
      if (newState) {
        await _db.customStatement('''
          INSERT INTO habit_completions (id, habit_id, date_string, is_completed)
          VALUES ('$id', '$habitId', '$dateString', 1)
          ON CONFLICT(id) DO UPDATE SET is_completed = 1
        ''');
      } else {
        await _db.customStatement(
          "DELETE FROM habit_completions WHERE id = '$id'",
        );
      }
    } catch (_) {}

    if (newState) {
      completedSet.add(habitId);
    } else {
      completedSet.remove(habitId);
    }

    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final key = '${_completionsPrefKey}_$dateString';
    await prefs.setStringList(key, completedSet.toList());
    return newState;
  }
}

class PersonalHabitsNotifier extends StateNotifier<List<PersonalHabit>> {
  PersonalHabitsNotifier(this._repo) : super(PersonalHabit.defaultHabits) {
    _load();
  }

  final PersonalHabitsRepository _repo;

  Future<void> _load() async {
    final list = await _repo.getHabits();
    state = list;
  }

  Future<void> addHabit(PersonalHabit habit) async {
    await _repo.saveHabit(habit);
    await _load();
  }

  Future<void> removeHabit(String id) async {
    await _repo.archiveHabit(id);
    await _load();
  }
}

class DailyHabitCompletionsNotifier extends StateNotifier<Set<String>> {
  DailyHabitCompletionsNotifier(this._repo, this._dateString) : super({}) {
    _load();
  }

  final PersonalHabitsRepository _repo;
  final String _dateString;

  Future<void> _load() async {
    final set = await _repo.getCompletedHabitIds(_dateString);
    state = set;
  }

  Future<void> toggle(String habitId) async {
    final isDone = await _repo.toggleHabitCompletion(habitId, _dateString);
    if (isDone) {
      state = {...state, habitId};
    } else {
      state = state.where((id) => id != habitId).toSet();
    }
  }
}
