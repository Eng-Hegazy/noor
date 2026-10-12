import 'package:adhan_dart/adhan_dart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/notifications/local_notification_service.dart';
import '../../services/notifications/notification_service.dart';
import 'database_providers.dart';
import 'location_provider.dart';
import 'settings_provider.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return LocalNotificationService();
});

/// Configuration model for the dedicated Advanced Fajr Alarm.
class FajrAlarmConfig {
  const FajrAlarmConfig({
    this.enabled = false,
    this.useCalculatedFajr = true,
    this.leadTimeMinutes = 15,
    this.manualHour = 5,
    this.manualMinute = 0,
    this.playSound = true,
    this.enableVibration = true,
    this.snoozeMinutes = 10,
  });

  final bool enabled;
  final bool useCalculatedFajr;
  final int leadTimeMinutes;
  final int manualHour;
  final int manualMinute;
  final bool playSound;
  final bool enableVibration;
  final int snoozeMinutes;

  FajrAlarmConfig copyWith({
    bool? enabled,
    bool? useCalculatedFajr,
    int? leadTimeMinutes,
    int? manualHour,
    int? manualMinute,
    bool? playSound,
    bool? enableVibration,
    int? snoozeMinutes,
  }) {
    return FajrAlarmConfig(
      enabled: enabled ?? this.enabled,
      useCalculatedFajr: useCalculatedFajr ?? this.useCalculatedFajr,
      leadTimeMinutes: leadTimeMinutes ?? this.leadTimeMinutes,
      manualHour: manualHour ?? this.manualHour,
      manualMinute: manualMinute ?? this.manualMinute,
      playSound: playSound ?? this.playSound,
      enableVibration: enableVibration ?? this.enableVibration,
      snoozeMinutes: snoozeMinutes ?? this.snoozeMinutes,
    );
  }
}

class FajrAlarmNotifier extends StateNotifier<FajrAlarmConfig> {
  FajrAlarmNotifier(this._ref) : super(const FajrAlarmConfig()) {
    _loadFromPreferences();
  }

  final Ref _ref;

  Future<void> _loadFromPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      state = FajrAlarmConfig(
        enabled: prefs.getBool('fajr_alarm_enabled') ?? false,
        useCalculatedFajr: prefs.getBool('fajr_alarm_use_calculated') ?? true,
        leadTimeMinutes: prefs.getInt('fajr_alarm_lead_time') ?? 15,
        manualHour: prefs.getInt('fajr_alarm_manual_hour') ?? 5,
        manualMinute: prefs.getInt('fajr_alarm_manual_minute') ?? 0,
        playSound: prefs.getBool('fajr_alarm_sound') ?? true,
        enableVibration: prefs.getBool('fajr_alarm_vibration') ?? true,
        snoozeMinutes: prefs.getInt('fajr_alarm_snooze') ?? 10,
      );
    } catch (_) {}
  }

  Future<void> _saveToPreferences(FajrAlarmConfig config) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('fajr_alarm_enabled', config.enabled);
      await prefs.setBool('fajr_alarm_use_calculated', config.useCalculatedFajr);
      await prefs.setInt('fajr_alarm_lead_time', config.leadTimeMinutes);
      await prefs.setInt('fajr_alarm_manual_hour', config.manualHour);
      await prefs.setInt('fajr_alarm_manual_minute', config.manualMinute);
      await prefs.setBool('fajr_alarm_sound', config.playSound);
      await prefs.setBool('fajr_alarm_vibration', config.enableVibration);
      await prefs.setInt('fajr_alarm_snooze', config.snoozeMinutes);
    } catch (_) {}
  }

  Future<void> setEnabled(bool enabled) async {
    state = state.copyWith(enabled: enabled);
    await _saveToPreferences(state);
    if (enabled) {
      final service = _ref.read(notificationServiceProvider);
      await service.requestPermissions();
    }
    await _ref.read(notificationPreferencesProvider.notifier).syncSchedule();
  }

  Future<void> setUseCalculatedFajr(bool useCalculated) async {
    state = state.copyWith(useCalculatedFajr: useCalculated);
    await _saveToPreferences(state);
    await _ref.read(notificationPreferencesProvider.notifier).syncSchedule();
  }

  Future<void> setLeadTimeMinutes(int minutes) async {
    state = state.copyWith(leadTimeMinutes: minutes);
    await _saveToPreferences(state);
    await _ref.read(notificationPreferencesProvider.notifier).syncSchedule();
  }

  Future<void> setManualTime(int hour, int minute) async {
    state = state.copyWith(manualHour: hour, manualMinute: minute);
    await _saveToPreferences(state);
    await _ref.read(notificationPreferencesProvider.notifier).syncSchedule();
  }

  Future<void> setSound(bool playSound) async {
    state = state.copyWith(playSound: playSound);
    await _saveToPreferences(state);
    await _ref.read(notificationPreferencesProvider.notifier).syncSchedule();
  }

  Future<void> setVibration(bool vibration) async {
    state = state.copyWith(enableVibration: vibration);
    await _saveToPreferences(state);
    await _ref.read(notificationPreferencesProvider.notifier).syncSchedule();
  }

  Future<void> testAlarm() async {
    final service = _ref.read(notificationServiceProvider);
    await service.requestPermissions();
    await service.triggerTestAlarm(
      title: 'تجربة منبه الفجر / Fajr Alarm Test',
      body: 'الصلاة خير من النوم - تم اختبار المنبه بنجاح بأعلى أولوية.',
    );
  }
}

final fajrAlarmProvider =
    StateNotifierProvider<FajrAlarmNotifier, FajrAlarmConfig>((ref) {
  return FajrAlarmNotifier(ref);
});

class NotificationPreferencesState {
  const NotificationPreferencesState({
    required this.preferences,
  });

  final Map<String, bool> preferences;

  bool isEnabled(Prayer prayer) {
    switch (prayer) {
      case Prayer.fajr:
      case Prayer.fajrAfter:
        return preferences['fajr'] ?? true;
      case Prayer.dhuhr:
        return preferences['dhuhr'] ?? true;
      case Prayer.asr:
        return preferences['asr'] ?? true;
      case Prayer.maghrib:
        return preferences['maghrib'] ?? true;
      case Prayer.isha:
      case Prayer.ishaBefore:
        return preferences['isha'] ?? true;
      case Prayer.sunrise:
        return false;
    }
  }

  factory NotificationPreferencesState.initial() {
    return const NotificationPreferencesState(
      preferences: {
        'fajr': true,
        'dhuhr': true,
        'asr': true,
        'maghrib': true,
        'isha': true,
      },
    );
  }
}

class NotificationPreferencesNotifier
    extends StateNotifier<NotificationPreferencesState> {
  NotificationPreferencesNotifier(this._ref)
      : super(NotificationPreferencesState.initial()) {
    _load();
  }

  final Ref _ref;

  Future<void> _load() async {
    final repo = _ref.read(settingsRepositoryProvider);
    final prefs = await repo.getNotificationPreferences();
    state = NotificationPreferencesState(preferences: prefs);
    await syncSchedule();
  }

  Future<void> togglePrayer(Prayer prayer) async {
    final key = _prayerKey(prayer);
    if (key == null) return;

    final current = state.preferences[key] ?? true;
    final updated = !current;

    final newMap = Map<String, bool>.from(state.preferences);
    newMap[key] = updated;
    state = NotificationPreferencesState(preferences: newMap);

    final repo = _ref.read(settingsRepositoryProvider);
    await repo.setNotificationPreference(prayerName: key, enabled: updated);

    final service = _ref.read(notificationServiceProvider);
    if (updated) {
      await service.requestPermissions();
    } else {
      await service.cancelPrayerNotification(key);
    }

    await syncSchedule();
  }

  /// Synchronizes a rolling 7-day schedule for both prayer notifications and the Fajr Alarm.
  Future<void> syncSchedule() async {
    final location = _ref.read(userLocationProvider);
    final settings = _ref.read(appSettingsProvider);
    final prayerService = _ref.read(prayerTimeServiceProvider);
    final notifService = _ref.read(notificationServiceProvider);
    final fajrAlarm = _ref.read(fajrAlarmProvider);

    if (!location.isConfigured) {
      await notifService.cancelAll();
      return;
    }

    final now = DateTime.now();

    // Schedule rolling 7 days (day 0 to day 6)
    for (int dayOffset = 0; dayOffset < 7; dayOffset++) {
      final targetDate = now.add(Duration(days: dayOffset));
      final schedule = prayerService.calculateSchedule(
        latitude: location.latitude,
        longitude: location.longitude,
        timezoneId: location.timezoneId,
        date: targetDate,
        calculationMethod: settings.calculationMethod,
        madhhab: settings.madhhab,
        manualAdjustmentMinutes: settings.manualAdjustmentMinutes,
      );

      final prayers = [
        (Prayer.fajr, 'fajr', schedule.fajr, 'Fajr', 'الفجر', 1),
        (Prayer.dhuhr, 'dhuhr', schedule.dhuhr, 'Dhuhr', 'الظهر', 2),
        (Prayer.asr, 'asr', schedule.asr, 'Asr', 'العصر', 3),
        (Prayer.maghrib, 'maghrib', schedule.maghrib, 'Maghrib', 'المغرب', 4),
        (Prayer.isha, 'isha', schedule.isha, 'Isha', 'العشاء', 5),
      ];

      for (final (_, key, time, nameEn, nameAr, prayerIdx) in prayers) {
        final enabled = state.preferences[key] ?? true;
        final notificationId = 1000 + (dayOffset * 10) + prayerIdx;

        try {
          if (enabled && time.isAfter(now)) {
            await notifService.schedulePrayerWithId(
              id: notificationId,
              prayerName: key,
              time: time,
              title: 'حان موعد صلاة $nameAr • $nameEn',
              body: 'حان الآن موعد صلاة $nameAr حسب التوقيت المحلي لمدينة ${location.cityNameArabic}.',
            );
          } else {
            await notifService.cancelById(notificationId);
          }
        } catch (_) {}
      }

      // Schedule Fajr Alarm for this day if enabled
      final fajrAlarmId = 2000 + dayOffset;
      if (fajrAlarm.enabled) {
        DateTime alarmTime;
        if (fajrAlarm.useCalculatedFajr) {
          alarmTime = schedule.fajr
              .subtract(Duration(minutes: fajrAlarm.leadTimeMinutes));
        } else {
          alarmTime = DateTime(
            targetDate.year,
            targetDate.month,
            targetDate.day,
            fajrAlarm.manualHour,
            fajrAlarm.manualMinute,
          );
        }

        try {
          if (alarmTime.isAfter(now)) {
            final leadText = fajrAlarm.useCalculatedFajr &&
                    fajrAlarm.leadTimeMinutes > 0
                ? ' (قبل الأذان بـ ${fajrAlarm.leadTimeMinutes} دقيقة)'
                : '';
            await notifService.scheduleFajrAlarm(
              id: fajrAlarmId,
              time: alarmTime,
              title: 'منبه الفجر المبارك ⏰$leadText',
              body: 'الصلاة خير من النوم. استعد لأداء صلاة الفجر في وقتها.',
              playSound: fajrAlarm.playSound,
              enableVibration: fajrAlarm.enableVibration,
            );
          } else {
            await notifService.cancelById(fajrAlarmId);
          }
        } catch (_) {}
      } else {
        await notifService.cancelById(fajrAlarmId);
      }
    }
  }

  Future<void> testPrayerNotification() async {
    final service = _ref.read(notificationServiceProvider);
    await service.requestPermissions();
    await service.triggerTestPrayerNotification(
      title: 'تجربة إشعار الصلاة / Prayer Notification Test',
      body: 'تم تفعيل التنبيه بنجاح لمواقيت الصلاة في تطبيق نور.',
    );
  }

  String? _prayerKey(Prayer prayer) {
    switch (prayer) {
      case Prayer.fajr:
      case Prayer.fajrAfter:
        return 'fajr';
      case Prayer.dhuhr:
        return 'dhuhr';
      case Prayer.asr:
        return 'asr';
      case Prayer.maghrib:
        return 'maghrib';
      case Prayer.isha:
      case Prayer.ishaBefore:
        return 'isha';
      case Prayer.sunrise:
        return null;
    }
  }
}

final notificationPreferencesProvider = StateNotifierProvider<
    NotificationPreferencesNotifier, NotificationPreferencesState>((ref) {
  return NotificationPreferencesNotifier(ref);
});
