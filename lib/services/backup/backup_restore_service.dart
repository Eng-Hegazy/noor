import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/providers/database_providers.dart';
import '../../data/database/drift/noor_database.dart';

enum RecoveryStatus {
  noRecoveryNeeded,
  recoveredSuccessfully,
  recoveryFailed,
  corruptJournal,
}

class RestoreRecoveryResult {
  const RestoreRecoveryResult({
    required this.status,
    this.errorMessage,
  });

  final RecoveryStatus status;
  final String? errorMessage;

  bool get isSuccess =>
      status == RecoveryStatus.noRecoveryNeeded ||
      status == RecoveryStatus.recoveredSuccessfully;

  static const noRecoveryNeeded = RestoreRecoveryResult(
    status: RecoveryStatus.noRecoveryNeeded,
  );
}

/// Exception thrown when user data operations (export, restore, or database access)
/// are attempted while an interrupted restore recovery is unresolved.
class RecoveryRequiredException implements Exception {
  const RecoveryRequiredException(this.result);

  final RestoreRecoveryResult result;

  @override
  String toString() =>
      'RecoveryRequiredException: Operation blocked because pending restore recovery '
      'did not succeed (status: ${result.status.name}, error: ${result.errorMessage}). '
      'Resolve recovery before accessing or mutating user data.';
}

class BackupRestoreResult {
  const BackupRestoreResult({
    required this.success,
    this.bookmarksCount = 0,
    this.tasbeehCount = 0,
    this.worshipRecordsCount = 0,
    this.notesCount = 0,
    this.habitsCount = 0,
    this.fastingCount = 0,
    this.qadaCount = 0,
    this.savedPlacesCount = 0,
    this.mosqueProfilesCount = 0,
    this.homeConfigsCount = 0,
    this.familyProfilesCount = 0,
    this.errorMessage,
  });

  final bool success;
  final int bookmarksCount;
  final int tasbeehCount;
  final int worshipRecordsCount;
  final int notesCount;
  final int habitsCount;
  final int fastingCount;
  final int qadaCount;
  final int savedPlacesCount;
  final int mosqueProfilesCount;
  final int homeConfigsCount;
  final int familyProfilesCount;
  final String? errorMessage;
}

class _SqliteSnapshot {
  _SqliteSnapshot({
    required this.bookmarks,
    required this.khatmah,
    required this.tasbeeh,
    required this.appSettings,
    required this.notifications,
    this.dailyWorship = const [],
    this.khatmahPlans = const [],
    this.userNotes = const [],
    this.personalHabits = const [],
    this.habitCompletions = const [],
    this.fastingRecords = const [],
    this.qadaCounters = const [],
    this.savedPlaces = const [],
    this.mosqueProfiles = const [],
    this.homeCardConfigs = const [],
  });

  final List<Map<String, dynamic>> bookmarks;
  final List<Map<String, dynamic>> khatmah;
  final List<Map<String, dynamic>> tasbeeh;
  final Map<String, dynamic>? appSettings;
  final List<Map<String, dynamic>> notifications;
  final List<Map<String, dynamic>> dailyWorship;
  final List<Map<String, dynamic>> khatmahPlans;
  final List<Map<String, dynamic>> userNotes;
  final List<Map<String, dynamic>> personalHabits;
  final List<Map<String, dynamic>> habitCompletions;
  final List<Map<String, dynamic>> fastingRecords;
  final List<Map<String, dynamic>> qadaCounters;
  final List<Map<String, dynamic>> savedPlaces;
  final List<Map<String, dynamic>> mosqueProfiles;
  final List<Map<String, dynamic>> homeCardConfigs;

  Map<String, dynamic> toJson() => {
        'bookmarks': bookmarks,
        'khatmah': khatmah,
        'tasbeeh': tasbeeh,
        'appSettings': appSettings,
        'notifications': notifications,
        'dailyWorship': dailyWorship,
        'khatmahPlans': khatmahPlans,
        'userNotes': userNotes,
        'personalHabits': personalHabits,
        'habitCompletions': habitCompletions,
        'fastingRecords': fastingRecords,
        'qadaCounters': qadaCounters,
        'savedPlaces': savedPlaces,
        'mosqueProfiles': mosqueProfiles,
        'homeCardConfigs': homeCardConfigs,
      };

  factory _SqliteSnapshot.fromJson(Map<String, dynamic> json) {
    return _SqliteSnapshot(
      bookmarks: (json['bookmarks'] as List? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList(),
      khatmah: (json['khatmah'] as List? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList(),
      tasbeeh: (json['tasbeeh'] as List? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList(),
      appSettings: json['appSettings'] != null
          ? Map<String, dynamic>.from(json['appSettings'] as Map)
          : null,
      notifications: (json['notifications'] as List? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList(),
      dailyWorship: (json['dailyWorship'] as List? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList(),
      khatmahPlans: (json['khatmahPlans'] as List? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList(),
      userNotes: (json['userNotes'] as List? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList(),
      personalHabits: (json['personalHabits'] as List? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList(),
      habitCompletions: (json['habitCompletions'] as List? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList(),
      fastingRecords: (json['fastingRecords'] as List? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList(),
      qadaCounters: (json['qadaCounters'] as List? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList(),
      savedPlaces: (json['savedPlaces'] as List? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList(),
      mosqueProfiles: (json['mosqueProfiles'] as List? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList(),
      homeCardConfigs: (json['homeCardConfigs'] as List? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList(),
    );
  }
}

/// Service providing offline, zero-cloud JSON export and import for user data.
///
/// Consistency Model & Recovery Safeguards:
/// NOOR user persistence currently spans two local storage mechanisms:
/// 1. SQLite via Drift (Bookmarks, KhatmahProgress, TasbeehCounters, AppSettings, NotificationPreferences).
/// 2. SharedPreferences (DailyWorshipRecords keyed by date).
///
/// Cross-Store Recovery Guarantees:
/// 1. Pre-flight Validation: Schema format, supported version (v1), field types, and range bounds
///    are verified before any storage mutation.
/// 2. Pre-restore Snapshot: Complete snapshots of all existing user records in both SQLite
///    and SharedPreferences are captured.
/// 3. Durable Journal: A restore journal (`noor_backup_restore_journal_v1`) is persisted with
///    status `in_progress` prior to mutating data.
/// 4. Staged Execution:
///    - Stage A: SQLite database updates execute inside a single Drift SQLite transaction.
///    - Stage B: SharedPreferences worship records are written.
/// 5. Compensating Rollback: If Stage B throws an exception, the service rolls back SQLite to
///    the pre-restore snapshot and restores SharedPreferences to its original state.
/// 6. Crash Recovery Safeguards:
///    - If rollback fails or the journal is corrupt, the journal key is NEVER deleted in a `finally` block;
///      it remains intact so recovery can be retried.
///    - The journal is removed ONLY after both SQLite and SharedPreferences are confirmed restored.
///    - Startup recovery ordering: [ensureInitialized] / [initializationFuture] must be awaited
///      before any app code or service reads or writes user data.
class BackupRestoreService {
  BackupRestoreService(
    this._db, {
    SharedPreferences? prefs,
    Future<void> Function(String key, String value)? onPrefWrite,
    Future<void> Function()? onSqliteRollbackHook,
    Future<void> Function()? onPrefsRollbackHook,
    bool autoInitialize = true,
  })  : _injectedPrefs = prefs,
        _defaultOnPrefWrite = onPrefWrite,
        _defaultOnSqliteRollbackHook = onSqliteRollbackHook,
        _defaultOnPrefsRollbackHook = onPrefsRollbackHook {
    if (autoInitialize) {
      _initializationFuture = recoverPendingRestore();
    } else {
      _initializationFuture =
          Future.value(RestoreRecoveryResult.noRecoveryNeeded);
    }
  }

  final NoorDatabase _db;
  final SharedPreferences? _injectedPrefs;
  final Future<void> Function(String key, String value)? _defaultOnPrefWrite;
  final Future<void> Function()? _defaultOnSqliteRollbackHook;
  final Future<void> Function()? _defaultOnPrefsRollbackHook;

  late Future<RestoreRecoveryResult> _initializationFuture;

  /// Future that completes when startup recovery of any interrupted restore finishes.
  Future<RestoreRecoveryResult> get initializationFuture =>
      _initializationFuture;

  /// Ensures that any pending restore recovery has fully completed before proceeding.
  Future<RestoreRecoveryResult> ensureInitialized() => _initializationFuture;

  /// Ensures that pending restore recovery has completed successfully.
  ///
  /// Throws [RecoveryRequiredException] if recovery returned [RecoveryStatus.recoveryFailed]
  /// or [RecoveryStatus.corruptJournal], preventing any caller from reading or mutating
  /// potentially inconsistent user data.
  Future<RestoreRecoveryResult> ensureReadyForOperations() async {
    final result = await ensureInitialized();
    if (!result.isSuccess) {
      throw RecoveryRequiredException(result);
    }
    return result;
  }

  /// Retries pending restore recovery.
  /// Updates [initializationFuture] and permits normal operations if successful.
  Future<RestoreRecoveryResult> retryRecovery({
    Future<void> Function()? onSqliteRollbackHook,
    Future<void> Function()? onPrefsRollbackHook,
  }) async {
    return recoverPendingRestore(
      onSqliteRollbackHook: onSqliteRollbackHook,
      onPrefsRollbackHook: onPrefsRollbackHook,
    );
  }

  static const int currentVersion = 2;
  static const int supportedVersion = 2;
  static const List<int> supportedVersions = [1, 2];
  static const String backupFormat = 'noor_backup';
  static const String restoreJournalKey = 'noor_backup_restore_journal_v1';

  Future<void> _ensureCustomTablesExist() async {
    if (NoorDatabase.auxiliaryTablesCreated) return;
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
      await _db.customStatement('''
        CREATE TABLE IF NOT EXISTS fasting_records (
          date_string TEXT PRIMARY KEY,
          fast_type TEXT NOT NULL,
          is_completed INTEGER NOT NULL DEFAULT 1,
          note TEXT
        )
      ''');
      await _db.customStatement('''
        CREATE TABLE IF NOT EXISTS qada_counters (
          counter_key TEXT PRIMARY KEY,
          count INTEGER NOT NULL DEFAULT 0
        )
      ''');
      await _db.customStatement('''
        CREATE TABLE IF NOT EXISTS saved_places (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          name_arabic TEXT NOT NULL,
          latitude REAL NOT NULL,
          longitude REAL NOT NULL,
          timezone_id TEXT NOT NULL,
          is_default INTEGER NOT NULL DEFAULT 0,
          place_type TEXT NOT NULL DEFAULT 'custom'
        )
      ''');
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
      await _db.customStatement('''
        CREATE TABLE IF NOT EXISTS home_card_configs (
          type TEXT PRIMARY KEY,
          display_order INTEGER NOT NULL,
          is_visible INTEGER NOT NULL DEFAULT 1
        )
      ''');
    } catch (_) {}
  }

  Future<SharedPreferences> _getPrefs() async {
    return _injectedPrefs ?? await SharedPreferences.getInstance();
  }

  /// Exports all user data into an offline JSON backup payload (V2 schema).
  ///
  /// Throws [RecoveryRequiredException] if recovery failed or journal is corrupt.
  Future<String> exportBackupJson() async {
    await ensureReadyForOperations();
    await _ensureCustomTablesExist();

    final bookmarks = await _db.select(_db.bookmarks).get();
    final khatmah = await _db.select(_db.khatmahProgress).get();
    final tasbeeh = await _db.select(_db.tasbeehCounters).get();
    final appSettings = await _db.select(_db.appSettings).getSingleOrNull();
    final notifications = await _db.select(_db.notificationPreferences).get();

    // Export Daily Worship Records from SQLite & legacy SharedPreferences
    final worshipFromDb = await _db.select(_db.dailyWorshipRecords).get();
    final worshipMap = <String, Map<String, dynamic>>{};

    for (final w in worshipFromDb) {
      worshipMap[w.dateString] = {
        'date': w.dateString,
        'fajr': w.fajr,
        'dhuhr': w.dhuhr,
        'asr': w.asr,
        'maghrib': w.maghrib,
        'isha': w.isha,
        'pages': w.quranPagesRead,
        'morningAdhkar': w.morningAdhkar,
        'eveningAdhkar': w.eveningAdhkar,
        'sleepAdhkar': w.sleepAdhkar,
        'isExcused': w.isExcused,
      };
    }

    final prefs = await _getPrefs();
    final worshipKeys =
        prefs.getKeys().where((k) => k.startsWith('worship_record_'));
    for (final key in worshipKeys) {
      final val = prefs.getString(key);
      if (val != null) {
        try {
          final decoded = jsonDecode(val);
          if (decoded is Map<String, dynamic>) {
            final dateKey = decoded['date'] as String? ??
                key.replaceFirst('worship_record_', '');
            if (!worshipMap.containsKey(dateKey)) {
              worshipMap[dateKey] = decoded;
            }
          }
        } catch (_) {}
      }
    }
    final worshipRecords = worshipMap.values.toList();

    // 1. User Notes
    List<Map<String, dynamic>> userNotes = [];
    try {
      final rows = await _db.customSelect(
        'SELECT id, title, content, surah_number, ayah_number, tags, created_at, updated_at FROM user_notes ORDER BY updated_at DESC',
      ).get();
      if (rows.isNotEmpty) {
        userNotes = rows.map((r) {
          final tagsStr = r.data['tags'] as String? ?? '';
          final tags = tagsStr.isNotEmpty ? tagsStr.split(',') : <String>[];
          return {
            'id': r.data['id'] as String,
            'title': r.data['title'] as String,
            'content': r.data['content'] as String,
            'surahNumber': r.data['surah_number'] as int?,
            'ayahNumber': r.data['ayah_number'] as int?,
            'tags': tags,
            'createdAt': r.data['created_at'] as String,
            'updatedAt': r.data['updated_at'] as String,
          };
        }).toList();
      }
    } catch (_) {}
    if (userNotes.isEmpty) {
      final rawNotes = prefs.getString('noor_user_notes_v1');
      if (rawNotes != null && rawNotes.isNotEmpty) {
        try {
          final list = jsonDecode(rawNotes) as List;
          userNotes =
              list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        } catch (_) {}
      }
    }

    // 2. Personal Habits
    List<Map<String, dynamic>> personalHabits = [];
    try {
      final rows = await _db.customSelect(
        'SELECT id, title, title_arabic, category, target_days, is_archived, created_at, icon_name FROM personal_habits',
      ).get();
      if (rows.isNotEmpty) {
        personalHabits = rows.map((r) {
          return {
            'id': r.data['id'] as String,
            'title': r.data['title'] as String,
            'titleArabic': r.data['title_arabic'] as String? ??
                r.data['title'] as String,
            'category': r.data['category'] as String,
            'targetDaysPerWeek': r.data['target_days'] as int? ?? 7,
            'isArchived': (r.data['is_archived'] as int) == 1,
            'createdAt': r.data['created_at'] as String,
            'iconName': r.data['icon_name'] as String? ?? 'star_outline',
          };
        }).toList();
      }
    } catch (_) {}
    if (personalHabits.isEmpty) {
      final rawHabits = prefs.getString('noor_personal_habits_v1');
      if (rawHabits != null && rawHabits.isNotEmpty) {
        try {
          final list = jsonDecode(rawHabits) as List;
          personalHabits =
              list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        } catch (_) {}
      }
    }

    // 3. Habit Completions
    List<Map<String, dynamic>> habitCompletions = [];
    try {
      final rows = await _db.customSelect(
        'SELECT id, habit_id, date_string, is_completed FROM habit_completions',
      ).get();
      if (rows.isNotEmpty) {
        habitCompletions = rows.map((r) {
          return {
            'id': r.data['id'] as String,
            'habitId': r.data['habit_id'] as String,
            'dateString': r.data['date_string'] as String,
            'isCompleted': (r.data['is_completed'] as int) == 1,
          };
        }).toList();
      }
    } catch (_) {}
    if (habitCompletions.isEmpty) {
      final completionKeys = prefs
          .getKeys()
          .where((k) => k.startsWith('noor_habit_completions_v1_'));
      for (final key in completionKeys) {
        final dateStr = key.replaceFirst('noor_habit_completions_v1_', '');
        final list = prefs.getStringList(key);
        if (list != null) {
          for (final habitId in list) {
            habitCompletions.add({
              'id': '${habitId}_$dateStr',
              'habitId': habitId,
              'dateString': dateStr,
              'isCompleted': true,
            });
          }
        }
      }
    }

    // 4. Fasting Records
    List<Map<String, dynamic>> fastingRecords = [];
    try {
      final rows = await _db.customSelect(
        'SELECT date_string, fast_type, is_completed, note FROM fasting_records ORDER BY date_string DESC',
      ).get();
      if (rows.isNotEmpty) {
        fastingRecords = rows.map((r) {
          return {
            'date': r.data['date_string'] as String,
            'type': r.data['fast_type'] as String,
            'isCompleted': (r.data['is_completed'] as int) == 1,
            'note': r.data['note'] as String?,
          };
        }).toList();
      }
    } catch (_) {}
    if (fastingRecords.isEmpty) {
      final rawFasting = prefs.getString('noor_fasting_records_v1');
      if (rawFasting != null && rawFasting.isNotEmpty) {
        try {
          final list = jsonDecode(rawFasting) as List;
          fastingRecords =
              list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        } catch (_) {}
      }
    }

    // 5. Qada Counters
    final Map<String, int> qadaCounters = {
      'fajr': 0,
      'dhuhr': 0,
      'asr': 0,
      'maghrib': 0,
      'isha': 0,
      'fastingDays': 0,
    };
    try {
      final rows = await _db.customSelect(
        'SELECT counter_key, count FROM qada_counters',
      ).get();
      if (rows.isNotEmpty) {
        for (final r in rows) {
          final k = r.data['counter_key'] as String;
          final c = r.data['count'] as int;
          if (qadaCounters.containsKey(k)) {
            qadaCounters[k] = c;
          }
        }
      } else {
        final rawQada = prefs.getString('noor_qada_counters_v1');
        if (rawQada != null && rawQada.isNotEmpty) {
          final decoded = jsonDecode(rawQada);
          if (decoded is Map<String, dynamic>) {
            for (final key in qadaCounters.keys) {
              if (decoded.containsKey(key) && decoded[key] is int) {
                qadaCounters[key] = decoded[key] as int;
              }
            }
          }
        }
      }
    } catch (_) {}

    // 6. Saved Places
    List<Map<String, dynamic>> savedPlaces = [];
    try {
      final rows = await _db.customSelect(
        'SELECT id, name, name_arabic, latitude, longitude, timezone_id, is_default, place_type FROM saved_places',
      ).get();
      if (rows.isNotEmpty) {
        savedPlaces = rows.map((r) {
          return {
            'id': r.data['id'] as String,
            'name': r.data['name'] as String,
            'nameArabic': r.data['name_arabic'] as String? ??
                r.data['name'] as String,
            'latitude': (r.data['latitude'] as num).toDouble(),
            'longitude': (r.data['longitude'] as num).toDouble(),
            'timezoneId': r.data['timezone_id'] as String,
            'isDefault': (r.data['is_default'] as int) == 1,
            'placeType': r.data['place_type'] as String? ?? 'custom',
          };
        }).toList();
      }
    } catch (_) {}
    if (savedPlaces.isEmpty) {
      final rawPlaces = prefs.getString('noor_saved_places_v1');
      if (rawPlaces != null && rawPlaces.isNotEmpty) {
        try {
          final list = jsonDecode(rawPlaces) as List;
          savedPlaces =
              list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        } catch (_) {}
      }
    }

    // 7. Mosque Profiles
    List<Map<String, dynamic>> mosqueProfiles = [];
    try {
      final rows = await _db.customSelect(
        'SELECT id, name, fajr_iqama, dhuhr_iqama, asr_iqama, maghrib_iqama, isha_iqama, jummah_time, reminder_minutes, notes, updated_at FROM mosque_profiles',
      ).get();
      if (rows.isNotEmpty) {
        mosqueProfiles = rows.map((r) {
          return {
            'id': r.data['id'] as String,
            'name': r.data['name'] as String,
            'fajrIqama': r.data['fajr_iqama'] as String? ?? '',
            'dhuhrIqama': r.data['dhuhr_iqama'] as String? ?? '',
            'asrIqama': r.data['asr_iqama'] as String? ?? '',
            'maghribIqama': r.data['maghrib_iqama'] as String? ?? '',
            'ishaIqama': r.data['isha_iqama'] as String? ?? '',
            'jummahTime': r.data['jummah_time'] as String? ?? '',
            'reminderMinutes': r.data['reminder_minutes'] as int? ?? 15,
            'notes': r.data['notes'] as String? ?? '',
            'updatedAt': r.data['updated_at'] as String,
          };
        }).toList();
      }
    } catch (_) {}
    if (mosqueProfiles.isEmpty) {
      final rawMosques = prefs.getString('noor_mosque_profiles_v1');
      if (rawMosques != null && rawMosques.isNotEmpty) {
        try {
          final list = jsonDecode(rawMosques) as List;
          mosqueProfiles =
              list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        } catch (_) {}
      }
    }

    // 8. Home Card Configs
    List<Map<String, dynamic>> homeCardConfigs = [];
    try {
      final rows = await _db.customSelect(
        'SELECT type, display_order, is_visible FROM home_card_configs ORDER BY display_order ASC',
      ).get();
      if (rows.isNotEmpty) {
        homeCardConfigs = rows.map((r) {
          return {
            'type': r.data['type'] as String,
            'order': r.data['display_order'] as int,
            'isVisible': (r.data['is_visible'] as int) == 1,
          };
        }).toList();
      }
    } catch (_) {}
    if (homeCardConfigs.isEmpty) {
      final rawConfigs = prefs.getString('noor_home_card_configs_v1');
      if (rawConfigs != null && rawConfigs.isNotEmpty) {
        try {
          final list = jsonDecode(rawConfigs) as List;
          homeCardConfigs =
              list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        } catch (_) {}
      }
    }

    // 9. Family Profiles & Active ID
    List<Map<String, dynamic>> familyProfiles = [];
    final rawProfiles = prefs.getString('noor_family_profiles_v1');
    final activeProfileId = prefs.getString('noor_active_profile_id_v1');
    if (rawProfiles != null && rawProfiles.isNotEmpty) {
      try {
        final list = jsonDecode(rawProfiles) as List;
        familyProfiles =
            list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      } catch (_) {}
    }

    final backupPayload = {
      'format': backupFormat,
      'version': currentVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'bookmarks': bookmarks
          .map(
            (b) => {
              'contentId': b.contentId,
              'createdAt': b.createdAt.toUtc().toIso8601String(),
              'note': b.note,
            },
          )
          .toList(),
      'khatmahProgress': khatmah
          .map(
            (k) => {
              'startedAt': k.startedAt.toUtc().toIso8601String(),
              'targetCompletionDate':
                  k.targetCompletionDate?.toUtc().toIso8601String(),
              'lastReadSurah': k.lastReadSurah,
              'lastReadAyah': k.lastReadAyah,
              'completedAt': k.completedAt?.toUtc().toIso8601String(),
            },
          )
          .toList(),
      'tasbeehCounters': tasbeeh
          .map(
            (t) => {
              'label': t.label,
              'count': t.count,
              'targetCount': t.targetCount,
              'lastResetAt': t.lastResetAt.toUtc().toIso8601String(),
            },
          )
          .toList(),
      'appSettings': appSettings != null
          ? {
              'languageCode': appSettings.languageCode,
              'themeMode': appSettings.themeMode,
              'calculationMethod': appSettings.calculationMethod,
              'madhhab': appSettings.madhhab,
              'manualAdjustmentMinutes': appSettings.manualAdjustmentMinutes,
            }
          : null,
      'notificationPreferences': notifications
          .map(
            (n) => {
              'prayerName': n.prayerName,
              'enabled': n.enabled,
              'offsetMinutes': n.offsetMinutes,
            },
          )
          .toList(),
      'worshipRecords': worshipRecords,
      'userNotes': userNotes,
      'personalHabits': personalHabits,
      'habitCompletions': habitCompletions,
      'fastingRecords': fastingRecords,
      'qadaCounters': qadaCounters,
      'savedPlaces': savedPlaces,
      'mosqueProfiles': mosqueProfiles,
      'homeCardConfigs': homeCardConfigs,
      'familyProfiles': familyProfiles,
      if (activeProfileId != null) 'activeProfileId': activeProfileId,
    };

    return const JsonEncoder.withIndent('  ').convert(backupPayload);
  }

  /// Restores user data from an offline JSON backup payload.
  ///
  /// Throws [RecoveryRequiredException] if recovery failed or journal is corrupt.
  Future<BackupRestoreResult> restoreBackupJson(
    String jsonString, {
    Future<void> Function(String key, String value)? onPrefWrite,
  }) async {
    await ensureReadyForOperations();

    final prefWriter = onPrefWrite ?? _defaultOnPrefWrite;

    // Phase 1: Syntactic parsing
    dynamic decoded;
    try {
      decoded = jsonDecode(jsonString);
    } catch (e) {
      return BackupRestoreResult(
        success: false,
        errorMessage: 'Invalid JSON syntax: malformed backup payload ($e)',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      return const BackupRestoreResult(
        success: false,
        errorMessage: 'Invalid backup format: root must be a JSON object',
      );
    }

    final payload = decoded;

    // Phase 2: Format & Version validation
    if (payload['format'] != backupFormat) {
      return BackupRestoreResult(
        success: false,
        errorMessage:
            'Invalid format: \'${payload['format']}\'. Expected \'$backupFormat\'',
      );
    }

    final version = payload['version'];
    if (version == null || version is! int) {
      return const BackupRestoreResult(
        success: false,
        errorMessage: 'Invalid backup: version must be an integer',
      );
    }

    if (!supportedVersions.contains(version)) {
      return BackupRestoreResult(
        success: false,
        errorMessage:
            'Unsupported backup version: $version. Currently supported version is $supportedVersion.',
      );
    }

    // Phase 3: Semantic schema & bounds validation
    final validationError = _validatePayloadData(payload);
    if (validationError != null) {
      return BackupRestoreResult(
        success: false,
        errorMessage: 'Validation failed: $validationError',
      );
    }

    // Phase 4: Staged Execution with Durable Journal and Compensating Rollback
    final prefs = await _getPrefs();
    final existingRelevantKeys = prefs.getKeys().where((k) {
      return k.startsWith('worship_record_') ||
          k.startsWith('noor_habit_completions_v1_') ||
          k == 'noor_user_notes_v1' ||
          k == 'noor_personal_habits_v1' ||
          k == 'noor_fasting_records_v1' ||
          k == 'noor_qada_counters_v1' ||
          k == 'noor_saved_places_v1' ||
          k == 'noor_mosque_profiles_v1' ||
          k == 'noor_home_card_configs_v1' ||
          k == 'noor_family_profiles_v1' ||
          k == 'noor_active_profile_id_v1';
    }).toList();

    final prefsSnapshot = <String, String>{};
    for (final k in existingRelevantKeys) {
      if (k.startsWith('noor_habit_completions_v1_')) {
        final list = prefs.getStringList(k);
        if (list != null) {
          prefsSnapshot[k] = jsonEncode(list);
          continue;
        }
      }
      final val = prefs.getString(k);
      if (val != null) {
        prefsSnapshot[k] = val;
      }
    }

    // Capture SQLite pre-restore snapshot
    final sqliteSnapshot = await _captureSqliteSnapshot();

    // Persist durable restore journal before modifying ANY persistent data
    final journalPayload = {
      'status': 'in_progress',
      'startedAt': DateTime.now().toUtc().toIso8601String(),
      'sqliteSnapshot': sqliteSnapshot.toJson(),
      'prefsSnapshot': prefsSnapshot,
    };
    await prefs.setString(restoreJournalKey, jsonEncode(journalPayload));

    final newlyAddedPrefsKeys = <String>{};
    int restoredBookmarks = 0;
    int restoredTasbeeh = 0;
    int restoredWorship = 0;
    int restoredNotes = 0;
    int restoredHabits = 0;
    int restoredFasting = 0;
    int restoredQada = 0;
    int restoredPlaces = 0;
    int restoredMosques = 0;
    int restoredHomeConfigs = 0;
    int restoredProfiles = 0;

    Future<void> writePref(String key, String value) async {
      if (!prefsSnapshot.containsKey(key)) {
        newlyAddedPrefsKeys.add(key);
      }
      if (prefWriter != null) {
        await prefWriter(key, value);
      } else {
        await prefs.setString(key, value);
      }
    }

    Future<void> writePrefList(String key, List<String> list) async {
      if (!prefsSnapshot.containsKey(key)) {
        newlyAddedPrefsKeys.add(key);
      }
      if (prefWriter != null) {
        await prefWriter(key, jsonEncode(list));
      } else {
        await prefs.setStringList(key, list);
      }
    }

    try {
      // Stage A: Transactional Database Update
      await _db.transaction(() async {
        await _ensureCustomTablesExist();

        // Bookmarks (preserving existing bookmarks with different contentIds)
        final rawBookmarks = payload['bookmarks'];
        if (rawBookmarks is List) {
          final bookmarksList = rawBookmarks;
          final uniqueBookmarks = <String, Map<String, dynamic>>{};
          for (final item in bookmarksList) {
            if (item is Map<String, dynamic>) {
              final cId = item['contentId'];
              if (cId is String) {
                uniqueBookmarks[cId] = item;
              }
            }
          }

          for (final raw in uniqueBookmarks.values) {
            final contentId = raw['contentId'] as String;
            final note = raw['note'] as String?;
            final createdAtStr = raw['createdAt'] as String?;
            final createdAt = createdAtStr != null
                ? DateTime.tryParse(createdAtStr) ?? DateTime.now()
                : DateTime.now();

            await _db.into(_db.bookmarks).insert(
                  BookmarksCompanion.insert(
                    contentId: contentId,
                    note: Value(note),
                    createdAt: Value(createdAt),
                  ),
                  mode: InsertMode.insertOrReplace,
                );
            restoredBookmarks++;
          }
        }

        // Khatmah Progress
        final rawKhatmah = payload['khatmahProgress'];
        if (rawKhatmah is List) {
          final khatmahList = rawKhatmah;
          for (final raw in khatmahList) {
            if (raw is Map<String, dynamic>) {
              final startedAt = DateTime.parse(raw['startedAt'] as String);
              final targetDateStr = raw['targetCompletionDate'] as String?;
              final targetDate = targetDateStr != null
                  ? DateTime.tryParse(targetDateStr)
                  : null;
              final lastReadSurah = raw['lastReadSurah'] as int?;
              final lastReadAyah = raw['lastReadAyah'] as int?;
              final completedAtStr = raw['completedAt'] as String?;
              final completedAt = completedAtStr != null
                  ? DateTime.tryParse(completedAtStr)
                  : null;

              await _db.into(_db.khatmahProgress).insert(
                    KhatmahProgressCompanion.insert(
                      startedAt: startedAt,
                      targetCompletionDate: Value(targetDate),
                      lastReadSurah: Value(lastReadSurah),
                      lastReadAyah: Value(lastReadAyah),
                      completedAt: Value(completedAt),
                    ),
                  );
            }
          }
        }

        // Tasbeeh Counters (non-destructive merge)
        final rawTasbeeh = payload['tasbeehCounters'];
        if (rawTasbeeh is List) {
          final tasbeehList = rawTasbeeh;
          final uniqueTasbeeh = <String, Map<String, dynamic>>{};
          for (final item in tasbeehList) {
            if (item is Map<String, dynamic>) {
              final lbl = item['label'];
              if (lbl is String) {
                uniqueTasbeeh[lbl] = item;
              }
            }
          }

          for (final raw in uniqueTasbeeh.values) {
            final label = raw['label'] as String;
            final count = raw['count'] as int;
            final targetCount = raw['targetCount'] as int?;
            final lastResetAtStr = raw['lastResetAt'] as String?;
            final lastResetAt = lastResetAtStr != null
                ? DateTime.tryParse(lastResetAtStr) ?? DateTime.now()
                : DateTime.now();

            final existing = await (_db.select(_db.tasbeehCounters)
                  ..where((t) => t.label.equals(label)))
                .getSingleOrNull();

            if (existing != null) {
              await (_db.update(_db.tasbeehCounters)
                    ..where((t) => t.id.equals(existing.id)))
                  .write(
                TasbeehCountersCompanion(
                  count: Value(count),
                  targetCount: Value(targetCount),
                  lastResetAt: Value(lastResetAt),
                ),
              );
            } else {
              await _db.into(_db.tasbeehCounters).insert(
                    TasbeehCountersCompanion.insert(
                      label: label,
                      count: Value(count),
                      targetCount: Value(targetCount),
                      lastResetAt: Value(lastResetAt),
                    ),
                  );
            }
            restoredTasbeeh++;
          }
        }

        // App Settings
        final rawSettings = payload['appSettings'];
        if (rawSettings is Map<String, dynamic>) {
          final languageCode = rawSettings['languageCode'] as String? ?? 'en';
          final themeMode = rawSettings['themeMode'] as String? ?? 'system';
          final calculationMethod =
              rawSettings['calculationMethod'] as String? ??
                  'muslim_world_league';
          final madhhab = rawSettings['madhhab'] as String? ?? 'shafi';
          final manualAdjustment =
              (rawSettings['manualAdjustmentMinutes'] as num?)?.toDouble() ??
                  0.0;

          await _db.into(_db.appSettings).insert(
                AppSettingsCompanion.insert(
                  id: const Value(1),
                  languageCode: Value(languageCode),
                  themeMode: Value(themeMode),
                  calculationMethod: Value(calculationMethod),
                  madhhab: Value(madhhab),
                  manualAdjustmentMinutes: Value(manualAdjustment),
                ),
                mode: InsertMode.insertOrReplace,
              );
        }

        // Notification Preferences
        final rawNotif = payload['notificationPreferences'];
        if (rawNotif is List) {
          final notifList = rawNotif;
          for (final raw in notifList) {
            if (raw is Map<String, dynamic>) {
              final prayerName = raw['prayerName'] as String;
              final enabled = raw['enabled'] as bool? ?? true;
              final offset = raw['offsetMinutes'] as int? ?? 0;

              final existing = await (_db.select(_db.notificationPreferences)
                    ..where((t) => t.prayerName.equals(prayerName)))
                  .getSingleOrNull();

              if (existing != null) {
                await (_db.update(_db.notificationPreferences)
                      ..where((t) => t.id.equals(existing.id)))
                    .write(
                  NotificationPreferencesCompanion(
                    enabled: Value(enabled),
                    offsetMinutes: Value(offset),
                  ),
                );
              } else {
                await _db.into(_db.notificationPreferences).insert(
                      NotificationPreferencesCompanion.insert(
                        prayerName: prayerName,
                        enabled: Value(enabled),
                        offsetMinutes: Value(offset),
                      ),
                    );
              }
            }
          }
        }

        // Daily Worship Records (SQLite)
        final rawWorshipInDb = payload['worshipRecords'];
        if (rawWorshipInDb is List) {
          for (final raw in rawWorshipInDb) {
            if (raw is Map<String, dynamic>) {
              final dateKey = raw['date'] as String;
              await _db.into(_db.dailyWorshipRecords).insertOnConflictUpdate(
                    DailyWorshipRecordsCompanion.insert(
                      dateString: dateKey,
                      fajr: Value(raw['fajr'] as bool? ?? false),
                      dhuhr: Value(raw['dhuhr'] as bool? ?? false),
                      asr: Value(raw['asr'] as bool? ?? false),
                      maghrib: Value(raw['maghrib'] as bool? ?? false),
                      isha: Value(raw['isha'] as bool? ?? false),
                      quranPagesRead: Value(raw['pages'] as int? ?? 0),
                      morningAdhkar:
                          Value(raw['morningAdhkar'] as bool? ?? false),
                      eveningAdhkar:
                          Value(raw['eveningAdhkar'] as bool? ?? false),
                      sleepAdhkar:
                          Value(raw['sleepAdhkar'] as bool? ?? false),
                      isExcused: Value(raw['isExcused'] as bool? ?? false),
                    ),
                  );
            }
          }
        }

        // User Notes (SQLite)
        final rawNotes = payload['userNotes'];
        if (rawNotes is List) {
          for (final raw in rawNotes) {
            if (raw is Map<String, dynamic>) {
              final id = raw['id'] as String;
              final title = raw['title'] as String? ?? '';
              final content = raw['content'] as String? ?? '';
              final surahNumber = raw['surahNumber'] as int?;
              final ayahNumber = raw['ayahNumber'] as int?;
              final rawTags = raw['tags'];
              final tagsStr =
                  rawTags is List ? rawTags.map((e) => e.toString()).join(',') : '';
              final createdAt = raw['createdAt'] as String? ??
                  DateTime.now().toUtc().toIso8601String();
              final updatedAt = raw['updatedAt'] as String? ??
                  DateTime.now().toUtc().toIso8601String();

              await _db.customStatement(
                '''
                INSERT OR REPLACE INTO user_notes (id, title, content, surah_number, ayah_number, tags, created_at, updated_at)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?)
                ''',
                [id, title, content, surahNumber, ayahNumber, tagsStr, createdAt, updatedAt],
              );
              restoredNotes++;
            }
          }
        }

        // Personal Habits (SQLite)
        final rawHabits = payload['personalHabits'];
        if (rawHabits is List) {
          for (final raw in rawHabits) {
            if (raw is Map<String, dynamic>) {
              final id = raw['id'] as String;
              final title = raw['title'] as String? ?? '';
              final titleArabic = raw['titleArabic'] as String? ?? title;
              final category = raw['category'] as String? ?? 'worship';
              final targetDays = raw['targetDaysPerWeek'] as int? ?? 7;
              final isArchived = (raw['isArchived'] as bool? ?? false) ? 1 : 0;
              final createdAt = raw['createdAt'] as String? ??
                  DateTime.now().toUtc().toIso8601String();
              final iconName = raw['iconName'] as String? ?? 'star_outline';

              await _db.customStatement(
                '''
                INSERT OR REPLACE INTO personal_habits (id, title, title_arabic, category, target_days, is_archived, created_at, icon_name)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?)
                ''',
                [id, title, titleArabic, category, targetDays, isArchived, createdAt, iconName],
              );
              restoredHabits++;
            }
          }
        }

        // Habit Completions (SQLite)
        final rawCompletions = payload['habitCompletions'];
        if (rawCompletions is List) {
          for (final raw in rawCompletions) {
            if (raw is Map<String, dynamic>) {
              final habitId = raw['habitId'] as String;
              final dateString = raw['dateString'] as String;
              final id = raw['id'] as String? ?? '${habitId}_$dateString';
              final isCompleted = (raw['isCompleted'] as bool? ?? true) ? 1 : 0;

              await _db.customStatement(
                '''
                INSERT OR REPLACE INTO habit_completions (id, habit_id, date_string, is_completed)
                VALUES (?, ?, ?, ?)
                ''',
                [id, habitId, dateString, isCompleted],
              );
            }
          }
        }

        // Fasting Records (SQLite)
        final rawFasting = payload['fastingRecords'];
        if (rawFasting is List) {
          for (final raw in rawFasting) {
            if (raw is Map<String, dynamic>) {
              final date = (raw['date'] ?? raw['dateString']) as String;
              final type = raw['type'] as String? ?? 'custom';
              final isCompleted = (raw['isCompleted'] as bool? ?? true) ? 1 : 0;
              final note = raw['note'] as String?;

              await _db.customStatement(
                '''
                INSERT OR REPLACE INTO fasting_records (date_string, fast_type, is_completed, note)
                VALUES (?, ?, ?, ?)
                ''',
                [date, type, isCompleted, note],
              );
              restoredFasting++;
            }
          }
        }

        // Qada Counters (SQLite)
        final rawQada = payload['qadaCounters'];
        if (rawQada is Map<String, dynamic>) {
          for (final entry in rawQada.entries) {
            if (entry.value is int) {
              await _db.customStatement(
                '''
                INSERT OR REPLACE INTO qada_counters (counter_key, count)
                VALUES (?, ?)
                ''',
                [entry.key, entry.value as int],
              );
              restoredQada++;
            }
          }
        }

        // Saved Places (SQLite)
        final rawPlaces = payload['savedPlaces'];
        if (rawPlaces is List) {
          for (final raw in rawPlaces) {
            if (raw is Map<String, dynamic>) {
              final id = raw['id'] as String;
              final name = raw['name'] as String;
              final nameArabic = raw['nameArabic'] as String? ?? name;
              final lat = (raw['latitude'] as num).toDouble();
              final lon = (raw['longitude'] as num).toDouble();
              final tz = raw['timezoneId'] as String;
              final isDefault = (raw['isDefault'] as bool? ?? false) ? 1 : 0;
              final placeType = raw['placeType'] as String? ?? 'custom';

              await _db.customStatement(
                '''
                INSERT OR REPLACE INTO saved_places (id, name, name_arabic, latitude, longitude, timezone_id, is_default, place_type)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?)
                ''',
                [id, name, nameArabic, lat, lon, tz, isDefault, placeType],
              );
              restoredPlaces++;
            }
          }
        }

        // Mosque Profiles (SQLite)
        final rawMosques = payload['mosqueProfiles'];
        if (rawMosques is List) {
          for (final raw in rawMosques) {
            if (raw is Map<String, dynamic>) {
              final id = raw['id'] as String;
              final name = raw['name'] as String;
              final fajr = raw['fajrIqama'] as String? ?? '';
              final dhuhr = raw['dhuhrIqama'] as String? ?? '';
              final asr = raw['asrIqama'] as String? ?? '';
              final maghrib = raw['maghribIqama'] as String? ?? '';
              final isha = raw['ishaIqama'] as String? ?? '';
              final jummah = raw['jummahTime'] as String? ?? '';
              final reminder = raw['reminderMinutes'] as int? ?? 15;
              final notes = raw['notes'] as String? ?? '';
              final updatedAt = raw['updatedAt'] as String? ??
                  DateTime.now().toUtc().toIso8601String();

              await _db.customStatement(
                '''
                INSERT OR REPLACE INTO mosque_profiles (id, name, fajr_iqama, dhuhr_iqama, asr_iqama, maghrib_iqama, isha_iqama, jummah_time, reminder_minutes, notes, updated_at)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                ''',
                [id, name, fajr, dhuhr, asr, maghrib, isha, jummah, reminder, notes, updatedAt],
              );
              restoredMosques++;
            }
          }
        }

        // Home Card Configs (SQLite)
        final rawConfigs = payload['homeCardConfigs'];
        if (rawConfigs is List) {
          for (final raw in rawConfigs) {
            if (raw is Map<String, dynamic>) {
              final type = raw['type'] as String;
              final order = raw['order'] as int;
              final isVis = (raw['isVisible'] as bool? ?? true) ? 1 : 0;

              await _db.customStatement(
                '''
                INSERT OR REPLACE INTO home_card_configs (type, display_order, is_visible)
                VALUES (?, ?, ?)
                ''',
                [type, order, isVis],
              );
              restoredHomeConfigs++;
            }
          }
        }
      });

      // Stage B: Write SharedPreferences records & sync feature caches
      final rawWorship = payload['worshipRecords'];
      if (rawWorship is List) {
        final worshipList = rawWorship;
        for (final raw in worshipList) {
          if (raw is Map<String, dynamic>) {
            final dateKey = raw['date'] as String;
            final key = 'worship_record_$dateKey';
            final encoded = jsonEncode(raw);
            await writePref(key, encoded);
            restoredWorship++;
          }
        }
      }

      // Sync user notes SharedPreferences mirror
      if (payload.containsKey('userNotes')) {
        final noteRows = await _db.customSelect(
          'SELECT id, title, content, surah_number, ayah_number, tags, created_at, updated_at FROM user_notes ORDER BY updated_at DESC',
        ).get();
        final notesToSave = noteRows.map((r) {
          final tagsStr = r.data['tags'] as String? ?? '';
          final tags = tagsStr.isNotEmpty ? tagsStr.split(',') : <String>[];
          return {
            'id': r.data['id'],
            'title': r.data['title'],
            'content': r.data['content'],
            'surahNumber': r.data['surah_number'],
            'ayahNumber': r.data['ayah_number'],
            'tags': tags,
            'createdAt': r.data['created_at'],
            'updatedAt': r.data['updated_at'],
          };
        }).toList();
        await writePref('noor_user_notes_v1', jsonEncode(notesToSave));
      }

      // Sync personal habits SharedPreferences mirror
      if (payload.containsKey('personalHabits')) {
        final habitRows = await _db.customSelect(
          'SELECT id, title, title_arabic, category, target_days, is_archived, created_at, icon_name FROM personal_habits WHERE is_archived = 0',
        ).get();
        final habitsToSave = habitRows.map((r) {
          return {
            'id': r.data['id'],
            'title': r.data['title'],
            'titleArabic': r.data['title_arabic'],
            'category': r.data['category'],
            'targetDaysPerWeek': r.data['target_days'],
            'isArchived': r.data['is_archived'] == 1,
            'createdAt': r.data['created_at'],
            'iconName': r.data['icon_name'],
          };
        }).toList();
        await writePref('noor_personal_habits_v1', jsonEncode(habitsToSave));
      }

      // Sync habit completions SharedPreferences mirror
      if (payload.containsKey('habitCompletions')) {
        final completionRows = await _db.customSelect(
          'SELECT habit_id, date_string FROM habit_completions WHERE is_completed = 1',
        ).get();
        final dateMap = <String, List<String>>{};
        for (final r in completionRows) {
          final hId = r.data['habit_id'] as String;
          final dStr = r.data['date_string'] as String;
          dateMap.putIfAbsent(dStr, () => []).add(hId);
        }
        for (final entry in dateMap.entries) {
          await writePrefList(
            'noor_habit_completions_v1_${entry.key}',
            entry.value,
          );
        }
      }

      // Sync fasting records SharedPreferences mirror
      if (payload.containsKey('fastingRecords')) {
        final fastingRows = await _db.customSelect(
          'SELECT date_string, fast_type, is_completed, note FROM fasting_records ORDER BY date_string DESC',
        ).get();
        final fastingToSave = fastingRows.map((r) {
          return {
            'date': r.data['date_string'],
            'type': r.data['fast_type'],
            'isCompleted': r.data['is_completed'] == 1,
            'note': r.data['note'],
          };
        }).toList();
        await writePref('noor_fasting_records_v1', jsonEncode(fastingToSave));
      }

      // Sync qada counters SharedPreferences mirror
      if (payload.containsKey('qadaCounters')) {
        final qadaRows = await _db.customSelect(
          'SELECT counter_key, count FROM qada_counters',
        ).get();
        final qadaMap = <String, int>{};
        for (final r in qadaRows) {
          qadaMap[r.data['counter_key'] as String] = r.data['count'] as int;
        }
        await writePref('noor_qada_counters_v1', jsonEncode(qadaMap));
      }

      // Sync saved places SharedPreferences mirror
      if (payload.containsKey('savedPlaces')) {
        final placeRows = await _db.customSelect(
          'SELECT id, name, name_arabic, latitude, longitude, timezone_id, is_default, place_type FROM saved_places',
        ).get();
        final placesToSave = placeRows.map((r) {
          return {
            'id': r.data['id'],
            'name': r.data['name'],
            'nameArabic': r.data['name_arabic'],
            'latitude': r.data['latitude'],
            'longitude': r.data['longitude'],
            'timezoneId': r.data['timezone_id'],
            'isDefault': r.data['is_default'] == 1,
            'placeType': r.data['place_type'],
          };
        }).toList();
        await writePref('noor_saved_places_v1', jsonEncode(placesToSave));
      }

      // Sync mosque profiles SharedPreferences mirror
      if (payload.containsKey('mosqueProfiles')) {
        final mosqueRows = await _db.customSelect(
          'SELECT id, name, fajr_iqama, dhuhr_iqama, asr_iqama, maghrib_iqama, isha_iqama, jummah_time, reminder_minutes, notes, updated_at FROM mosque_profiles',
        ).get();
        final mosquesToSave = mosqueRows.map((r) {
          return {
            'id': r.data['id'],
            'name': r.data['name'],
            'fajrIqama': r.data['fajr_iqama'],
            'dhuhrIqama': r.data['dhuhr_iqama'],
            'asrIqama': r.data['asr_iqama'],
            'maghribIqama': r.data['maghrib_iqama'],
            'ishaIqama': r.data['isha_iqama'],
            'jummahTime': r.data['jummah_time'],
            'reminderMinutes': r.data['reminder_minutes'],
            'notes': r.data['notes'],
            'updatedAt': r.data['updated_at'],
          };
        }).toList();
        await writePref('noor_mosque_profiles_v1', jsonEncode(mosquesToSave));
      }

      // Sync home card configs SharedPreferences mirror
      if (payload.containsKey('homeCardConfigs')) {
        final configRows = await _db.customSelect(
          'SELECT type, display_order, is_visible FROM home_card_configs ORDER BY display_order ASC',
        ).get();
        final configsToSave = configRows.map((r) {
          return {
            'type': r.data['type'],
            'order': r.data['display_order'],
            'isVisible': r.data['is_visible'] == 1,
          };
        }).toList();
        await writePref(
          'noor_home_card_configs_v1',
          jsonEncode(configsToSave),
        );
      }

      // Merge family profiles & active profile ID
      if (payload.containsKey('familyProfiles')) {
        final rawFam = payload['familyProfiles'];
        if (rawFam is List) {
          final existingJson = prefs.getString('noor_family_profiles_v1');
          final existingProfiles = <String, Map<String, dynamic>>{};
          if (existingJson != null && existingJson.isNotEmpty) {
            try {
              final list = jsonDecode(existingJson) as List;
              for (final p in list) {
                if (p is Map<String, dynamic> && p['id'] is String) {
                  existingProfiles[p['id'] as String] = p;
                }
              }
            } catch (_) {}
          }
          for (final item in rawFam) {
            if (item is Map<String, dynamic> && item['id'] is String) {
              existingProfiles[item['id'] as String] = item;
              restoredProfiles++;
            }
          }
          final mergedProfiles = existingProfiles.values.toList();
          await writePref(
            'noor_family_profiles_v1',
            jsonEncode(mergedProfiles),
          );

          final incomingActiveId = payload['activeProfileId'];
          if (incomingActiveId is String && incomingActiveId.isNotEmpty) {
            await writePref('noor_active_profile_id_v1', incomingActiveId);
          }
        }
      }

      // Successful completion: remove the durable journal
      await prefs.remove(restoreJournalKey);

      return BackupRestoreResult(
        success: true,
        bookmarksCount: restoredBookmarks,
        tasbeehCount: restoredTasbeeh,
        worshipRecordsCount: restoredWorship,
        notesCount: restoredNotes,
        habitsCount: restoredHabits,
        fastingCount: restoredFasting,
        qadaCount: restoredQada,
        savedPlacesCount: restoredPlaces,
        mosqueProfilesCount: restoredMosques,
        homeConfigsCount: restoredHomeConfigs,
        familyProfilesCount: restoredProfiles,
      );
    } catch (e) {
      // Compensating Rollback: Restore SQLite and SharedPreferences to pre-restore snapshots
      try {
        await _rollbackSqlite(sqliteSnapshot);
        await _rollbackPrefs(prefs, prefsSnapshot, newlyAddedPrefsKeys);
        // Remove journal only when rollback succeeds!
        await prefs.remove(restoreJournalKey);
      } catch (rollbackError) {
        // If immediate rollback fails, keep journal intact so startup recovery can retry
        return BackupRestoreResult(
          success: false,
          errorMessage:
              'Restore failed and immediate rollback also failed ($rollbackError). '
              'Journal preserved for startup recovery retry.',
        );
      }

      return BackupRestoreResult(
        success: false,
        errorMessage:
            'Restore failed and changes were rolled back to original state: $e',
      );
    }
  }

  /// Captures the pre-restore state of all user tables in SQLite.
  Future<_SqliteSnapshot> _captureSqliteSnapshot() async {
    await _ensureCustomTablesExist();

    final bookmarks = await _db.select(_db.bookmarks).get();
    final khatmah = await _db.select(_db.khatmahProgress).get();
    final tasbeeh = await _db.select(_db.tasbeehCounters).get();
    final appSettings = await _db.select(_db.appSettings).getSingleOrNull();
    final notifications = await _db.select(_db.notificationPreferences).get();
    final worship = await _db.select(_db.dailyWorshipRecords).get();
    final plans = await _db.select(_db.khatmahPlans).get();

    List<Map<String, dynamic>> notesRows = [];
    try {
      final rows = await _db.customSelect('SELECT * FROM user_notes').get();
      notesRows = rows.map((r) => Map<String, dynamic>.from(r.data)).toList();
    } catch (_) {}

    List<Map<String, dynamic>> habitsRows = [];
    try {
      final rows = await _db.customSelect('SELECT * FROM personal_habits').get();
      habitsRows = rows.map((r) => Map<String, dynamic>.from(r.data)).toList();
    } catch (_) {}

    List<Map<String, dynamic>> completionsRows = [];
    try {
      final rows = await _db.customSelect('SELECT * FROM habit_completions').get();
      completionsRows = rows.map((r) => Map<String, dynamic>.from(r.data)).toList();
    } catch (_) {}

    List<Map<String, dynamic>> fastingRows = [];
    try {
      final rows = await _db.customSelect('SELECT * FROM fasting_records').get();
      fastingRows = rows.map((r) => Map<String, dynamic>.from(r.data)).toList();
    } catch (_) {}

    List<Map<String, dynamic>> qadaRows = [];
    try {
      final rows = await _db.customSelect('SELECT * FROM qada_counters').get();
      qadaRows = rows.map((r) => Map<String, dynamic>.from(r.data)).toList();
    } catch (_) {}

    List<Map<String, dynamic>> placesRows = [];
    try {
      final rows = await _db.customSelect('SELECT * FROM saved_places').get();
      placesRows = rows.map((r) => Map<String, dynamic>.from(r.data)).toList();
    } catch (_) {}

    List<Map<String, dynamic>> mosqueRows = [];
    try {
      final rows = await _db.customSelect('SELECT * FROM mosque_profiles').get();
      mosqueRows = rows.map((r) => Map<String, dynamic>.from(r.data)).toList();
    } catch (_) {}

    List<Map<String, dynamic>> configRows = [];
    try {
      final rows = await _db.customSelect('SELECT * FROM home_card_configs').get();
      configRows = rows.map((r) => Map<String, dynamic>.from(r.data)).toList();
    } catch (_) {}

    return _SqliteSnapshot(
      bookmarks: bookmarks
          .map(
            (b) => {
              'contentId': b.contentId,
              'note': b.note,
              'createdAt': b.createdAt.toUtc().toIso8601String(),
            },
          )
          .toList(),
      khatmah: khatmah
          .map(
            (k) => {
              'startedAt': k.startedAt.toUtc().toIso8601String(),
              'targetCompletionDate':
                  k.targetCompletionDate?.toUtc().toIso8601String(),
              'lastReadSurah': k.lastReadSurah,
              'lastReadAyah': k.lastReadAyah,
              'completedAt': k.completedAt?.toUtc().toIso8601String(),
            },
          )
          .toList(),
      tasbeeh: tasbeeh
          .map(
            (t) => {
              'label': t.label,
              'count': t.count,
              'targetCount': t.targetCount,
              'lastResetAt': t.lastResetAt.toUtc().toIso8601String(),
            },
          )
          .toList(),
      appSettings: appSettings != null
          ? {
              'languageCode': appSettings.languageCode,
              'themeMode': appSettings.themeMode,
              'calculationMethod': appSettings.calculationMethod,
              'madhhab': appSettings.madhhab,
              'manualAdjustmentMinutes': appSettings.manualAdjustmentMinutes,
            }
          : null,
      notifications: notifications
          .map(
            (n) => {
              'prayerName': n.prayerName,
              'enabled': n.enabled,
              'offsetMinutes': n.offsetMinutes,
            },
          )
          .toList(),
      dailyWorship: worship
          .map(
            (w) => {
              'date': w.dateString,
              'fajr': w.fajr,
              'dhuhr': w.dhuhr,
              'asr': w.asr,
              'maghrib': w.maghrib,
              'isha': w.isha,
              'pages': w.quranPagesRead,
              'morningAdhkar': w.morningAdhkar,
              'eveningAdhkar': w.eveningAdhkar,
              'sleepAdhkar': w.sleepAdhkar,
              'isExcused': w.isExcused,
            },
          )
          .toList(),
      khatmahPlans: plans
          .map(
            (p) => {
              'isActive': p.isActive,
              'targetDays': p.targetDays,
              'startDate': p.startDate.toUtc().toIso8601String(),
              'startPage': p.startPage,
              'currentPage': p.currentPage,
              'dailyPagesReadToday': p.dailyPagesReadToday,
              'lastReadDate': p.lastReadDate.toUtc().toIso8601String(),
            },
          )
          .toList(),
      userNotes: notesRows,
      personalHabits: habitsRows,
      habitCompletions: completionsRows,
      fastingRecords: fastingRows,
      qadaCounters: qadaRows,
      savedPlaces: placesRows,
      mosqueProfiles: mosqueRows,
      homeCardConfigs: configRows,
    );
  }

  /// Restores all user tables in SQLite from a snapshot.
  Future<void> _rollbackSqlite(_SqliteSnapshot snapshot) async {
    await _db.transaction(() async {
      await _ensureCustomTablesExist();

      // 1. Roll back Bookmarks
      await _db.delete(_db.bookmarks).go();
      for (final b in snapshot.bookmarks) {
        final contentId = b['contentId'] as String;
        final note = b['note'] as String?;
        final createdAtStr = b['createdAt'] as String?;
        final createdAt = createdAtStr != null
            ? DateTime.tryParse(createdAtStr) ?? DateTime.now()
            : DateTime.now();

        await _db.into(_db.bookmarks).insert(
              BookmarksCompanion.insert(
                contentId: contentId,
                note: Value(note),
                createdAt: Value(createdAt),
              ),
            );
      }

      // 2. Roll back Khatmah
      await _db.delete(_db.khatmahProgress).go();
      for (final k in snapshot.khatmah) {
        final startedAt = DateTime.parse(k['startedAt'] as String);
        final targetDateStr = k['targetCompletionDate'] as String?;
        final targetDate =
            targetDateStr != null ? DateTime.tryParse(targetDateStr) : null;
        final lastReadSurah = k['lastReadSurah'] as int?;
        final lastReadAyah = k['lastReadAyah'] as int?;
        final completedAtStr = k['completedAt'] as String?;
        final completedAt =
            completedAtStr != null ? DateTime.tryParse(completedAtStr) : null;

        await _db.into(_db.khatmahProgress).insert(
              KhatmahProgressCompanion.insert(
                startedAt: startedAt,
                targetCompletionDate: Value(targetDate),
                lastReadSurah: Value(lastReadSurah),
                lastReadAyah: Value(lastReadAyah),
                completedAt: Value(completedAt),
              ),
            );
      }

      // 3. Roll back Tasbeeh
      await _db.delete(_db.tasbeehCounters).go();
      for (final t in snapshot.tasbeeh) {
        final label = t['label'] as String;
        final count = t['count'] as int;
        final targetCount = t['targetCount'] as int?;
        final lastResetAtStr = t['lastResetAt'] as String?;
        final lastResetAt = lastResetAtStr != null
            ? DateTime.tryParse(lastResetAtStr) ?? DateTime.now()
            : DateTime.now();

        await _db.into(_db.tasbeehCounters).insert(
              TasbeehCountersCompanion.insert(
                label: label,
                count: Value(count),
                targetCount: Value(targetCount),
                lastResetAt: Value(lastResetAt),
              ),
            );
      }

      // 4. Roll back AppSettings
      await _db.delete(_db.appSettings).go();
      if (snapshot.appSettings != null) {
        final s = snapshot.appSettings!;
        await _db.into(_db.appSettings).insert(
              AppSettingsCompanion.insert(
                id: const Value(1),
                languageCode: Value(s['languageCode'] as String? ?? 'en'),
                themeMode: Value(s['themeMode'] as String? ?? 'system'),
                calculationMethod: Value(
                  s['calculationMethod'] as String? ?? 'muslim_world_league',
                ),
                madhhab: Value(s['madhhab'] as String? ?? 'shafi'),
                manualAdjustmentMinutes: Value(
                  (s['manualAdjustmentMinutes'] as num?)?.toDouble() ?? 0.0,
                ),
              ),
            );
      }

      // 5. Roll back Notification Preferences
      await _db.delete(_db.notificationPreferences).go();
      for (final n in snapshot.notifications) {
        final prayerName = n['prayerName'] as String;
        final enabled = n['enabled'] as bool? ?? true;
        final offset = n['offsetMinutes'] as int? ?? 0;

        await _db.into(_db.notificationPreferences).insert(
              NotificationPreferencesCompanion.insert(
                prayerName: prayerName,
                enabled: Value(enabled),
                offsetMinutes: Value(offset),
              ),
            );
      }

      // 6. Roll back Daily Worship Records
      await _db.delete(_db.dailyWorshipRecords).go();
      for (final w in snapshot.dailyWorship) {
        await _db.into(_db.dailyWorshipRecords).insert(
              DailyWorshipRecordsCompanion.insert(
                dateString: w['date'] as String,
                fajr: Value(w['fajr'] as bool? ?? false),
                dhuhr: Value(w['dhuhr'] as bool? ?? false),
                asr: Value(w['asr'] as bool? ?? false),
                maghrib: Value(w['maghrib'] as bool? ?? false),
                isha: Value(w['isha'] as bool? ?? false),
                quranPagesRead: Value(w['pages'] as int? ?? 0),
                morningAdhkar: Value(w['morningAdhkar'] as bool? ?? false),
                eveningAdhkar: Value(w['eveningAdhkar'] as bool? ?? false),
                sleepAdhkar: Value(w['sleepAdhkar'] as bool? ?? false),
                isExcused: Value(w['isExcused'] as bool? ?? false),
              ),
            );
      }

      // 7. Roll back Khatmah Plans
      await _db.delete(_db.khatmahPlans).go();
      for (final p in snapshot.khatmahPlans) {
        await _db.into(_db.khatmahPlans).insert(
              KhatmahPlansCompanion.insert(
                isActive: Value(p['isActive'] as bool? ?? false),
                targetDays: Value(p['targetDays'] as int? ?? 30),
                startDate: DateTime.parse(p['startDate'] as String),
                startPage: Value(p['startPage'] as int? ?? 1),
                currentPage: Value(p['currentPage'] as int? ?? 1),
                dailyPagesReadToday:
                    Value(p['dailyPagesReadToday'] as int? ?? 0),
                lastReadDate: DateTime.parse(p['lastReadDate'] as String),
              ),
            );
      }

      // 8. Roll back user_notes
      await _db.customStatement('DELETE FROM user_notes');
      for (final n in snapshot.userNotes) {
        await _db.customStatement(
          '''
          INSERT INTO user_notes (id, title, content, surah_number, ayah_number, tags, created_at, updated_at)
          VALUES (?, ?, ?, ?, ?, ?, ?, ?)
          ''',
          [
            n['id'],
            n['title'],
            n['content'],
            n['surah_number'],
            n['ayah_number'],
            n['tags'],
            n['created_at'],
            n['updated_at'],
          ],
        );
      }

      // 9. Roll back personal_habits
      await _db.customStatement('DELETE FROM personal_habits');
      for (final h in snapshot.personalHabits) {
        await _db.customStatement(
          '''
          INSERT INTO personal_habits (id, title, title_arabic, category, target_days, is_archived, created_at, icon_name)
          VALUES (?, ?, ?, ?, ?, ?, ?, ?)
          ''',
          [
            h['id'],
            h['title'],
            h['title_arabic'],
            h['category'],
            h['target_days'],
            h['is_archived'],
            h['created_at'],
            h['icon_name'],
          ],
        );
      }

      // 10. Roll back habit_completions
      await _db.customStatement('DELETE FROM habit_completions');
      for (final c in snapshot.habitCompletions) {
        await _db.customStatement(
          '''
          INSERT INTO habit_completions (id, habit_id, date_string, is_completed)
          VALUES (?, ?, ?, ?)
          ''',
          [c['id'], c['habit_id'], c['date_string'], c['is_completed']],
        );
      }

      // 11. Roll back fasting_records
      await _db.customStatement('DELETE FROM fasting_records');
      for (final f in snapshot.fastingRecords) {
        await _db.customStatement(
          '''
          INSERT INTO fasting_records (date_string, fast_type, is_completed, note)
          VALUES (?, ?, ?, ?)
          ''',
          [f['date_string'], f['fast_type'], f['is_completed'], f['note']],
        );
      }

      // 12. Roll back qada_counters
      await _db.customStatement('DELETE FROM qada_counters');
      for (final q in snapshot.qadaCounters) {
        await _db.customStatement(
          '''
          INSERT INTO qada_counters (counter_key, count)
          VALUES (?, ?)
          ''',
          [q['counter_key'], q['count']],
        );
      }

      // 13. Roll back saved_places
      await _db.customStatement('DELETE FROM saved_places');
      for (final p in snapshot.savedPlaces) {
        await _db.customStatement(
          '''
          INSERT INTO saved_places (id, name, name_arabic, latitude, longitude, timezone_id, is_default, place_type)
          VALUES (?, ?, ?, ?, ?, ?, ?, ?)
          ''',
          [
            p['id'],
            p['name'],
            p['name_arabic'],
            p['latitude'],
            p['longitude'],
            p['timezone_id'],
            p['is_default'],
            p['place_type'],
          ],
        );
      }

      // 14. Roll back mosque_profiles
      await _db.customStatement('DELETE FROM mosque_profiles');
      for (final m in snapshot.mosqueProfiles) {
        await _db.customStatement(
          '''
          INSERT INTO mosque_profiles (id, name, fajr_iqama, dhuhr_iqama, asr_iqama, maghrib_iqama, isha_iqama, jummah_time, reminder_minutes, notes, updated_at)
          VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
          ''',
          [
            m['id'],
            m['name'],
            m['fajr_iqama'],
            m['dhuhr_iqama'],
            m['asr_iqama'],
            m['maghrib_iqama'],
            m['isha_iqama'],
            m['jummah_time'],
            m['reminder_minutes'],
            m['notes'],
            m['updated_at'],
          ],
        );
      }

      // 15. Roll back home_card_configs
      await _db.customStatement('DELETE FROM home_card_configs');
      for (final c in snapshot.homeCardConfigs) {
        await _db.customStatement(
          '''
          INSERT INTO home_card_configs (type, display_order, is_visible)
          VALUES (?, ?, ?)
          ''',
          [c['type'], c['display_order'], c['is_visible']],
        );
      }
    });
  }

  /// Restores SharedPreferences to its pre-restore state.
  Future<void> _rollbackPrefs(
    SharedPreferences prefs,
    Map<String, String> prefsSnapshot, [
    Set<String>? newlyAddedKeys,
  ]) async {
    // 1. Remove keys added during restore or keys not in pre-restore snapshot
    if (newlyAddedKeys != null && newlyAddedKeys.isNotEmpty) {
      for (final key in newlyAddedKeys) {
        await prefs.remove(key);
      }
    } else {
      final currentKeys = prefs.getKeys().where((k) {
        return k.startsWith('worship_record_') ||
            k.startsWith('noor_habit_completions_v1_') ||
            k == 'noor_user_notes_v1' ||
            k == 'noor_personal_habits_v1' ||
            k == 'noor_fasting_records_v1' ||
            k == 'noor_qada_counters_v1' ||
            k == 'noor_saved_places_v1' ||
            k == 'noor_mosque_profiles_v1' ||
            k == 'noor_home_card_configs_v1' ||
            k == 'noor_family_profiles_v1' ||
            k == 'noor_active_profile_id_v1';
      }).toList();
      for (final key in currentKeys) {
        if (!prefsSnapshot.containsKey(key)) {
          await prefs.remove(key);
        }
      }
    }

    // 2. Restore pre-restore values for preserved keys
    for (final entry in prefsSnapshot.entries) {
      if (entry.key.startsWith('noor_habit_completions_v1_')) {
        try {
          final decoded = jsonDecode(entry.value);
          if (decoded is List) {
            await prefs.setStringList(entry.key, decoded.cast<String>());
            continue;
          }
        } catch (_) {}
      }
      await prefs.setString(entry.key, entry.value);
    }
  }

  /// Inspects durable storage for an incomplete restore journal left behind by an
  /// unexpected app termination, process kill, or crash.
  ///
  /// Guarantees:
  /// - If no journal exists, returns [RecoveryStatus.noRecoveryNeeded].
  /// - If the journal is malformed or missing required snapshot fields, the journal
  ///   is NOT deleted, and [RecoveryStatus.corruptJournal] is returned with details.
  /// - If rollback fails (e.g. SQLite error), the journal remains intact for a later
  ///   retry, and [RecoveryStatus.recoveryFailed] is returned.
  /// - The journal is removed from storage ONLY after both SQLite and SharedPreferences
  ///   have been successfully restored.
  Future<RestoreRecoveryResult> recoverPendingRestore({
    Future<void> Function()? onSqliteRollbackHook,
    Future<void> Function()? onPrefsRollbackHook,
  }) async {
    final sqliteHook = onSqliteRollbackHook ?? _defaultOnSqliteRollbackHook;
    final prefsHook = onPrefsRollbackHook ?? _defaultOnPrefsRollbackHook;

    final result = await _executePendingRestoreRecovery(
      sqliteHook: sqliteHook,
      prefsHook: prefsHook,
    );
    _initializationFuture = Future.value(result);
    return result;
  }

  Future<RestoreRecoveryResult> _executePendingRestoreRecovery({
    required Future<void> Function()? sqliteHook,
    required Future<void> Function()? prefsHook,
  }) async {
    final prefs = await _getPrefs();
    final journalRaw = prefs.getString(restoreJournalKey);
    if (journalRaw == null) {
      return RestoreRecoveryResult.noRecoveryNeeded;
    }

    // Step 1: Syntactic parsing
    dynamic decoded;
    try {
      decoded = jsonDecode(journalRaw);
    } catch (e) {
      // Do NOT delete the malformed journal; keep it intact for investigation/retry
      return RestoreRecoveryResult(
        status: RecoveryStatus.corruptJournal,
        errorMessage: 'Malformed journal JSON syntax: $e',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      return const RestoreRecoveryResult(
        status: RecoveryStatus.corruptJournal,
        errorMessage: 'Invalid journal: root is not a JSON object',
      );
    }

    final journal = decoded;

    // Step 2: Validate required journal structure
    if (journal['status'] != 'in_progress') {
      return const RestoreRecoveryResult(
        status: RecoveryStatus.corruptJournal,
        errorMessage: 'Journal status is not \'in_progress\'',
      );
    }

    final sqliteSnapshotJson = journal['sqliteSnapshot'];
    final prefsSnapshotRaw = journal['prefsSnapshot'];

    if (sqliteSnapshotJson == null ||
        sqliteSnapshotJson is! Map<String, dynamic>) {
      return const RestoreRecoveryResult(
        status: RecoveryStatus.corruptJournal,
        errorMessage: 'Journal is missing valid \'sqliteSnapshot\' object',
      );
    }

    if (prefsSnapshotRaw == null || prefsSnapshotRaw is! Map<String, dynamic>) {
      return const RestoreRecoveryResult(
        status: RecoveryStatus.corruptJournal,
        errorMessage: 'Journal is missing valid \'prefsSnapshot\' object',
      );
    }

    final _SqliteSnapshot sqliteSnapshot;
    final Map<String, String> prefsSnapshot;

    try {
      sqliteSnapshot = _SqliteSnapshot.fromJson(sqliteSnapshotJson);
      prefsSnapshot =
          prefsSnapshotRaw.map((k, v) => MapEntry(k, v.toString()));
    } catch (e) {
      return RestoreRecoveryResult(
        status: RecoveryStatus.corruptJournal,
        errorMessage: 'Failed to deserialize snapshots from journal: $e',
      );
    }

    // Step 3: Execute rollback across stores
    try {
      if (sqliteHook != null) {
        await sqliteHook();
      }

      // Rollback SQLite to pre-restore snapshot
      await _rollbackSqlite(sqliteSnapshot);

      if (prefsHook != null) {
        await prefsHook();
      }

      // Rollback SharedPreferences to pre-restore snapshot
      await _rollbackPrefs(prefs, prefsSnapshot);

      // Step 4: Remove journal ONLY AFTER both stores have been successfully restored!
      await prefs.remove(restoreJournalKey);

      return const RestoreRecoveryResult(
        status: RecoveryStatus.recoveredSuccessfully,
      );
    } catch (e) {
      // CRITICAL: Do NOT delete the journal! Keep it intact so recovery can be retried.
      return RestoreRecoveryResult(
        status: RecoveryStatus.recoveryFailed,
        errorMessage: 'Recovery rollback failed: $e',
      );
    }
  }

  /// Validates field types and values ranges before modifying database or preferences.
  String? _validatePayloadData(Map<String, dynamic> root) {
    // 1. Bookmarks validation
    if (root.containsKey('bookmarks')) {
      if (root['bookmarks'] is! List) {
        return '\'bookmarks\' field must be a list';
      }
      for (final (idx, item) in (root['bookmarks'] as List).indexed) {
        if (item is! Map<String, dynamic>) {
          return 'bookmarks[$idx] must be a JSON object';
        }
        final contentId = item['contentId'];
        if (contentId is! String || contentId.trim().isEmpty) {
          return 'bookmarks[$idx].contentId must be a non-empty string';
        }
        if (contentId.length > 255) {
          return 'bookmarks[$idx].contentId exceeds maximum length of 255 characters';
        }
        final note = item['note'];
        if (note != null && note is! String) {
          return 'bookmarks[$idx].note must be a string if provided';
        }
        if (note is String && note.length > 5000) {
          return 'bookmarks[$idx].note exceeds maximum length of 5000 characters';
        }
        final createdAt = item['createdAt'];
        if (createdAt != null) {
          if (createdAt is! String || DateTime.tryParse(createdAt) == null) {
            return 'bookmarks[$idx].createdAt must be a valid ISO-8601 date string';
          }
        }
      }
    }

    // 2. Khatmah Progress validation
    if (root.containsKey('khatmahProgress')) {
      if (root['khatmahProgress'] is! List) {
        return '\'khatmahProgress\' must be a list';
      }
      for (final (idx, item) in (root['khatmahProgress'] as List).indexed) {
        if (item is! Map<String, dynamic>) {
          return 'khatmahProgress[$idx] must be a JSON object';
        }
        final startedAt = item['startedAt'];
        if (startedAt is! String || DateTime.tryParse(startedAt) == null) {
          return 'khatmahProgress[$idx].startedAt must be a valid ISO-8601 date string';
        }
        final targetDate = item['targetCompletionDate'];
        if (targetDate != null &&
            (targetDate is! String || DateTime.tryParse(targetDate) == null)) {
          return 'khatmahProgress[$idx].targetCompletionDate must be a valid ISO-8601 date string';
        }
        final surah = item['lastReadSurah'];
        if (surah != null && (surah is! int || surah < 1 || surah > 114)) {
          return 'khatmahProgress[$idx].lastReadSurah must be an integer between 1 and 114';
        }
        final ayah = item['lastReadAyah'];
        if (ayah != null && (ayah is! int || ayah < 1 || ayah > 286)) {
          return 'khatmahProgress[$idx].lastReadAyah must be an integer between 1 and 286';
        }
      }
    }

    // 3. Tasbeeh Counters validation
    if (root.containsKey('tasbeehCounters')) {
      if (root['tasbeehCounters'] is! List) {
        return '\'tasbeehCounters\' must be a list';
      }
      for (final (idx, item) in (root['tasbeehCounters'] as List).indexed) {
        if (item is! Map<String, dynamic>) {
          return 'tasbeehCounters[$idx] must be a JSON object';
        }
        final label = item['label'];
        if (label is! String || label.trim().isEmpty) {
          return 'tasbeehCounters[$idx].label must be a non-empty string';
        }
        final count = item['count'];
        if (count is! int || count < 0 || count > 10000000) {
          return 'tasbeehCounters[$idx].count must be an integer between 0 and 10,000,000';
        }
        final target = item['targetCount'];
        if (target != null && (target is! int || target < 1)) {
          return 'tasbeehCounters[$idx].targetCount must be a positive integer';
        }
      }
    }

    // 4. App Settings validation
    if (root.containsKey('appSettings') && root['appSettings'] != null) {
      if (root['appSettings'] is! Map<String, dynamic>) {
        return '\'appSettings\' must be a JSON object';
      }
      final s = root['appSettings'] as Map<String, dynamic>;
      final allowedLanguages = {'ar', 'en'};
      if (s['languageCode'] != null &&
          !allowedLanguages.contains(s['languageCode'])) {
        return 'appSettings.languageCode \'${s['languageCode']}\' is invalid. Allowed: ${allowedLanguages.join(', ')}';
      }
      final allowedThemes = {'light', 'dark', 'system'};
      if (s['themeMode'] != null && !allowedThemes.contains(s['themeMode'])) {
        return 'appSettings.themeMode \'${s['themeMode']}\' is invalid. Allowed: ${allowedThemes.join(', ')}';
      }
    }

    // 5. Notification Preferences validation
    if (root.containsKey('notificationPreferences')) {
      if (root['notificationPreferences'] is! List) {
        return '\'notificationPreferences\' must be a list';
      }
      final allowedPrayers = {'fajr', 'dhuhr', 'asr', 'maghrib', 'isha'};
      for (final (idx, item) in (root['notificationPreferences'] as List).indexed) {
        if (item is! Map<String, dynamic>) {
          return 'notificationPreferences[$idx] must be a JSON object';
        }
        final prayer = item['prayerName'];
        if (prayer is! String || !allowedPrayers.contains(prayer)) {
          return 'notificationPreferences[$idx].prayerName \'$prayer\' is invalid. Allowed: ${allowedPrayers.join(', ')}';
        }
        final enabled = item['enabled'];
        if (enabled != null && enabled is! bool) {
          return 'notificationPreferences[$idx].enabled must be a boolean';
        }
      }
    }

    // 6. Worship Records validation
    if (root.containsKey('worshipRecords')) {
      if (root['worshipRecords'] is! List) {
        return '\'worshipRecords\' must be a list';
      }
      final dateRegex = RegExp(r'^\d{4}-\d{2}-\d{2}$');
      for (final (idx, item) in (root['worshipRecords'] as List).indexed) {
        if (item is! Map<String, dynamic>) {
          return 'worshipRecords[$idx] must be a JSON object';
        }
        final date = item['date'];
        if (date is! String || !dateRegex.hasMatch(date)) {
          return 'worshipRecords[$idx].date must be a valid \'YYYY-MM-DD\' date string';
        }
        final pages = item['pages'];
        if (pages != null && (pages is! int || pages < 0 || pages > 604)) {
          return 'worshipRecords[$idx].pages must be an integer between 0 and 604';
        }
        final isExcused = item['isExcused'];
        if (isExcused != null && isExcused is! bool) {
          return 'worshipRecords[$idx].isExcused must be a boolean';
        }
      }
    }

    // 7. User Notes validation
    if (root.containsKey('userNotes')) {
      if (root['userNotes'] is! List) {
        return '\'userNotes\' must be a list';
      }
      for (final (idx, item) in (root['userNotes'] as List).indexed) {
        if (item is! Map<String, dynamic>) {
          return 'userNotes[$idx] must be a JSON object';
        }
        final id = item['id'];
        if (id is! String || id.trim().isEmpty) {
          return 'userNotes[$idx].id must be a non-empty string';
        }
        if (id.length > 255) {
          return 'userNotes[$idx].id exceeds maximum length of 255 characters';
        }
        final title = item['title'];
        if (title != null && (title is! String || title.length > 500)) {
          return 'userNotes[$idx].title must be a string up to 500 characters';
        }
        final content = item['content'];
        if (content != null && (content is! String || content.length > 50000)) {
          return 'userNotes[$idx].content must be a string up to 50000 characters';
        }
        final surahNumber = item['surahNumber'];
        if (surahNumber != null &&
            (surahNumber is! int || surahNumber < 1 || surahNumber > 114)) {
          return 'userNotes[$idx].surahNumber must be an integer between 1 and 114';
        }
        final ayahNumber = item['ayahNumber'];
        if (ayahNumber != null &&
            (ayahNumber is! int || ayahNumber < 1 || ayahNumber > 286)) {
          return 'userNotes[$idx].ayahNumber must be an integer between 1 and 286';
        }
        final tags = item['tags'];
        if (tags != null) {
          if (tags is! List || tags.any((t) => t is! String)) {
            return 'userNotes[$idx].tags must be a list of strings';
          }
        }
        final createdAt = item['createdAt'];
        if (createdAt != null &&
            (createdAt is! String || DateTime.tryParse(createdAt) == null)) {
          return 'userNotes[$idx].createdAt must be a valid ISO-8601 date string';
        }
        final updatedAt = item['updatedAt'];
        if (updatedAt != null &&
            (updatedAt is! String || DateTime.tryParse(updatedAt) == null)) {
          return 'userNotes[$idx].updatedAt must be a valid ISO-8601 date string';
        }
      }
    }

    // 8. Personal Habits validation
    if (root.containsKey('personalHabits')) {
      if (root['personalHabits'] is! List) {
        return '\'personalHabits\' must be a list';
      }
      for (final (idx, item) in (root['personalHabits'] as List).indexed) {
        if (item is! Map<String, dynamic>) {
          return 'personalHabits[$idx] must be a JSON object';
        }
        final id = item['id'];
        if (id is! String || id.trim().isEmpty) {
          return 'personalHabits[$idx].id must be a non-empty string';
        }
        if (id.length > 255) {
          return 'personalHabits[$idx].id exceeds maximum length of 255 characters';
        }
        final title = item['title'];
        if (title is! String || title.trim().isEmpty) {
          return 'personalHabits[$idx].title must be a non-empty string';
        }
        if (title.length > 500) {
          return 'personalHabits[$idx].title exceeds maximum length of 500 characters';
        }
        final titleArabic = item['titleArabic'];
        if (titleArabic != null &&
            (titleArabic is! String || titleArabic.length > 500)) {
          return 'personalHabits[$idx].titleArabic must be a string up to 500 characters';
        }
        final targetDays = item['targetDaysPerWeek'];
        if (targetDays != null &&
            (targetDays is! int || targetDays < 1 || targetDays > 7)) {
          return 'personalHabits[$idx].targetDaysPerWeek must be an integer between 1 and 7';
        }
        final isArchived = item['isArchived'];
        if (isArchived != null && isArchived is! bool) {
          return 'personalHabits[$idx].isArchived must be a boolean';
        }
      }
    }

    // 9. Habit Completions validation
    if (root.containsKey('habitCompletions')) {
      if (root['habitCompletions'] is! List) {
        return '\'habitCompletions\' must be a list';
      }
      final dateRegex = RegExp(r'^\d{4}-\d{2}-\d{2}$');
      for (final (idx, item) in (root['habitCompletions'] as List).indexed) {
        if (item is! Map<String, dynamic>) {
          return 'habitCompletions[$idx] must be a JSON object';
        }
        final habitId = item['habitId'];
        if (habitId is! String || habitId.trim().isEmpty) {
          return 'habitCompletions[$idx].habitId must be a non-empty string';
        }
        if (habitId.length > 255) {
          return 'habitCompletions[$idx].habitId exceeds maximum length of 255 characters';
        }
        final dateString = item['dateString'];
        if (dateString is! String || !dateRegex.hasMatch(dateString)) {
          return 'habitCompletions[$idx].dateString must be a valid \'YYYY-MM-DD\' date string';
        }
        final isCompleted = item['isCompleted'];
        if (isCompleted != null && isCompleted is! bool) {
          return 'habitCompletions[$idx].isCompleted must be a boolean';
        }
      }
    }

    // 10. Fasting Records validation
    if (root.containsKey('fastingRecords')) {
      if (root['fastingRecords'] is! List) {
        return '\'fastingRecords\' must be a list';
      }
      final dateRegex = RegExp(r'^\d{4}-\d{2}-\d{2}$');
      for (final (idx, item) in (root['fastingRecords'] as List).indexed) {
        if (item is! Map<String, dynamic>) {
          return 'fastingRecords[$idx] must be a JSON object';
        }
        final date = item['date'] ?? item['dateString'];
        if (date is! String || !dateRegex.hasMatch(date)) {
          return 'fastingRecords[$idx].date must be a valid \'YYYY-MM-DD\' date string';
        }
        final isCompleted = item['isCompleted'];
        if (isCompleted != null && isCompleted is! bool) {
          return 'fastingRecords[$idx].isCompleted must be a boolean';
        }
        final note = item['note'];
        if (note != null && (note is! String || note.length > 5000)) {
          return 'fastingRecords[$idx].note must be a string up to 5000 characters';
        }
      }
    }

    // 11. Qada Counters validation
    if (root.containsKey('qadaCounters')) {
      if (root['qadaCounters'] is! Map<String, dynamic>) {
        return '\'qadaCounters\' must be a JSON object';
      }
      final counters = root['qadaCounters'] as Map<String, dynamic>;
      for (final entry in counters.entries) {
        final val = entry.value;
        if (val is! int || val < 0 || val > 1000000) {
          return 'qadaCounters.${entry.key} must be an integer between 0 and 1,000,000';
        }
      }
    }

    // 12. Saved Places validation
    if (root.containsKey('savedPlaces')) {
      if (root['savedPlaces'] is! List) {
        return '\'savedPlaces\' must be a list';
      }
      for (final (idx, item) in (root['savedPlaces'] as List).indexed) {
        if (item is! Map<String, dynamic>) {
          return 'savedPlaces[$idx] must be a JSON object';
        }
        final id = item['id'];
        if (id is! String || id.trim().isEmpty) {
          return 'savedPlaces[$idx].id must be a non-empty string';
        }
        if (id.length > 255) {
          return 'savedPlaces[$idx].id exceeds maximum length of 255 characters';
        }
        final name = item['name'];
        if (name is! String || name.trim().isEmpty) {
          return 'savedPlaces[$idx].name must be a non-empty string';
        }
        if (name.length > 500) {
          return 'savedPlaces[$idx].name exceeds maximum length of 500 characters';
        }
        final lat = item['latitude'];
        if (lat is! num || lat < -90 || lat > 90) {
          return 'savedPlaces[$idx].latitude must be a number between -90 and 90';
        }
        final lon = item['longitude'];
        if (lon is! num || lon < -180 || lon > 180) {
          return 'savedPlaces[$idx].longitude must be a number between -180 and 180';
        }
        final isDefault = item['isDefault'];
        if (isDefault != null && isDefault is! bool) {
          return 'savedPlaces[$idx].isDefault must be a boolean';
        }
      }
    }

    // 13. Mosque Profiles validation
    if (root.containsKey('mosqueProfiles')) {
      if (root['mosqueProfiles'] is! List) {
        return '\'mosqueProfiles\' must be a list';
      }
      for (final (idx, item) in (root['mosqueProfiles'] as List).indexed) {
        if (item is! Map<String, dynamic>) {
          return 'mosqueProfiles[$idx] must be a JSON object';
        }
        final id = item['id'];
        if (id is! String || id.trim().isEmpty) {
          return 'mosqueProfiles[$idx].id must be a non-empty string';
        }
        if (id.length > 255) {
          return 'mosqueProfiles[$idx].id exceeds maximum length of 255 characters';
        }
        final name = item['name'];
        if (name is! String || name.trim().isEmpty) {
          return 'mosqueProfiles[$idx].name must be a non-empty string';
        }
        if (name.length > 500) {
          return 'mosqueProfiles[$idx].name exceeds maximum length of 500 characters';
        }
        final reminder = item['reminderMinutes'];
        if (reminder != null &&
            (reminder is! int || reminder < 0 || reminder > 120)) {
          return 'mosqueProfiles[$idx].reminderMinutes must be an integer between 0 and 120';
        }
      }
    }

    // 14. Home Card Configs validation
    if (root.containsKey('homeCardConfigs')) {
      if (root['homeCardConfigs'] is! List) {
        return '\'homeCardConfigs\' must be a list';
      }
      for (final (idx, item) in (root['homeCardConfigs'] as List).indexed) {
        if (item is! Map<String, dynamic>) {
          return 'homeCardConfigs[$idx] must be a JSON object';
        }
        final type = item['type'];
        if (type is! String || type.trim().isEmpty) {
          return 'homeCardConfigs[$idx].type must be a non-empty string';
        }
        final order = item['order'];
        if (order is! int || order < 0 || order > 1000) {
          return 'homeCardConfigs[$idx].order must be an integer between 0 and 1000';
        }
        final isVisible = item['isVisible'];
        if (isVisible != null && isVisible is! bool) {
          return 'homeCardConfigs[$idx].isVisible must be a boolean';
        }
      }
    }

    // 15. Family Profiles validation
    if (root.containsKey('familyProfiles')) {
      if (root['familyProfiles'] is! List) {
        return '\'familyProfiles\' must be a list';
      }
      for (final (idx, item) in (root['familyProfiles'] as List).indexed) {
        if (item is! Map<String, dynamic>) {
          return 'familyProfiles[$idx] must be a JSON object';
        }
        final id = item['id'];
        if (id is! String || id.trim().isEmpty) {
          return 'familyProfiles[$idx].id must be a non-empty string';
        }
        if (id.length > 255) {
          return 'familyProfiles[$idx].id exceeds maximum length of 255 characters';
        }
        final name = item['name'];
        if (name is! String || name.trim().isEmpty) {
          return 'familyProfiles[$idx].name must be a non-empty string';
        }
        if (name.length > 100) {
          return 'familyProfiles[$idx].name exceeds maximum length of 100 characters';
        }
      }
    }

    // 16. Active Profile ID validation
    if (root.containsKey('activeProfileId')) {
      final activeId = root['activeProfileId'];
      if (activeId != null &&
          (activeId is! String || activeId.length > 255)) {
        return 'activeProfileId must be a string up to 255 characters';
      }
    }

    return null;
  }
}

final backupRestoreServiceProvider = Provider<BackupRestoreService>((ref) {
  final db = ref.watch(databaseProvider);
  return BackupRestoreService(db);
});

final restoreRecoveryInitializationProvider =
    FutureProvider<RestoreRecoveryResult>((ref) async {
  final service = ref.watch(backupRestoreServiceProvider);
  return service.initializationFuture;
});
