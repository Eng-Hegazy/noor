import 'package:drift/drift.dart';

import '../database/drift/noor_database.dart';

/// Concrete repository for persisting and retrieving user preferences,
/// application settings, prayer notification preferences, and tasbeeh counters.
class SettingsRepository {
  SettingsRepository(this._db);

  final NoorDatabase _db;

  /// Fetches the current application settings (id = 1), creating defaults if not yet seeded.
  Future<AppSetting> getSettings() async {
    final existing = await (_db.select(_db.appSettings)..where((t) => t.id.equals(1))).getSingleOrNull();
    if (existing != null) {
      return existing;
    }

    // Default configuration: English, system theme, Muslim World League, Shafi'i
    await _db.into(_db.appSettings).insert(
          AppSettingsCompanion.insert(
            id: const Value(1),
            languageCode: const Value('en'),
            themeMode: const Value('system'),
            calculationMethod: const Value('muslim_world_league'),
            madhhab: const Value('shafi'),
            manualAdjustmentMinutes: const Value(0.0),
          ),
          mode: InsertMode.insertOrReplace,
        );

    return (_db.select(_db.appSettings)..where((t) => t.id.equals(1))).getSingle();
  }

  /// Updates language code ('en' or 'ar').
  Future<void> updateLanguage(String languageCode) async {
    await (_db.update(_db.appSettings)..where((t) => t.id.equals(1))).write(
      AppSettingsCompanion(languageCode: Value(languageCode)),
    );
  }

  /// Updates theme mode ('system', 'light', 'dark').
  Future<void> updateThemeMode(String themeMode) async {
    await (_db.update(_db.appSettings)..where((t) => t.id.equals(1))).write(
      AppSettingsCompanion(themeMode: Value(themeMode)),
    );
  }

  /// Updates prayer calculation method (e.g. 'umm_al_qura', 'egyptian').
  Future<void> updateCalculationMethod(String method) async {
    await (_db.update(_db.appSettings)..where((t) => t.id.equals(1))).write(
      AppSettingsCompanion(calculationMethod: Value(method)),
    );
  }

  /// Updates Asr madhhab ('shafi' or 'hanafi').
  Future<void> updateMadhhab(String madhhab) async {
    await (_db.update(_db.appSettings)..where((t) => t.id.equals(1))).write(
      AppSettingsCompanion(madhhab: Value(madhhab)),
    );
  }

  /// Updates manual prayer time adjustment in minutes.
  Future<void> updateManualAdjustment(double minutes) async {
    await (_db.update(_db.appSettings)..where((t) => t.id.equals(1))).write(
      AppSettingsCompanion(manualAdjustmentMinutes: Value(minutes)),
    );
  }

  /// Retrieves notification preferences for all prayers.
  /// Defaults all obligatory prayers to true if not yet explicitly saved.
  Future<Map<String, bool>> getNotificationPreferences() async {
    final rows = await _db.select(_db.notificationPreferences).get();
    final Map<String, bool> prefs = {
      'fajr': true,
      'dhuhr': true,
      'asr': true,
      'maghrib': true,
      'isha': true,
    };

    for (final row in rows) {
      prefs[row.prayerName.toLowerCase()] = row.enabled;
    }
    return prefs;
  }

  /// Sets whether notifications are enabled for a specific prayer.
  Future<void> setNotificationPreference({
    required String prayerName,
    required bool enabled,
    int offsetMinutes = 0,
  }) async {
    final lowerName = prayerName.toLowerCase();
    final existing = await (_db.select(_db.notificationPreferences)
          ..where((t) => t.prayerName.equals(lowerName)))
        .getSingleOrNull();

    if (existing != null) {
      await (_db.update(_db.notificationPreferences)..where((t) => t.id.equals(existing.id))).write(
        NotificationPreferencesCompanion(
          enabled: Value(enabled),
          offsetMinutes: Value(offsetMinutes),
        ),
      );
    } else {
      await _db.into(_db.notificationPreferences).insert(
            NotificationPreferencesCompanion.insert(
              prayerName: lowerName,
              enabled: Value(enabled),
              offsetMinutes: Value(offsetMinutes),
            ),
          );
    }
  }

  /// Gets the persisted counter for a given Tasbeeh preset.
  /// For daily adhkar (keys prefixed with 'adhkar_'), automatically resets
  /// if the counter was recorded on a previous calendar day.
  Future<int> getTasbeehCount(String label) async {
    final existing = await (_db.select(_db.tasbeehCounters)..where((t) => t.label.equals(label))).getSingleOrNull();
    if (existing == null) return 0;

    if (label.startsWith('adhkar_')) {
      final now = DateTime.now();
      final reset = existing.lastResetAt;
      final isDifferentDay = reset.year != now.year || reset.month != now.month || reset.day != now.day;
      if (isDifferentDay) {
        await resetTasbeehCount(label);
        return 0;
      }
    }
    return existing.count;
  }

  /// Persists the active count for a Tasbeeh preset.
  Future<void> setTasbeehCount(String label, int count, {int? targetCount}) async {
    final existing = await (_db.select(_db.tasbeehCounters)..where((t) => t.label.equals(label))).getSingleOrNull();
    if (existing != null) {
      await (_db.update(_db.tasbeehCounters)..where((t) => t.id.equals(existing.id))).write(
        TasbeehCountersCompanion(
          count: Value(count),
          lastResetAt: Value(DateTime.now()),
        ),
      );
    } else {
      await _db.into(_db.tasbeehCounters).insert(
            TasbeehCountersCompanion.insert(
              label: label,
              count: Value(count),
              targetCount: Value(targetCount),
              lastResetAt: Value(DateTime.now()),
            ),
          );
    }
  }

  /// Resets a Tasbeeh counter to zero in the database.
  Future<void> resetTasbeehCount(String label) async {
    final existing = await (_db.select(_db.tasbeehCounters)..where((t) => t.label.equals(label))).getSingleOrNull();
    if (existing != null) {
      await (_db.update(_db.tasbeehCounters)..where((t) => t.id.equals(existing.id))).write(
        TasbeehCountersCompanion(
          count: const Value(0),
          lastResetAt: Value(DateTime.now()),
        ),
      );
    }
  }
}
