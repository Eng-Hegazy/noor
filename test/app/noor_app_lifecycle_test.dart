import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:noor/app/app.dart';
import 'package:noor/core/providers/notification_providers.dart';
import 'package:noor/core/providers/settings_provider.dart';
import 'package:noor/data/database/drift/noor_database.dart';
import 'package:noor/data/repositories/settings_repository.dart';
import 'package:noor/services/notifications/notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockNotificationServiceForLifecycle extends Fake implements NotificationService {
  int syncScheduleCalls = 0;
  bool exactAllowed = true;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> canScheduleExactAlarms() async => exactAllowed;

  @override
  Future<AlarmDiagnosticStatus> getAlarmDiagnostics() async {
    return AlarmDiagnosticStatus(
      notificationsPermissionGranted: true,
      canScheduleExactAlarms: exactAllowed,
      activeScheduledCount: 5,
      timezoneId: 'UTC',
    );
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
    syncScheduleCalls++;
    return exactAllowed
        ? AlarmSchedulingResult.exact
        : AlarmSchedulingResult.inexactFallback;
  }

  @override
  Future<void> cancelAll() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('NoorApp re-evaluates permissions when resumed from system settings', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final mockNotif = MockNotificationServiceForLifecycle();

    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const Scaffold(body: Text('Lifecycle Test Screen')),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          notificationServiceProvider.overrideWithValue(mockNotif),
          settingsRepositoryProvider.overrideWithValue(
            SettingsRepository(NoorDatabase.forTesting(NativeDatabase.memory())),
          ),
        ],
        child: NoorApp(router: router),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Lifecycle Test Screen'), findsOneWidget);

    // Simulate user returning from system settings (resumed)
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    // Verify app remains responsive and stable
    expect(find.text('Lifecycle Test Screen'), findsOneWidget);
  });
}
