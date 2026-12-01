import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/services/notifications/local_notification_service.dart';
import 'package:noor/services/notifications/notification_service.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class FakeAndroidFlutterLocalNotificationsPlugin
    implements AndroidFlutterLocalNotificationsPlugin {
  bool exactAllowed = true;
  bool exactPermissionRequested = false;

  @override
  Future<bool?> canScheduleExactNotifications() async => exactAllowed;

  @override
  Future<bool?> requestExactAlarmsPermission() async {
    exactPermissionRequested = true;
    return exactAllowed;
  }

  @override
  Future<void> createNotificationChannel(
    AndroidNotificationChannel notificationChannel,
  ) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeNotificationsPlugin implements FlutterLocalNotificationsPlugin {
  final fakeAndroidPlugin = FakeAndroidFlutterLocalNotificationsPlugin();
  bool initialized = false;
  bool shouldThrowOnExact = false;
  bool shouldThrowOnAll = false;
  int zonedScheduleCallCount = 0;
  AndroidScheduleMode? lastScheduleMode;
  final List<int> scheduledIds = [];

  @override
  Future<bool?> initialize(
    InitializationSettings initializationSettings, {
    DidReceiveNotificationResponseCallback? onDidReceiveNotificationResponse,
    DidReceiveBackgroundNotificationResponseCallback?
        onDidReceiveBackgroundNotificationResponse,
  }) async {
    initialized = true;
    return true;
  }

  @override
  Future<void> zonedSchedule(
    int id,
    String? title,
    String? body,
    tz.TZDateTime scheduledDate,
    NotificationDetails notificationDetails, {
    required UILocalNotificationDateInterpretation
        uiLocalNotificationDateInterpretation,
    bool androidAllowWhileIdle = false,
    AndroidScheduleMode? androidScheduleMode,
    String? payload,
    DateTimeComponents? matchDateTimeComponents,
  }) async {
    zonedScheduleCallCount++;
    lastScheduleMode = androidScheduleMode;

    if (shouldThrowOnAll) {
      throw Exception('System-level notification scheduling failure');
    }

    if (shouldThrowOnExact &&
        androidScheduleMode == AndroidScheduleMode.exactAllowWhileIdle) {
      throw Exception(
        'SecurityException: Caller not allowed to schedule exact alarms',
      );
    }

    scheduledIds.add(id);
  }

  @override
  Future<void> cancel(int id, {String? tag}) async {
    scheduledIds.remove(id);
  }

  @override
  Future<void> cancelAll() async {
    scheduledIds.clear();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #resolvePlatformSpecificImplementation) {
      if (invocation.typeArguments.isNotEmpty &&
          invocation.typeArguments.first ==
              AndroidFlutterLocalNotificationsPlugin) {
        return fakeAndroidPlugin;
      }
      return null;
    }
    return super.noSuchMethod(invocation);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tz.initializeTimeZones();

  group('LocalNotificationService - Exact Alarms & Inexact Fallbacks', () {
    late FakeNotificationsPlugin fakePlugin;
    late LocalNotificationService service;

    setUp(() {
      fakePlugin = FakeNotificationsPlugin();
      service = LocalNotificationService(plugin: fakePlugin);
    });

    test('canScheduleExactAlarms returns true on non-Android platform', () async {
      final canSchedule = await service.canScheduleExactAlarms();
      expect(canSchedule, isTrue);
    });

    test('requestExactAlarmsPermission returns true on non-Android platform', () async {
      final granted = await service.requestExactAlarmsPermission();
      expect(granted, isTrue);
    });

    test('schedulePrayerWithId returns AlarmSchedulingResult.exact when exact scheduling succeeds', () async {
      final futureTime = DateTime.now().add(const Duration(hours: 2));

      final result = await service.schedulePrayerWithId(
        id: 101,
        prayerName: 'fajr',
        time: futureTime,
        title: 'Fajr',
        body: 'Time for Fajr prayer',
      );

      expect(result, equals(AlarmSchedulingResult.exact));
      expect(fakePlugin.lastScheduleMode, equals(AndroidScheduleMode.exactAllowWhileIdle));
      expect(fakePlugin.scheduledIds, contains(101));
    });

    test('schedulePrayerWithId gracefully falls back to inexact when exact scheduling throws', () async {
      fakePlugin.shouldThrowOnExact = true;
      final futureTime = DateTime.now().add(const Duration(hours: 3));

      final result = await service.schedulePrayerWithId(
        id: 103,
        prayerName: 'dhuhr',
        time: futureTime,
        title: 'Dhuhr',
        body: 'Time for Dhuhr prayer',
      );

      // Verify explicit notification of fallback
      expect(result, equals(AlarmSchedulingResult.inexactFallback));
      expect(fakePlugin.lastScheduleMode, equals(AndroidScheduleMode.inexactAllowWhileIdle));
      expect(fakePlugin.scheduledIds, contains(103));
      // First attempt failed, second fallback succeeded
      expect(fakePlugin.zonedScheduleCallCount, equals(2));
    });

    test('schedulePrayerWithId returns AlarmSchedulingResult.failed when both exact and inexact fail', () async {
      fakePlugin.shouldThrowOnAll = true;
      final futureTime = DateTime.now().add(const Duration(hours: 4));

      final result = await service.schedulePrayerWithId(
        id: 104,
        prayerName: 'asr',
        time: futureTime,
        title: 'Asr',
        body: 'Time for Asr prayer',
      );

      expect(result, equals(AlarmSchedulingResult.failed));
      expect(fakePlugin.scheduledIds, isEmpty);
    });

    test('schedulePrayerWithId returns AlarmSchedulingResult.failed for past times', () async {
      final pastTime = DateTime.now().subtract(const Duration(minutes: 30));

      final result = await service.schedulePrayerWithId(
        id: 105,
        prayerName: 'maghrib',
        time: pastTime,
        title: 'Maghrib',
        body: 'Time for Maghrib prayer',
      );

      expect(result, equals(AlarmSchedulingResult.failed));
      expect(fakePlugin.zonedScheduleCallCount, equals(0));
    });

    test('scheduleFajrAlarm returns AlarmSchedulingResult.exact and schedules high priority', () async {
      final futureTime = DateTime.now().add(const Duration(hours: 8));

      final result = await service.scheduleFajrAlarm(
        id: 2001,
        time: futureTime,
        title: 'منبه الفجر',
        body: 'الصلاة خير من النوم',
      );

      expect(result, equals(AlarmSchedulingResult.exact));
      expect(fakePlugin.lastScheduleMode, equals(AndroidScheduleMode.exactAllowWhileIdle));
      expect(fakePlugin.scheduledIds, contains(2001));
    });

    test('scheduleFajrAlarm falls back to inexact when exact fails', () async {
      fakePlugin.shouldThrowOnExact = true;
      final futureTime = DateTime.now().add(const Duration(hours: 8));

      final result = await service.scheduleFajrAlarm(
        id: 2002,
        time: futureTime,
        title: 'منبه الفجر',
        body: 'الصلاة خير من النوم',
      );

      expect(result, equals(AlarmSchedulingResult.inexactFallback));
      expect(fakePlugin.lastScheduleMode, equals(AndroidScheduleMode.inexactAllowWhileIdle));
      expect(fakePlugin.scheduledIds, contains(2002));
      expect(fakePlugin.zonedScheduleCallCount, equals(2));
    });

    test('schedulePrayerNotification maps name and delegates to schedulePrayerWithId', () async {
      final futureTime = DateTime.now().add(const Duration(hours: 1));

      final result = await service.schedulePrayerNotification(
        prayerName: 'isha',
        time: futureTime,
      );

      expect(result, equals(AlarmSchedulingResult.exact));
      expect(fakePlugin.scheduledIds, contains(106));
    });
  });
}
