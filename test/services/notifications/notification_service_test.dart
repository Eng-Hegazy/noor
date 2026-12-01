import 'package:adhan_dart/adhan_dart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/providers/notification_providers.dart';
import 'package:noor/services/notifications/notification_service.dart';

class MockNotificationService extends NotificationService {
  final List<String> scheduled = [];
  final List<String> cancelled = [];
  final List<int> scheduledIds = [];
  final List<int> cancelledIds = [];
  bool permissionsRequested = false;
  bool isInitialized = false;
  bool testAlarmTriggered = false;
  bool testPrayerTriggered = false;

  bool exactAlarmsPermitted = true;

  @override
  Future<void> initialize() async {
    isInitialized = true;
  }

  @override
  Future<bool> canScheduleExactAlarms() async => exactAlarmsPermitted;

  @override
  Future<bool> requestExactAlarmsPermission() async {
    permissionsRequested = true;
    return exactAlarmsPermitted;
  }

  @override
  Future<AlarmSchedulingResult> schedulePrayerNotification({
    required String prayerName,
    required DateTime time,
    String? title,
    String? body,
  }) async {
    scheduled.add(prayerName);
    return exactAlarmsPermitted
        ? AlarmSchedulingResult.exact
        : AlarmSchedulingResult.inexactFallback;
  }

  @override
  Future<AlarmSchedulingResult> schedulePrayerWithId({
    required int id,
    required String prayerName,
    required DateTime time,
    String? title,
    String? body,
    bool playSound = true,
    bool enableVibration = true,
  }) async {
    scheduled.add(prayerName);
    scheduledIds.add(id);
    return exactAlarmsPermitted
        ? AlarmSchedulingResult.exact
        : AlarmSchedulingResult.inexactFallback;
  }

  @override
  Future<AlarmSchedulingResult> scheduleFajrAlarm({
    required int id,
    required DateTime time,
    required String title,
    required String body,
    bool playSound = true,
    bool enableVibration = true,
  }) async {
    scheduled.add('fajr_alarm');
    scheduledIds.add(id);
    return exactAlarmsPermitted
        ? AlarmSchedulingResult.exact
        : AlarmSchedulingResult.inexactFallback;
  }

  @override
  Future<void> cancelPrayerNotification(String prayerName) async {
    cancelled.add(prayerName);
  }

  @override
  Future<void> cancelById(int id) async {
    cancelledIds.add(id);
  }

  @override
  Future<void> cancelAll() async {
    cancelled.clear();
    scheduled.clear();
    scheduledIds.clear();
    cancelledIds.clear();
  }

  @override
  Future<bool> requestPermissions() async {
    permissionsRequested = true;
    return true;
  }

  @override
  Future<void> triggerTestAlarm({
    required String title,
    required String body,
  }) async {
    testAlarmTriggered = true;
  }

  @override
  Future<void> triggerTestPrayerNotification({
    required String title,
    required String body,
  }) async {
    testPrayerTriggered = true;
  }
}

void main() {
  group('NotificationService & NotificationPreferencesState', () {
    test('NotificationPreferencesState correctly maps prayer keys', () {
      const state = NotificationPreferencesState(
        preferences: {
          'fajr': true,
          'dhuhr': false,
          'asr': true,
          'maghrib': true,
          'isha': false,
        },
      );

      expect(state.isEnabled(Prayer.fajr), isTrue);
      expect(state.isEnabled(Prayer.dhuhr), isFalse);
      expect(state.isEnabled(Prayer.asr), isTrue);
      expect(state.isEnabled(Prayer.maghrib), isTrue);
      expect(state.isEnabled(Prayer.isha), isFalse);
      expect(state.isEnabled(Prayer.sunrise), isFalse);
    });

    test('MockNotificationService records schedule, cancel, and permissions', () async {
      final service = MockNotificationService();

      await service.initialize();
      expect(service.isInitialized, isTrue);

      await service.requestPermissions();
      expect(service.permissionsRequested, isTrue);

      await service.schedulePrayerNotification(
        prayerName: 'fajr',
        time: DateTime.now().add(const Duration(hours: 1)),
        title: 'Fajr',
        body: 'Time for Fajr',
      );
      expect(service.scheduled, contains('fajr'));

      await service.cancelPrayerNotification('fajr');
      expect(service.cancelled, contains('fajr'));

      await service.cancelAll();
      expect(service.scheduled, isEmpty);
      expect(service.cancelled, isEmpty);
    });

    test('FajrAlarmConfig copyWith and default values work properly', () {
      const config = FajrAlarmConfig();
      expect(config.enabled, isFalse);
      expect(config.useCalculatedFajr, isTrue);
      expect(config.leadTimeMinutes, equals(15));
      expect(config.manualHour, equals(5));
      expect(config.manualMinute, equals(0));

      final updated = config.copyWith(
        enabled: true,
        leadTimeMinutes: 20,
        manualHour: 4,
        manualMinute: 30,
      );
      expect(updated.enabled, isTrue);
      expect(updated.leadTimeMinutes, equals(20));
      expect(updated.manualHour, equals(4));
      expect(updated.manualMinute, equals(30));
    });

    test('Fajr alarm test and preview triggers testAlarm', () async {
      final service = MockNotificationService();
      await service.triggerTestAlarm(
        title: 'Test',
        body: 'Test Body',
      );
      expect(service.testAlarmTriggered, isTrue);

      await service.triggerTestPrayerNotification(
        title: 'Prayer Test',
        body: 'Body',
      );
      expect(service.testPrayerTriggered, isTrue);
    });

    test('MockNotificationService reports exact vs fallback scheduling accurately', () async {
      final service = MockNotificationService();

      // When exact is permitted
      service.exactAlarmsPermitted = true;
      expect(await service.canScheduleExactAlarms(), isTrue);
      final exactRes = await service.schedulePrayerNotification(
        prayerName: 'fajr',
        time: DateTime.now().add(const Duration(hours: 1)),
      );
      expect(exactRes, equals(AlarmSchedulingResult.exact));

      // When exact is denied
      service.exactAlarmsPermitted = false;
      expect(await service.canScheduleExactAlarms(), isFalse);
      final fallbackRes = await service.schedulePrayerNotification(
        prayerName: 'fajr',
        time: DateTime.now().add(const Duration(hours: 1)),
      );
      expect(fallbackRes, equals(AlarmSchedulingResult.inexactFallback));
    });
  });
}
