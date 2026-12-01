import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/providers/database_providers.dart';
import '../database/drift/noor_database.dart';
import '../models/user_note.dart';

final userNotesRepositoryProvider = Provider<UserNotesRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return UserNotesRepository(db);
});

final userNotesProvider =
    StateNotifierProvider<UserNotesNotifier, List<UserNote>>((ref) {
  final repo = ref.watch(userNotesRepositoryProvider);
  return UserNotesNotifier(repo);
});

class UserNotesRepository {
  UserNotesRepository(this._db, {SharedPreferences? prefs}) : _prefs = prefs;

  final NoorDatabase _db;
  final SharedPreferences? _prefs;

  static const String _prefKey = 'noor_user_notes_v1';
  bool _initialized = false;

  Future<void> _ensureInit() async {
    if (_initialized || NoorDatabase.auxiliaryTablesCreated) {
      _initialized = true;
      return;
    }
    try {
      await _db.customStatement('''
        CREATE TABLE IF NOT EXISTS user_notes (
          id TEXT PRIMARY KEY,
          title TEXT NOT NULL,
          content TEXT NOT NULL,
          surah_number INTEGER,
          ayah_number INTEGER,
          tags TEXT,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL
        )
      ''');
    } catch (_) {}
    _initialized = true;
  }

  Future<List<UserNote>> getNotes() async {
    await _ensureInit();
    try {
      final rows = await _db.customSelect(
        'SELECT id, title, content, surah_number, ayah_number, tags, created_at, updated_at FROM user_notes ORDER BY updated_at DESC',
      ).get();

      if (rows.isNotEmpty) {
        return rows.map((r) {
          final tagsStr = r.data['tags'] as String? ?? '';
          final tags = tagsStr.isNotEmpty ? tagsStr.split(',') : <String>[];
          return UserNote(
            id: r.data['id'] as String,
            title: r.data['title'] as String,
            content: r.data['content'] as String,
            surahNumber: r.data['surah_number'] as int?,
            ayahNumber: r.data['ayah_number'] as int?,
            tags: tags,
            createdAt: DateTime.tryParse(r.data['created_at'] as String? ?? '') ?? DateTime.now(),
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
            .map((e) => UserNote.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
        return list;
      } catch (_) {}
    }

    return [];
  }

  Future<List<UserNote>> getNotesForAyah(int surah, int ayah) async {
    final all = await getNotes();
    return all.where((n) => n.surahNumber == surah && n.ayahNumber == ayah).toList();
  }

  Future<void> saveNote(UserNote note) async {
    await _ensureInit();
    final tagsStr = note.tags.join(',');
    final surahSql = note.surahNumber != null ? '${note.surahNumber}' : 'NULL';
    final ayahSql = note.ayahNumber != null ? '${note.ayahNumber}' : 'NULL';

    try {
      await _db.customStatement('''
        INSERT INTO user_notes (
          id, title, content, surah_number, ayah_number, tags, created_at, updated_at
        ) VALUES (
          '${note.id}',
          '${note.title.replaceAll("'", "''")}',
          '${note.content.replaceAll("'", "''")}',
          $surahSql,
          $ayahSql,
          '${tagsStr.replaceAll("'", "''")}',
          '${note.createdAt.toIso8601String()}',
          '${note.updatedAt.toIso8601String()}'
        )
        ON CONFLICT(id) DO UPDATE SET
          title = '${note.title.replaceAll("'", "''")}',
          content = '${note.content.replaceAll("'", "''")}',
          surah_number = $surahSql,
          ayah_number = $ayahSql,
          tags = '${tagsStr.replaceAll("'", "''")}',
          updated_at = '${note.updatedAt.toIso8601String()}'
      ''');
    } catch (_) {}

    final list = await getNotes();
    final index = list.indexWhere((n) => n.id == note.id);
    if (index >= 0) {
      list[index] = note;
    } else {
      list.insert(0, note);
    }
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setString(
      _prefKey,
      jsonEncode(list.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> deleteNote(String id) async {
    await _ensureInit();
    try {
      await _db.customStatement("DELETE FROM user_notes WHERE id = '$id'");
    } catch (_) {}

    final list = await getNotes();
    list.removeWhere((n) => n.id == id);
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setString(
      _prefKey,
      jsonEncode(list.map((e) => e.toJson()).toList()),
    );
  }
}

class UserNotesNotifier extends StateNotifier<List<UserNote>> {
  UserNotesNotifier(this._repo) : super([]) {
    _load();
  }

  final UserNotesRepository _repo;

  Future<void> _load() async {
    final list = await _repo.getNotes();
    state = list;
  }

  Future<void> save(UserNote note) async {
    await _repo.saveNote(note);
    await _load();
  }

  Future<void> delete(String id) async {
    await _repo.deleteNote(id);
    await _load();
  }
}
