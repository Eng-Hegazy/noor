import 'package:drift/native.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/providers/location_provider.dart';
import 'package:noor/core/providers/notification_providers.dart';
import 'package:noor/core/providers/settings_provider.dart';
import 'package:noor/data/database/drift/noor_database.dart';
import 'package:noor/data/repositories/settings_repository.dart';
import 'package:noor/services/location/city_database.dart';
import 'package:noor/services/notifications/local_notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class ControllableAndroidPlugin implements AndroidFlutterLocalNotificationsPlugin {
  bool exactAllowed = true;
  bool notificationsEnabled = true;
  bool exactPermissionRequested = false;
  bool notificationPermissionRequested = false;

  @override
  Future<bool?> canScheduleExactNotifications() async => exactAllowed;

  @override
  Future<bool?> areNotificationsEnabled() async => notificationsEnabled;

  @override
  Future<bool?> requestExactAlarmsPermission() async {
    exactPermissionRequested = true;
    return exactAllowed;
  }

  @override
  Future<bool?> requestNotificationsPermission() async {
    notificationPermissionRequested = true;
    return notificationsEnabled;
  }

  @override
  Future<void> createNotificationChannel(AndroidNotificationChannel channel) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class ControllableNotificationsPlugin implements FlutterLocalNotificationsPlugin {
  final androidPlugin = ControllableAndroidPlugin();
  bool initialized = false;
  final List<int> scheduledIds = [];
  final Map<int, AndroidScheduleMode?> scheduleModes = {};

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
    scheduledIds.add(id);
    scheduleModes[id] = androidScheduleMode;
  }

  @override
  Future<void> cancel(int id, {String? tag}) async {
    scheduledIds.remove(id);
    scheduleModes.remove(id);
  }

  @override
  Future<void> cancelAll() async {
    scheduledIds.clear();
    scheduleModes.clear();
  }

  @override
  Future<List<PendingNotificationRequest>> pendingNotificationRequests() async {
    return scheduledIds
        .map((id) => PendingNotificationRequest(id, 'Title', 'Body', ''))
        .toList();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #resolvePlatformSpecificImplementation) {
      if (invocation.typeArguments.isNotEmpty &&
          invocation.typeArguments.first ==
              AndroidFlutterLocalNotificationsPlugin) {
        return androidPlugin;
      }
      return null;
    }
    return super.noSuchMethod(invocation);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tz.initializeTimeZones();

  group('Notification & Exact Alarm Permission Flow & Fallback Paths', () {
    late ControllableNotificationsPlugin fakePlugin;
    late LocalNotificationService localService;
    late ProviderContainer container;

    late NoorDatabase db;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      db = NoorDatabase.forTesting(NativeDatabase.memory());

      fakePlugin = ControllableNotificationsPlugin();
      localService = LocalNotificationService(plugin: fakePlugin, isAndroid: true);

      container = ProviderContainer(
        overrides: [
          notificationServiceProvider.overrideWithValue(localService),
          settingsRepositoryProvider.overrideWithValue(
            SettingsRepository(db),
          ),
        ],
      );

      // Set user location so notifications can be calculated
      final cairo = CityDatabase.cities.firstWhere((c) => c.nameEn.contains('Cairo'));
      container.read(userLocationProvider.notifier).setManualCity(cairo);
    });

    tearDown(() async {
      container.dispose();
      await db.close();
    });

    test('exact alarms granted schedules using exactAllowWhileIdle without fallback flag', () async {
      fakePlugin.androidPlugin.exactAllowed = true;

      final notifNotifier = container.read(notificationPreferencesProvider.notifier);
      await notifNotifier.syncSchedule();

      final state = container.read(notificationPreferencesProvider);
      expect(state.canScheduleExact, isTrue);
      expect(state.hasInexactFallback, isFalse);

      expect(fakePlugin.scheduledIds, isNotEmpty);
      expect(
        fakePlugin.scheduleModes.values,
        everyElement(equals(AndroidScheduleMode.exactAllowWhileIdle)),
      );
    });

    test('exact alarms denied schedules using inexactAllowWhileIdle and sets hasInexactFallback: true', () async {
      fakePlugin.androidPlugin.exactAllowed = false;

      final notifNotifier = container.read(notificationPreferencesProvider.notifier);
      await notifNotifier.syncSchedule();

      final state = container.read(notificationPreferencesProvider);
      expect(state.canScheduleExact, isFalse);
      expect(state.hasInexactFallback, isTrue);

      expect(fakePlugin.scheduledIds, isNotEmpty);
      expect(
        fakePlugin.scheduleModes.values,
        everyElement(equals(AndroidScheduleMode.inexactAllowWhileIdle)),
      );
    });

    test('notification permission denied reflects accurately in AlarmDiagnosticStatus', () async {
      fakePlugin.androidPlugin.notificationsEnabled = false;
      fakePlugin.androidPlugin.exactAllowed = true;

      final diag = await container.read(alarmDiagnosticsProvider.future);
      expect(diag.notificationsPermissionGranted, isFalse);
      expect(diag.canScheduleExactAlarms, isTrue);
    });

    test('simulating user returning from system settings dynamically re-evaluates permission state', () async {
      // Step 1: User initially has exact alarms denied
      fakePlugin.androidPlugin.exactAllowed = false;
      final notifNotifier = container.read(notificationPreferencesProvider.notifier);
      final fajrNotifier = container.read(fajrAlarmProvider.notifier);

      await notifNotifier.syncSchedule();
      await fajrNotifier.checkExactAlarmEligibility();

      var notifState = container.read(notificationPreferencesProvider);
      var fajrState = container.read(fajrAlarmProvider);
      expect(notifState.canScheduleExact, isFalse);
      expect(notifState.hasInexactFallback, isTrue);
      expect(fajrState.canScheduleExact, isFalse);

      // Step 2: User opens system settings, grants exact alarms, and returns to app (simulated)
      fakePlugin.androidPlugin.exactAllowed = true;
      fakePlugin.androidPlugin.notificationsEnabled = true;

      // App lifecycle resume trigger
      await notifNotifier.syncSchedule();
      await fajrNotifier.checkExactAlarmEligibility();
      container.invalidate(alarmDiagnosticsProvider);

      notifState = container.read(notificationPreferencesProvider);
      fajrState = container.read(fajrAlarmProvider);
      final diag = await container.read(alarmDiagnosticsProvider.future);

      expect(notifState.canScheduleExact, isTrue);
      expect(notifState.hasInexactFallback, isFalse);
      expect(fajrState.canScheduleExact, isTrue);
      expect(diag.canScheduleExactAlarms, isTrue);
      expect(diag.notificationsPermissionGranted, isTrue);
      expect(
        fakePlugin.scheduleModes.values,
        everyElement(equals(AndroidScheduleMode.exactAllowWhileIdle)),
      );
    });

    test('simulating user revoking exact alarm permission in settings smoothly falls back to inexact', () async {
      // Step 1: User initially has exact alarms granted
      fakePlugin.androidPlugin.exactAllowed = true;
      final notifNotifier = container.read(notificationPreferencesProvider.notifier);
      final fajrNotifier = container.read(fajrAlarmProvider.notifier);

      await notifNotifier.syncSchedule();
      await fajrNotifier.checkExactAlarmEligibility();

      var notifState = container.read(notificationPreferencesProvider);
      expect(notifState.canScheduleExact, isTrue);
      expect(notifState.hasInexactFallback, isFalse);

      // Step 2: User revokes permission in system settings and returns
      fakePlugin.androidPlugin.exactAllowed = false;

      // App lifecycle resume trigger
      await notifNotifier.syncSchedule();
      await fajrNotifier.checkExactAlarmEligibility();
      container.invalidate(alarmDiagnosticsProvider);

      notifState = container.read(notificationPreferencesProvider);
      final fajrState = container.read(fajrAlarmProvider);
      final diag = await container.read(alarmDiagnosticsProvider.future);

      expect(notifState.canScheduleExact, isFalse);
      expect(notifState.hasInexactFallback, isTrue);
      expect(fajrState.canScheduleExact, isFalse);
      expect(diag.canScheduleExactAlarms, isFalse);
      expect(
        fakePlugin.scheduleModes.values,
        everyElement(equals(AndroidScheduleMode.inexactAllowWhileIdle)),
      );
    });
  });
}
