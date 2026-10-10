import 'package:adhan_dart/adhan_dart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/notifications/local_notification_service.dart';
import '../../services/notifications/notification_service.dart';
import 'database_providers.dart';
import 'location_provider.dart';
import 'settings_provider.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return LocalNotificationService();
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

class NotificationPreferencesNotifier extends StateNotifier<NotificationPreferencesState> {
  NotificationPreferencesNotifier(this._ref) : super(NotificationPreferencesState.initial()) {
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

  Future<void> syncSchedule() async {
    final location = _ref.read(userLocationProvider);
    final settings = _ref.read(appSettingsProvider);
    final prayerService = _ref.read(prayerTimeServiceProvider);
    final notifService = _ref.read(notificationServiceProvider);

    if (!location.isConfigured) {
      await notifService.cancelAll();
      return;
    }

    final schedule = prayerService.calculateSchedule(
      latitude: location.latitude,
      longitude: location.longitude,
      timezoneId: location.timezoneId,
      date: DateTime.now(),
      calculationMethod: settings.calculationMethod,
      madhhab: settings.madhhab,
      manualAdjustmentMinutes: settings.manualAdjustmentMinutes,
    );

    final prayers = [
      (Prayer.fajr, 'fajr', schedule.fajr, 'Fajr'),
      (Prayer.dhuhr, 'dhuhr', schedule.dhuhr, 'Dhuhr'),
      (Prayer.asr, 'asr', schedule.asr, 'Asr'),
      (Prayer.maghrib, 'maghrib', schedule.maghrib, 'Maghrib'),
      (Prayer.isha, 'isha', schedule.isha, 'Isha'),
    ];

    for (final (_, key, time, name) in prayers) {
      final enabled = state.preferences[key] ?? true;
      try {
        if (enabled) {
          await notifService.schedulePrayerNotification(
            prayerName: key,
            time: time,
            title: 'Time for $name Prayer',
            body: 'It is time for the $name prayer in ${location.cityName}.',
          );
        } else {
          await notifService.cancelPrayerNotification(key);
        }
      } catch (_) {}
    }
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

final notificationPreferencesProvider =
    StateNotifierProvider<NotificationPreferencesNotifier, NotificationPreferencesState>((ref) {
  return NotificationPreferencesNotifier(ref);
});
