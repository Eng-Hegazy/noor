import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:noor/core/providers/location_provider.dart';
import 'package:noor/core/providers/notification_providers.dart';
import 'package:noor/core/providers/settings_provider.dart';
import 'package:noor/data/database/drift/noor_database.dart';
import 'package:noor/data/repositories/settings_repository.dart';
import 'package:noor/features/prayer/presentation/widgets/fajr_alarm_card.dart';
import 'package:noor/services/location/city_database.dart';
import 'package:noor/services/notifications/notification_service.dart';
import 'package:noor/services/notifications/real_alarm_bridge.dart';

class FakeSettingsRepository extends SettingsRepository {
  FakeSettingsRepository(super.db);

  final Map<String, bool> _prefs = {
    'fajr': true,
    'dhuhr': true,
    'asr': true,
    'maghrib': true,
    'isha': true,
  };

  @override
  Future<AppSetting> getSettings() async {
    return const AppSetting(
      id: 1,
      languageCode: 'en',
      themeMode: 'system',
      calculationMethod: 'muslim_world_league',
      madhhab: 'shafi',
      manualAdjustmentMinutes: 0.0,
    );
  }

  @override
  Future<Map<String, bool>> getNotificationPreferences() async {
    return Map.from(_prefs);
  }

  @override
  Future<void> setNotificationPreference({
    required String prayerName,
    required bool enabled,
    int offsetMinutes = 0,
  }) async {
    _prefs[prayerName] = enabled;
  }
}

class TestMockNotificationService extends NotificationService {
  bool exactPermitted = true;
  final List<Map<String, dynamic>> scheduled = [];

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermissions() async => true;

  @override
  Future<bool> canScheduleExactAlarms() async => exactPermitted;

  @override
  Future<bool> requestExactAlarmsPermission() async => exactPermitted;

  @override
  Future<AlarmSchedulingResult> schedulePrayerNotification({
    required String prayerName,
    required DateTime time,
    String? title,
    String? body,
    bool playSound = true,
    bool enableVibration = true,
  }) async =>
      AlarmSchedulingResult.exact;

  @override
  Future<AlarmSchedulingResult> schedulePrayerWithId({
    required int id,
    required String prayerName,
    required DateTime time,
    String? title,
    String? body,
    bool playSound = true,
    bool enableVibration = true,
  }) async =>
      AlarmSchedulingResult.exact;

  @override
  Future<AlarmSchedulingResult> scheduleFajrAlarm({
    required int id,
    required DateTime time,
    required String title,
    required String body,
    bool playSound = true,
    bool enableVibration = true,
  }) async {
    scheduled.add({
      'id': id,
      'time': time,
      'title': title,
      'body': body,
    });
    return AlarmSchedulingResult.exact;
  }

  @override
  Future<void> cancelPrayerNotification(String prayerName) async {}

  @override
  Future<void> cancelById(int id) async {}

  @override
  Future<void> cancelAll() async {}

  @override
  Future<void> triggerTestAlarm({
    required String title,
    required String body,
  }) async {}

  @override
  Future<void> triggerTestPrayerNotification({
    required String title,
    required String body,
  }) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Fajr Alarm Snooze Configuration & Persistence', () {
    final List<MethodCall> channelCalls = [];
    late NoorDatabase db;
    late FakeSettingsRepository settingsRepo;
    ProviderContainer? activeContainer;

    setUp(() {
      channelCalls.clear();
      db = NoorDatabase.forTesting(NativeDatabase.memory());
      settingsRepo = FakeSettingsRepository(db);

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('org.noor.noor/real_alarms'),
        (MethodCall call) async {
          channelCalls.add(call);
          if (call.method == 'getAlarmSoundChoice') {
            return {'choice': 'system', 'uri': null};
          }
          if (call.method == 'scheduleAlarm') {
            return 'exact';
          }
          if (call.method == 'getSnoozeMinutes') {
            return 10;
          }
          return null;
        },
      );
    });

    tearDown(() async {
      activeContainer?.dispose();
      activeContainer = null;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('org.noor.noor/real_alarms'),
        null,
      );
      await db.close();
    });

    test('FajrAlarmConfig default snooze is 10 and copyWith preserves/updates it', () {
      const config = FajrAlarmConfig();
      expect(config.snoozeMinutes, equals(10));

      final updated = config.copyWith(snoozeMinutes: 20);
      expect(updated.snoozeMinutes, equals(20));
      expect(updated.enabled, isFalse);
    });

    test('FajrAlarmNotifier loads persisted snooze duration from SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({
        'fajr_alarm_snooze': 15,
        'fajr_alarm_enabled': true,
      });

      final mockNotif = TestMockNotificationService();
      final container = ProviderContainer(
        overrides: [
          notificationServiceProvider.overrideWithValue(mockNotif),
          settingsRepositoryProvider.overrideWithValue(settingsRepo),
        ],
      );
      activeContainer = container;

      // Read notifier to trigger preference load
      container.read(fajrAlarmProvider.notifier);
      await pumpEventQueue();

      final state = container.read(fajrAlarmProvider);
      expect(state.snoozeMinutes, equals(15));
      expect(state.enabled, isTrue);

      // Check that native bridge was notified of loaded snooze duration
      final setCalls = channelCalls.where((c) => c.method == 'setSnoozeMinutes').toList();
      expect(setCalls, isNotEmpty);
      final args = setCalls.last.arguments as Map<dynamic, dynamic>;
      expect(args['minutes'], equals(15));
    });

    test('FajrAlarmNotifier setSnoozeMinutes persists to SharedPreferences and invokes native bridge', () async {
      SharedPreferences.setMockInitialValues({});

      final mockNotif = TestMockNotificationService();
      final container = ProviderContainer(
        overrides: [
          notificationServiceProvider.overrideWithValue(mockNotif),
          settingsRepositoryProvider.overrideWithValue(settingsRepo),
        ],
      );
      activeContainer = container;

      final notifier = container.read(fajrAlarmProvider.notifier);
      await pumpEventQueue();

      // Change snooze to 20 minutes
      await notifier.setSnoozeMinutes(20);

      expect(container.read(fajrAlarmProvider).snoozeMinutes, equals(20));

      // Verify written to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('fajr_alarm_snooze'), equals(20));

      // Verify MethodChannel invocation
      final setCalls = channelCalls.where((c) => c.method == 'setSnoozeMinutes').toList();
      expect(setCalls, isNotEmpty);
      final setArgs = setCalls.last.arguments as Map<dynamic, dynamic>;
      expect(setArgs['minutes'], equals(20));
    });

    test('RealAlarmBridge.schedule passes snoozeMinutes to native channel', () async {
      channelCalls.clear();
      final scheduledTime = DateTime.now().add(const Duration(hours: 4));

      await RealAlarmBridge.schedule(
        id: 2001,
        time: scheduledTime,
        title: 'منبه الفجر',
        body: 'الصلاة خير من النوم',
        mode: 'fajr',
        soundEnabled: true,
        vibrationEnabled: true,
        snoozeMinutes: 15,
      );

      final scheduleCalls = channelCalls.where((c) => c.method == 'scheduleAlarm').toList();
      expect(scheduleCalls, hasLength(1));
      final args = scheduleCalls.first.arguments as Map<dynamic, dynamic>;
      expect(args['id'], equals(2001));
      expect(args['mode'], equals('fajr'));
      expect(args['snoozeMinutes'], equals(15));
    });

    test('RealAlarmBridge.stop and setSnoozeMinutes invoke channel correctly', () async {
      channelCalls.clear();

      await RealAlarmBridge.stop();
      expect(channelCalls.any((c) => c.method == 'stopAlarm'), isTrue);

      await RealAlarmBridge.setSnoozeMinutes(5);
      final setCalls = channelCalls.where((c) => c.method == 'setSnoozeMinutes').toList();
      expect(setCalls, isNotEmpty);
      final args = setCalls.last.arguments as Map<dynamic, dynamic>;
      expect(args['minutes'], equals(5));
    });

    testWidgets('FajrAlarmCard bottom sheet displays Snooze Duration chips and allows changing duration',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({
        'fajr_alarm_enabled': true,
        'fajr_alarm_snooze': 10,
      });

      final mockNotif = TestMockNotificationService();
      final container = ProviderContainer(
        overrides: [
          notificationServiceProvider.overrideWithValue(mockNotif),
          settingsRepositoryProvider.overrideWithValue(settingsRepo),
        ],
      );
      activeContainer = container;

      final cairo = CityDatabase.cities.firstWhere((c) => c.nameEn.contains('Cairo'));
      container.read(userLocationProvider.notifier).setManualCity(cairo);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: FajrAlarmCard(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Open settings bottom sheet by tapping Configure / إعدادات المنبه button
      final configButton = find.byIcon(Icons.tune_rounded);
      expect(configButton, findsOneWidget);
      await tester.tap(configButton);
      await tester.pumpAndSettle();

      // Bottom sheet is open; check for Snooze Duration header
      expect(find.text('Snooze Duration'), findsOneWidget);

      // Verify the 5 min choice chip exists (unique to snooze choices)
      final snooze5Chip = find.text('5 min');
      expect(snooze5Chip, findsOneWidget);

      // Scroll to ensure visible and tap
      await tester.ensureVisible(snooze5Chip);
      await tester.pumpAndSettle();
      await tester.tap(snooze5Chip);
      await tester.pumpAndSettle();

      // State is updated to 5
      expect(container.read(fajrAlarmProvider).snoozeMinutes, equals(5));

      // SharedPreferences updated
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('fajr_alarm_snooze'), equals(5));
    });
  });
}
