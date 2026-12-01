import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../noor_database.dart';

/// Migrates legacy SharedPreferences data (worship tracking records and Khatmah plans)
/// into SQLite Schema Version 2 tables.
///
/// Guarantees:
/// - Idempotent: safe to run multiple times, tracks migration status in preferences.
/// - Non-destructive: preserves existing SharedPreferences keys so legacy access or rollback remains intact.
/// - Resilient: malformed individual preference entries are safely skipped without aborting valid records.
class LegacyPreferencesMigrator {
  const LegacyPreferencesMigrator();

  static const String migrationMarkerKey = 'noor_legacy_prefs_migrated_v2';

  /// Runs migration if it has not yet run.
  /// Returns `true` if migration was executed, `false` if already migrated.
  Future<bool> migrateIfNeeded(
    NoorDatabase db, {
    SharedPreferences? preferences,
  }) async {
    final prefs = preferences ?? await SharedPreferences.getInstance();
    final alreadyMigrated = prefs.getBool(migrationMarkerKey) ?? false;
    if (alreadyMigrated) {
      return false;
    }

    // 1. Migrate daily worship records
    final worshipKeys = prefs
        .getKeys()
        .where((k) => k.startsWith('worship_record_'))
        .toList();

    final worshipEntries = <DailyWorshipRecordsCompanion>[];
    for (final key in worshipKeys) {
      final raw = prefs.getString(key);
      if (raw == null) continue;
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          final dateStr = decoded['date'] as String? ??
              key.replaceFirst('worship_record_', '');
          if (dateStr.isNotEmpty) {
            worshipEntries.add(
              DailyWorshipRecordsCompanion.insert(
                dateString: dateStr,
                fajr: Value(decoded['fajr'] as bool? ?? false),
                dhuhr: Value(decoded['dhuhr'] as bool? ?? false),
                asr: Value(decoded['asr'] as bool? ?? false),
                maghrib: Value(decoded['maghrib'] as bool? ?? false),
                isha: Value(decoded['isha'] as bool? ?? false),
                quranPagesRead: Value(decoded['pages'] as int? ?? 0),
                morningAdhkar:
                    Value(decoded['morningAdhkar'] as bool? ?? false),
                eveningAdhkar:
                    Value(decoded['eveningAdhkar'] as bool? ?? false),
                sleepAdhkar: Value(decoded['sleepAdhkar'] as bool? ?? false),
                isExcused: Value(decoded['isExcused'] as bool? ?? false),
              ),
            );
          }
        }
      } catch (_) {
        // Safe skip of malformed legacy entry
      }
    }

    if (worshipEntries.isNotEmpty) {
      await db.batch((batch) {
        batch.insertAllOnConflictUpdate(db.dailyWorshipRecords, worshipEntries);
      });
    }

    // 2. Migrate Khatmah plan
    final hasKhatmah = prefs.containsKey('khatmah_active');
    if (hasKhatmah) {
      final isActive = prefs.getBool('khatmah_active') ?? false;
      final targetDays = prefs.getInt('khatmah_target_days') ?? 30;
      final startMillis = prefs.getInt('khatmah_start_date');
      final startDate = startMillis != null
          ? DateTime.fromMillisecondsSinceEpoch(startMillis)
          : DateTime.now();
      final startPage = prefs.getInt('khatmah_start_page') ?? 1;
      final currentPage = prefs.getInt('khatmah_current_page') ?? 1;
      final dailyPages = prefs.getInt('khatmah_daily_pages') ?? 0;
      final lastReadMillis = prefs.getInt('khatmah_last_read_date');
      final lastReadDate = lastReadMillis != null
          ? DateTime.fromMillisecondsSinceEpoch(lastReadMillis)
          : DateTime.now();

      final existingPlans = await db.select(db.khatmahPlans).get();
      if (existingPlans.isEmpty) {
        await db.into(db.khatmahPlans).insert(
              KhatmahPlansCompanion.insert(
                isActive: Value(isActive),
                targetDays: Value(targetDays),
                startDate: startDate,
                startPage: Value(startPage),
                currentPage: Value(currentPage),
                dailyPagesReadToday: Value(dailyPages),
                lastReadDate: lastReadDate,
              ),
            );
      }
    }

    await prefs.setBool(migrationMarkerKey, true);
    return true;
  }
}
