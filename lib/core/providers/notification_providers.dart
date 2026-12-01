import 'package:adhan_dart/adhan_dart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/notifications/local_notification_service.dart';
import '../../services/notifications/notification_service.dart';
import '../../services/notifications/prayer_notification_content_builder.dart';
import '../../services/notifications/real_alarm_bridge.dart';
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
    this.canScheduleExact = true,
    this.alarmSoundChoice = 'system',
  });

  final bool enabled;
  final bool useCalculatedFajr;
  final int leadTimeMinutes;
  final int manualHour;
  final int manualMinute;
  final bool playSound;
  final bool enableVibration;
  final int snoozeMinutes;
  final bool canScheduleExact;
  final String alarmSoundChoice;

  FajrAlarmConfig copyWith({
    bool? enabled,
    bool? useCalculatedFajr,
    int? leadTimeMinutes,
    int? manualHour,
    int? manualMinute,
    bool? playSound,
    bool? enableVibration,
    int? snoozeMinutes,
    bool? canScheduleExact,
    String? alarmSoundChoice,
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
      canScheduleExact: canScheduleExact ?? this.canScheduleExact,
      alarmSoundChoice: alarmSoundChoice ?? this.alarmSoundChoice,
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
      final service = _ref.read(notificationServiceProvider);
      final canExact = await service.canScheduleExactAlarms();
      final soundChoice = await RealAlarmBridge.getSoundChoice();
      final snooze = prefs.getInt('fajr_alarm_snooze') ?? 10;
      await RealAlarmBridge.setSnoozeMinutes(snooze);
      if (!mounted) return;
      state = FajrAlarmConfig(
        enabled: prefs.getBool('fajr_alarm_enabled') ?? false,
        useCalculatedFajr: prefs.getBool('fajr_alarm_use_calculated') ?? true,
        leadTimeMinutes: prefs.getInt('fajr_alarm_lead_time') ?? 15,
        manualHour: prefs.getInt('fajr_alarm_manual_hour') ?? 5,
        manualMinute: prefs.getInt('fajr_alarm_manual_minute') ?? 0,
        playSound: prefs.getBool('fajr_alarm_sound') ?? true,
        enableVibration: prefs.getBool('fajr_alarm_vibration') ?? true,
        snoozeMinutes: snooze,
        canScheduleExact: canExact,
        alarmSoundChoice: soundChoice?['choice'] ?? 'system',
      );
      await _ref.read(notificationPreferencesProvider.notifier).syncSchedule();
    } catch (_) {}
  }

  Future<void> _saveToPreferences(FajrAlarmConfig config) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('fajr_alarm_enabled', config.enabled);
      await prefs.setBool(
        'fajr_alarm_use_calculated',
        config.useCalculatedFajr,
      );
      await prefs.setInt('fajr_alarm_lead_time', config.leadTimeMinutes);
      await prefs.setInt('fajr_alarm_manual_hour', config.manualHour);
      await prefs.setInt('fajr_alarm_manual_minute', config.manualMinute);
      await prefs.setBool('fajr_alarm_sound', config.playSound);
      await prefs.setBool('fajr_alarm_vibration', config.enableVibration);
      await prefs.setInt('fajr_alarm_snooze', config.snoozeMinutes);
    } catch (_) {}
  }

  Future<bool> checkExactAlarmEligibility() async {
    final service = _ref.read(notificationServiceProvider);
    final canExact = await service.canScheduleExactAlarms();
    state = state.copyWith(canScheduleExact: canExact);
    return canExact;
  }

  Future<bool> requestExactAlarmsPermission() async {
    final service = _ref.read(notificationServiceProvider);
    final granted = await service.requestExactAlarmsPermission();
    await checkExactAlarmEligibility();
    await _ref.read(notificationPreferencesProvider.notifier).syncSchedule();
    return granted;
  }

  Future<void> setEnabled(bool enabled) async {
    state = state.copyWith(enabled: enabled);
    await _saveToPreferences(state);
    if (enabled) {
      final service = _ref.read(notificationServiceProvider);
      await service.requestPermissions();
      await checkExactAlarmEligibility();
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

  Future<void> setAlarmSoundChoice(String choice) async {
    await RealAlarmBridge.setSoundChoice(choice);
    state = state.copyWith(alarmSoundChoice: choice);
    await _ref.read(notificationPreferencesProvider.notifier).syncSchedule();
  }

  Future<void> chooseSystemAlarmSound() async {
    final uri = await RealAlarmBridge.pickSystemAlarmSound();
    if (uri == null) return;
    state = state.copyWith(alarmSoundChoice: 'system');
    await _ref.read(notificationPreferencesProvider.notifier).syncSchedule();
  }

  Future<void> setVibration(bool vibration) async {
    state = state.copyWith(enableVibration: vibration);
    await _saveToPreferences(state);
    await _ref.read(notificationPreferencesProvider.notifier).syncSchedule();
  }

  Future<void> setSnoozeMinutes(int minutes) async {
    state = state.copyWith(snoozeMinutes: minutes);
    await _saveToPreferences(state);
    await RealAlarmBridge.setSnoozeMinutes(minutes);
    await _ref.read(notificationPreferencesProvider.notifier).syncSchedule();
  }

  Future<void> testAlarm() async {
    final service = _ref.read(notificationServiceProvider);
    await service.requestPermissions();
    await RealAlarmBridge.setSnoozeMinutes(state.snoozeMinutes);
    final started = await RealAlarmBridge.triggerNow(
      mode: 'fajr',
      title: 'تجربة منبه الفجر / Fajr Alarm Test',
      body: 'الصلاة خير من النوم - اضغط إيقاف أو غفوة من الإشعار.',
    );
    if (!started) {
      await service.triggerTestAlarm(
        title: 'تجربة منبه الفجر / Fajr Alarm Test',
        body: 'الصلاة خير من النوم - تم إرسال تنبيه تجريبي.',
      );
    }
  }
}

final fajrAlarmProvider =
    StateNotifierProvider<FajrAlarmNotifier, FajrAlarmConfig>((ref) {
  return FajrAlarmNotifier(ref);
});

class NotificationPreferencesState {
  const NotificationPreferencesState({
    required this.preferences,
    this.canScheduleExact = true,
    this.hasInexactFallback = false,
    this.adhanAudioEnabled = false,
  });

  final Map<String, bool> preferences;
  final bool canScheduleExact;
  final bool hasInexactFallback;
  final bool adhanAudioEnabled;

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

  NotificationPreferencesState copyWith({
    Map<String, bool>? preferences,
    bool? canScheduleExact,
    bool? hasInexactFallback,
    bool? adhanAudioEnabled,
  }) {
    return NotificationPreferencesState(
      preferences: preferences ?? this.preferences,
      canScheduleExact: canScheduleExact ?? this.canScheduleExact,
      hasInexactFallback: hasInexactFallback ?? this.hasInexactFallback,
      adhanAudioEnabled: adhanAudioEnabled ?? this.adhanAudioEnabled,
    );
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
    if (!mounted) return;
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
    state = state.copyWith(preferences: newMap);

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
    final adhanAudio = _ref.read(adhanAudioProvider);
    final adhanAudioEnabled = adhanAudio.enabled;

    if (!location.isConfigured) {
      await notifService.cancelAll();
      await RealAlarmBridge.cancelAll();
      return;
    }

    final now = DateTime.now();
    final canExact = await notifService.canScheduleExactAlarms();
    bool anyInexactFallback = false;

    if (!mounted) return;
    final currentPreferences = state.preferences;

    // Schedule rolling 7 days (day 0 to day 6)
    for (int dayOffset = 0; dayOffset < 7; dayOffset++) {
      if (!mounted) return;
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

      for (final (_, key, time, _, _, prayerIdx) in prayers) {
        if (!mounted) return;
        final enabled = currentPreferences[key] ?? true;
        final notificationId = 1000 + (dayOffset * 10) + prayerIdx;

        try {
          if (enabled && time.isAfter(now)) {
            final isArabic = settings.languageCode.startsWith('ar');
            final effectiveCity = isArabic
                ? (location.cityNameArabic.isNotEmpty ? location.cityNameArabic : location.cityName)
                : (location.cityName.isNotEmpty ? location.cityName : location.cityNameArabic);
            final shouldPlayAdhan = adhanAudio.isPrayerAudioEnabled(key);
            final notifContent = PrayerNotificationContentBuilder.buildPrayerNotification(
              prayerKey: key,
              languageCode: settings.languageCode,
              cityName: effectiveCity,
              hasAdhanAudio: shouldPlayAdhan,
            );
            final title = notifContent.title;
            final body = notifContent.body;

            String? nativeStatus;
            if (shouldPlayAdhan) {
              final isFajr = key == 'fajr';
              nativeStatus = await RealAlarmBridge.schedule(
                id: notificationId,
                time: time,
                title: title,
                body: body,
                mode: isFajr ? 'fajr_adhan' : 'adhan',
                soundEnabled: true,
                vibrationEnabled: false,
                language: settings.languageCode,
              );
            }
            if (shouldPlayAdhan && nativeStatus == 'exact') {
              await notifService.cancelById(notificationId);
            } else {
              await RealAlarmBridge.cancel(notificationId);
              if (shouldPlayAdhan && nativeStatus == 'inexact') anyInexactFallback = true;
              final res = await notifService.schedulePrayerWithId(
                id: notificationId,
                prayerName: key,
                time: time,
                title: title,
                body: body,
                playSound: true,
                enableVibration: true,
              );
              if (res == AlarmSchedulingResult.inexactFallback) {
                anyInexactFallback = true;
              }
            }
          } else {
            await notifService.cancelById(notificationId);
            await RealAlarmBridge.cancel(notificationId);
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
            final alarmContent = PrayerNotificationContentBuilder.buildFajrAlarmNotification(
              languageCode: settings.languageCode,
              leadTimeMinutes: fajrAlarm.useCalculatedFajr ? fajrAlarm.leadTimeMinutes : 0,
              isCalculated: fajrAlarm.useCalculatedFajr,
            );
            final title = alarmContent.title;
            final body = alarmContent.body;
            String? nativeStatus;
            if (fajrAlarm.playSound) {
              nativeStatus = await RealAlarmBridge.schedule(
                id: fajrAlarmId,
                time: alarmTime,
                title: title,
                body: body,
                mode: 'fajr',
                soundEnabled: true,
                vibrationEnabled: fajrAlarm.enableVibration,
                snoozeMinutes: fajrAlarm.snoozeMinutes,
                language: settings.languageCode,
              );
            }
            if (nativeStatus == 'exact') {
              // The foreground alarm service posts the actionable notification itself.
              await notifService.cancelById(fajrAlarmId);
            } else {
              await RealAlarmBridge.cancel(fajrAlarmId);
              if (nativeStatus == 'inexact') anyInexactFallback = true;
              final res = await notifService.scheduleFajrAlarm(
                id: fajrAlarmId,
                time: alarmTime,
                title: title,
                body: body,
                playSound: fajrAlarm.playSound,
                enableVibration: fajrAlarm.enableVibration,
              );
              if (res == AlarmSchedulingResult.inexactFallback) {
                anyInexactFallback = true;
              }
            }
          } else {
            await notifService.cancelById(fajrAlarmId);
            await RealAlarmBridge.cancelBase(fajrAlarmId);
          }
        } catch (_) {}
      } else {
        await notifService.cancelById(fajrAlarmId);
        await RealAlarmBridge.cancel(fajrAlarmId);
      }
    }

    if (!mounted) return;
    state = state.copyWith(
      canScheduleExact: canExact,
      hasInexactFallback: anyInexactFallback,
      adhanAudioEnabled: adhanAudioEnabled,
    );
  }

  DateTime? _lastRescheduledAt;
  DateTime? get lastRescheduledAt => _lastRescheduledAt;

  Future<void> rescheduleAllAlarms() async {
    final notifService = _ref.read(notificationServiceProvider);
    await notifService.rescheduleAllAlarms(
      onReschedule: () async {
        await syncSchedule();
      },
    );
    _lastRescheduledAt = DateTime.now();
  }

  Future<AlarmDiagnosticStatus> getAlarmDiagnostics() async {
    final notifService = _ref.read(notificationServiceProvider);
    final diag = await notifService.getAlarmDiagnostics();
    return AlarmDiagnosticStatus(
      notificationsPermissionGranted: diag.notificationsPermissionGranted,
      canScheduleExactAlarms: diag.canScheduleExactAlarms,
      activeScheduledCount: diag.activeScheduledCount,
      timezoneId: diag.timezoneId,
      lastRescheduledAt: _lastRescheduledAt ?? diag.lastRescheduledAt,
      hasInexactFallback: state.hasInexactFallback,
    );
  }

  Future<void> testPrayerNotification() async {
    final adhanAudio = _ref.read(adhanAudioProvider);
    if (adhanAudio.enabled) {
      await _ref.read(adhanAudioProvider.notifier).testPlayback();
      return;
    }
    final service = _ref.read(notificationServiceProvider);
    await service.requestPermissions();
    await service.triggerTestPrayerNotification(
      title: 'تجربة إشعار الصلاة / Prayer Notification Test',
      body: 'يمكنك اختيار تسجيل الأذان المفضل لديك من هاتفك لسماع الأذان.',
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

final alarmDiagnosticsProvider =
    FutureProvider<AlarmDiagnosticStatus>((ref) async {
  // Watch notification preferences so diagnostics refresh on preference changes
  ref.watch(notificationPreferencesProvider);
  final notifier = ref.read(notificationPreferencesProvider.notifier);
  return notifier.getAlarmDiagnostics();
});

class AdhanAudioState {
  const AdhanAudioState({
    this.enabled = true,
    this.prayerToggles = const {
      'fajr': true,
      'dhuhr': true,
      'asr': true,
      'maghrib': true,
      'isha': true,
    },
    this.selectedVoice = 'makkah',
    this.customAudioFileName,
  });

  final bool enabled;
  final Map<String, bool> prayerToggles;
  final String selectedVoice;
  final String? customAudioFileName;

  bool isPrayerAudioEnabled(String prayerKey) {
    if (!enabled) return false;
    return prayerToggles[prayerKey] ?? true;
  }

  bool isEnabledForPrayer(Prayer prayer) {
    if (!enabled) return false;
    final key = _keyForPrayer(prayer);
    if (key == null) return false;
    return prayerToggles[key] ?? true;
  }

  static String? _keyForPrayer(Prayer prayer) {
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

  bool get hasCustomAudio => true;

  AdhanAudioState copyWith({
    bool? enabled,
    Map<String, bool>? prayerToggles,
    String? selectedVoice,
    String? customAudioFileName,
    bool clearCustomAudio = false,
  }) {
    return AdhanAudioState(
      enabled: enabled ?? this.enabled,
      prayerToggles: prayerToggles ?? this.prayerToggles,
      selectedVoice: selectedVoice ?? this.selectedVoice,
      customAudioFileName: clearCustomAudio
          ? null
          : (customAudioFileName ?? this.customAudioFileName),
    );
  }
}

class AdhanAudioNotifier extends StateNotifier<AdhanAudioState> {
  AdhanAudioNotifier(this._ref) : super(const AdhanAudioState()) {
    _load();
  }

  final Ref _ref;
  static const List<String> _prayers = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final enabled = prefs.getBool('adhan_audio_enabled') ?? true;
      final toggles = <String, bool>{};
      for (final p in _prayers) {
        toggles[p] = prefs.getBool('adhan_prayer_$p') ?? true;
      }

      final voice = prefs.getString('adhan_voice') ?? 'makkah';
      await RealAlarmBridge.setAdhanVoice(voice);

      if (!mounted) return;
      state = AdhanAudioState(
        enabled: enabled,
        prayerToggles: toggles,
        selectedVoice: voice,
      );
      await _ref.read(notificationPreferencesProvider.notifier).syncSchedule();
    } catch (_) {}
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('adhan_audio_enabled', state.enabled);
      for (final entry in state.prayerToggles.entries) {
        await prefs.setBool('adhan_prayer_${entry.key}', entry.value);
      }
    } catch (_) {}
  }

  Future<void> toggleEnabled() async {
    state = state.copyWith(enabled: !state.enabled);
    await _save();
    await _ref.read(notificationPreferencesProvider.notifier).syncSchedule();
  }

  Future<void> setEnabled(bool enabled) async {
    state = state.copyWith(enabled: enabled);
    await _save();
    await _ref.read(notificationPreferencesProvider.notifier).syncSchedule();
  }

  Future<void> togglePrayer(String prayerKey) async {
    final current = state.prayerToggles[prayerKey] ?? true;
    final updated = Map<String, bool>.from(state.prayerToggles);
    updated[prayerKey] = !current;
    state = state.copyWith(prayerToggles: updated);
    await _save();
    await _ref.read(notificationPreferencesProvider.notifier).syncSchedule();
  }

  Future<void> setPrayerEnabled(String prayerKey, bool enabled) async {
    final updated = Map<String, bool>.from(state.prayerToggles);
    updated[prayerKey] = enabled;
    state = state.copyWith(prayerToggles: updated);
    await _save();
    await _ref.read(notificationPreferencesProvider.notifier).syncSchedule();
  }

  Future<bool> pickCustomAudio() async => false;
  Future<void> clearCustomAudio() async {}

  Future<void> selectVoice(String voiceKey) async {
    state = state.copyWith(selectedVoice: voiceKey);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('adhan_voice', voiceKey);
    await RealAlarmBridge.setAdhanVoice(voiceKey);
  }

  Future<void> testPlayback() async {
    final service = _ref.read(notificationServiceProvider);
    await service.requestPermissions();
    final settings = _ref.read(appSettingsProvider);
    final isAr = settings.languageCode.startsWith('ar');
    await RealAlarmBridge.triggerAdhanTest(
      title: isAr ? 'أذان الصلاة (تجربة) 📢' : 'Adhan Audio Test 📢',
      body: isAr ? 'الله أكبر، الله أكبر • تجربة صوت الأذان' : 'Allahu Akbar, Allahu Akbar • Call to Prayer Test',
      language: settings.languageCode,
    );
  }
}

final adhanAudioProvider =
    StateNotifierProvider<AdhanAudioNotifier, AdhanAudioState>((ref) {
  return AdhanAudioNotifier(ref);
});
