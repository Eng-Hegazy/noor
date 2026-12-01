import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:noor/app/app.dart';
import 'package:noor/core/providers/database_providers.dart';
import 'package:noor/core/providers/settings_provider.dart';
import 'package:noor/core/routing/app_router.dart';
import 'package:noor/core/routing/onboarding_preferences.dart';
import 'package:noor/data/database/drift/noor_database.dart';
import 'package:noor/data/repositories/settings_repository.dart';
import 'package:noor/features/home/presentation/screens/home_screen.dart';
import 'package:noor/features/settings/presentation/screens/onboarding_language_screen.dart';

void main() {
  late NoorDatabase mockDb;

  setUp(() {
    mockDb = NoorDatabase.forTesting(NativeDatabase.memory());
    SharedPreferences.setMockInitialValues({});
    OnboardingPreferences.setForTesting(false);
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('dexterous.com/flutter/local_notifications'),
      (call) async => call.method == 'initialize' ? true : null,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('org.noor.noor/alarm'),
      (call) async => null,
    );
  });

  tearDown(() async {
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('dexterous.com/flutter/local_notifications'),
      null,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('org.noor.noor/alarm'),
      null,
    );
    await mockDb.close();
    OnboardingPreferences.setForTesting(false);
  });

  Widget buildApp({GoRouter? router}) {
    return ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(mockDb),
        settingsRepositoryProvider.overrideWithValue(SettingsRepository(mockDb)),
      ],
      child: NoorApp(router: router),
    );
  }

  testWidgets('1. First launch: displays onboarding language screen with Arabic and English options',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    OnboardingPreferences.setForTesting(false);

    final router = createAppRouter();
    await tester.pumpWidget(buildApp(router: router));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingLanguageScreen), findsOneWidget);
    expect(find.text('العربية'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('متابعة'), findsOneWidget); // Default is Arabic selection
    expect(find.byType(HomeScreen), findsNothing);
  });

  testWidgets('2. Completing onboarding: selects language, presses continue, saves preference and opens Home',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    OnboardingPreferences.setForTesting(false);

    final router = createAppRouter();
    await tester.pumpWidget(buildApp(router: router));
    await tester.pumpAndSettle();

    // Confirm initial onboarding screen
    expect(find.byType(OnboardingLanguageScreen), findsOneWidget);

    // Tap English option
    await tester.ensureVisible(find.text('English'));
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    // Button should now show "Continue"
    expect(find.text('Continue'), findsOneWidget);

    // Tap Continue
    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pumpAndSettle();

    // Verify user is now on HomeScreen
    expect(find.byType(HomeScreen), findsOneWidget);

    // Verify OnboardingPreferences recorded completion
    expect(OnboardingPreferences.isCompleted, isTrue);

    // Verify SharedPreferences persisted completion
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('onboarding_completed'), isTrue);
  });

  testWidgets('3. Subsequent launch: skips onboarding and routes directly to Home',
      (tester) async {
    // Simulate user who already completed onboarding
    SharedPreferences.setMockInitialValues({'onboarding_completed': true});
    OnboardingPreferences.setForTesting(true);

    final router = createAppRouter();
    await tester.pumpWidget(buildApp(router: router));
    await tester.pumpAndSettle();

    // Should immediately show HomeScreen without displaying Onboarding
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(OnboardingLanguageScreen), findsNothing);
  });

  testWidgets('4. Language preference persistence: Arabic selection configures RTL Arabic locale',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    OnboardingPreferences.setForTesting(false);

    final router = createAppRouter();
    await tester.pumpWidget(buildApp(router: router));
    await tester.pumpAndSettle();

    // Default selection is Arabic; tap 'متابعة'
    await tester.ensureVisible(find.text('متابعة'));
    await tester.tap(find.text('متابعة'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);

    // Verify stored database settings
    final repo = SettingsRepository(mockDb);
    final settings = await repo.getSettings();
    expect(settings.languageCode, equals('ar'));

    // Verify Directionality is RTL for Arabic
    final element = tester.element(find.byType(HomeScreen));
    final directionality = Directionality.of(element);
    expect(directionality, equals(TextDirection.rtl));
  });

  testWidgets('5. Language preference persistence: English selection configures LTR English locale',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    OnboardingPreferences.setForTesting(false);

    final router = createAppRouter();
    await tester.pumpWidget(buildApp(router: router));
    await tester.pumpAndSettle();

    // Select English and tap Continue
    await tester.ensureVisible(find.text('English'));
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);

    // Verify stored database settings
    final repo = SettingsRepository(mockDb);
    final settings = await repo.getSettings();
    expect(settings.languageCode, equals('en'));

    // Verify Directionality is LTR for English
    final element = tester.element(find.byType(HomeScreen));
    final directionality = Directionality.of(element);
    expect(directionality, equals(TextDirection.ltr));
  });

  testWidgets('6. Missing or unreadable preferences: safely falls back to showing onboarding',
      (tester) async {
    // Corrupt or empty preferences
    SharedPreferences.setMockInitialValues({});
    OnboardingPreferences.setForTesting(false);

    final router = createAppRouter();
    await tester.pumpWidget(buildApp(router: router));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingLanguageScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
  });
}
