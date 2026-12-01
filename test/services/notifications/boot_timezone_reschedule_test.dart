import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/services/notifications/local_notification_service.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class FakeAndroidFlutterLocalNotificationsPlugin
    implements AndroidFlutterLocalNotificationsPlugin {
  bool exactAllowed = true;

  @override
  Future<bool?> canScheduleExactNotifications() async => exactAllowed;

  @override
  Future<bool?> areNotificationsEnabled() async => true;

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
  final List<PendingNotificationRequest> mockPending = [];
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
  Future<List<PendingNotificationRequest>> pendingNotificationRequests() async {
    return mockPending;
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
    scheduledIds.add(id);
    mockPending.add(
      PendingNotificationRequest(id, title ?? '', body ?? '', payload ?? ''),
    );
  }

  @override
  Future<void> cancel(int id, {String? tag}) async {
    scheduledIds.remove(id);
    mockPending.removeWhere((p) => p.id == id);
  }

  @override
  Future<void> cancelAll() async {
    scheduledIds.clear();
    mockPending.clear();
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

  group('LocalNotificationService - Boot & Timezone Reschedule & Diagnostics (WP-2.1)', () {
    late FakeNotificationsPlugin fakePlugin;
    late LocalNotificationService service;

    setUp(() {
      fakePlugin = FakeNotificationsPlugin();
      service = LocalNotificationService(plugin: fakePlugin);
    });

    test('getAlarmDiagnostics returns initial diagnostic status accurately', () async {
      final diag = await service.getAlarmDiagnostics();

      expect(diag.canScheduleExactAlarms, isTrue);
      expect(diag.activeScheduledCount, equals(0));
      expect(diag.timezoneId, isNotEmpty);
      expect(diag.lastRescheduledAt, isNull);
    });

    test('rescheduleAllAlarms executes callback and sets lastRescheduledAt', () async {
      bool callbackFired = false;

      final diagBefore = await service.getAlarmDiagnostics();
      expect(diagBefore.lastRescheduledAt, isNull);

      await service.rescheduleAllAlarms(
        onReschedule: () async {
          callbackFired = true;
          // Simulate scheduling 5 alarms
          for (int i = 1; i <= 5; i++) {
            await service.schedulePrayerWithId(
              id: 1000 + i,
              prayerName: 'prayer_$i',
              time: DateTime.now().add(Duration(hours: i)),
            );
          }
        },
      );

      expect(callbackFired, isTrue);

      final diagAfter = await service.getAlarmDiagnostics();
      expect(diagAfter.lastRescheduledAt, isNotNull);
      expect(diagAfter.activeScheduledCount, equals(5));
      expect(fakePlugin.scheduledIds.length, equals(5));
    });

    test('simulating reboot / timezone change cleanly cleans up and reschedules', () async {
      // 1. Initial schedule
      await service.schedulePrayerWithId(
        id: 1001,
        prayerName: 'fajr',
        time: DateTime.now().add(const Duration(hours: 1)),
      );
      expect(fakePlugin.scheduledIds, contains(1001));

      // 2. Simulate reboot/reschedule: cancel all and re-populate
      await service.rescheduleAllAlarms(
        onReschedule: () async {
          await service.cancelAll();
          await service.schedulePrayerWithId(
            id: 2001,
            prayerName: 'fajr_new_tz',
            time: DateTime.now().add(const Duration(hours: 2)),
          );
        },
      );

      final diag = await service.getAlarmDiagnostics();
      expect(diag.activeScheduledCount, equals(1));
      expect(fakePlugin.scheduledIds, contains(2001));
      expect(fakePlugin.scheduledIds, isNot(contains(1001)));
    });
  });
}
