import 'package:noor/services/notifications/prayer_notification_content_builder.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:noor/core/localization/generated/app_localizations.dart';
import 'package:noor/core/providers/database_providers.dart';
import 'package:noor/core/providers/location_provider.dart';
import 'package:noor/core/providers/notification_providers.dart';
import 'package:noor/core/providers/settings_provider.dart';
import 'package:noor/data/database/drift/noor_database.dart';
import 'package:noor/data/repositories/settings_repository.dart';
import 'package:noor/features/prayer/presentation/widgets/adhan_audio_card.dart';
import 'package:noor/services/location/location_service.dart';
import 'package:noor/services/notifications/notification_service.dart';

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
      languageCode: 'ar',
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

class TestNotificationService extends NotificationService {
  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermissions() async => true;

  @override
  Future<bool> canScheduleExactAlarms() async => true;

  @override
  Future<bool> requestExactAlarmsPermission() async => true;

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
  }) async =>
      AlarmSchedulingResult.exact;

  @override
  Future<void> cancelPrayerNotification(String prayerName) async {}

  @override
  Future<void> cancelById(int id) async {}

  @override
  Future<void> cancelAll() async {}

  @override
  Future<void> rescheduleAllAlarms({
    Future<void> Function()? onReschedule,
  }) async {}

  Future<AlarmDiagnosticStatus> getDiagnosticStatus() async {
    return const AlarmDiagnosticStatus(
      notificationsPermissionGranted: true,
      canScheduleExactAlarms: true,
      activeScheduledCount: 5,
      timezoneId: 'Africa/Cairo',
    );
  }

  @override
  Future<void> triggerTestPrayerNotification({
    required String title,
    required String body,
  }) async {}

  Future<void> triggerTestFajrAlarm({
    required String title,
    required String body,
  }) async {}
}

class FakeUserLocationNotifier extends UserLocationNotifier {
  FakeUserLocationNotifier() : super(LocationService()) {
    state = const UserLocation(
      latitude: 30.0444,
      longitude: 31.2357,
      cityName: 'Cairo',
      cityNameArabic: 'القاهرة',
      countryName: 'Egypt',
      countryNameArabic: 'مصر',
      timezoneId: 'Africa/Cairo',
      sourceType: LocationSourceType.manual,
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PrayerNotificationContentBuilder Tests', () {
    test('builds authentic Arabic prayer notifications without robotic phrases', () {
      final fajr = PrayerNotificationContentBuilder.buildPrayerNotification(
        prayerKey: 'fajr',
        languageCode: 'ar',
        cityName: 'القاهرة',
        hasAdhanAudio: true,
      );
      expect(fajr.title, contains('أذان الفجر'));
      expect(fajr.body, contains('الصَّلَاةُ خَيْرٌ مِنَ النَّوْمِ'));
      expect(fajr.body, contains('القاهرة'));
      expect(fajr.title, isNot(contains('• Fajr')));

      final dhuhr = PrayerNotificationContentBuilder.buildPrayerNotification(
        prayerKey: 'dhuhr',
        languageCode: 'ar',
        cityName: 'مكة المكرمة',
        hasAdhanAudio: true,
      );
      expect(dhuhr.title, contains('أذان الظهر'));
      expect(dhuhr.body, contains('أَرِحْنَا بِهَا يَا بِلَالُ'));

      final asr = PrayerNotificationContentBuilder.buildPrayerNotification(
        prayerKey: 'asr',
        languageCode: 'ar',
        cityName: 'المدينة المنورة',
        hasAdhanAudio: true,
      );
      expect(asr.title, contains('أذان العصر'));
      expect(asr.body, contains('الصَّلَاةِ الْوُسْطَىٰ'));
    });

    test('builds pure English prayer notifications without Arabic leakage', () {
      final fajr = PrayerNotificationContentBuilder.buildPrayerNotification(
        prayerKey: 'fajr',
        languageCode: 'en',
        cityName: 'London',
        hasAdhanAudio: true,
      );
      expect(fajr.title, contains('Fajr Prayer'));
      expect(fajr.body, contains('Prayer is better than sleep'));
      expect(fajr.body, contains('London'));
      expect(fajr.title, isNot(contains('أذان')));

      final maghrib = PrayerNotificationContentBuilder.buildPrayerNotification(
        prayerKey: 'maghrib',
        languageCode: 'en',
        cityName: 'New York',
        hasAdhanAudio: true,
      );
      expect(maghrib.title, contains('Maghrib Prayer'));
      expect(maghrib.body, contains('New York'));
    });

    test('builds respectful Fajr alarm notification with lead time in ar and en', () {
      final arWithLead = PrayerNotificationContentBuilder.buildFajrAlarmNotification(
        languageCode: 'ar',
        leadTimeMinutes: 15,
        isCalculated: true,
      );
      expect(arWithLead.title, contains('صلاة الفجر المباركة'));
      expect(arWithLead.body, contains('متبقي 15 دقيقة'));
      expect(arWithLead.body, isNot(contains('اضغط إيقاف أو غفوة')));

      final enWithLead = PrayerNotificationContentBuilder.buildFajrAlarmNotification(
        languageCode: 'en',
        leadTimeMinutes: 20,
        isCalculated: true,
      );
      expect(enWithLead.title, contains('Blessed Fajr Alarm'));
      expect(enWithLead.body, contains('20 minutes remaining'));
    });
  });

  group('AdhanAudioState model', () {
    test('default state has built-in audio enabled for all 5 prayers with makkah default', () {
      const state = AdhanAudioState();
      expect(state.enabled, isTrue);
      expect(state.hasCustomAudio, isTrue);
      expect(state.selectedVoice, 'makkah');
      expect(state.isPrayerAudioEnabled('fajr'), isTrue);
      expect(state.isPrayerAudioEnabled('dhuhr'), isTrue);
      expect(state.isPrayerAudioEnabled('asr'), isTrue);
      expect(state.isPrayerAudioEnabled('maghrib'), isTrue);
      expect(state.isPrayerAudioEnabled('isha'), isTrue);
    });

    test('isPrayerAudioEnabled respects master enabled switch', () {
      const state = AdhanAudioState(enabled: false);
      expect(state.isPrayerAudioEnabled('fajr'), isFalse);
      expect(state.isPrayerAudioEnabled('dhuhr'), isFalse);
    });

    test('isPrayerAudioEnabled respects per-prayer toggle', () {
      const state = AdhanAudioState(
        enabled: true,
        prayerToggles: {
          'fajr': true,
          'dhuhr': false,
          'asr': true,
          'maghrib': false,
          'isha': true,
        },
      );
      expect(state.isPrayerAudioEnabled('fajr'), isTrue);
      expect(state.isPrayerAudioEnabled('dhuhr'), isFalse);
      expect(state.isPrayerAudioEnabled('asr'), isTrue);
      expect(state.isPrayerAudioEnabled('maghrib'), isFalse);
      expect(state.isPrayerAudioEnabled('isha'), isTrue);
    });

    test('copyWith updates fields correctly including selectedVoice', () {
      const state = AdhanAudioState();
      final updated = state.copyWith(
        enabled: false,
        selectedVoice: 'abdulbasit',
        prayerToggles: {'fajr': false},
      );
      expect(updated.enabled, isFalse);
      expect(updated.selectedVoice, 'abdulbasit');
      expect(updated.prayerToggles['fajr'], isFalse);
    });
  });

  group('AdhanAudioNotifier & RealAlarmBridge integration', () {
    late ProviderContainer container;
    late NoorDatabase db;
    final List<MethodCall> nativeCalls = [];

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      nativeCalls.clear();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('org.noor.noor/real_alarms'),
        (MethodCall call) async {
          nativeCalls.add(call);
          if (call.method == 'scheduleAlarm') {
            return 'exact';
          }
          if (call.method == 'getUserAdhanAudioInfo') {
            return {
              'exists': true,
              'hasCustomAudio': false,
              'isBuiltIn': true,
              'fileName': 'أذان المسجد الحرام (مكة المكرمة)',
              'voiceKey': 'makkah',
            };
          }
          if (call.method == 'setAdhanVoice') {
            return true;
          }
          if (call.method == 'getAdhanVoice') {
            return 'makkah';
          }
          return null;
        },
      );

      db = NoorDatabase.forTesting(NativeDatabase.memory());
      container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          settingsRepositoryProvider
              .overrideWithValue(FakeSettingsRepository(db)),
          notificationServiceProvider
              .overrideWithValue(TestNotificationService()),
          userLocationProvider.overrideWith(
            (ref) => FakeUserLocationNotifier(),
          ),
        ],
      );
    });

    tearDown(() async {
      container.dispose();
      await db.close();
    });

    test('selectVoice updates state and calls native bridge', () async {
      final notifier = container.read(adhanAudioProvider.notifier);
      await notifier.selectVoice('abdulbasit');

      final state = container.read(adhanAudioProvider);
      expect(state.selectedVoice, 'abdulbasit');

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('adhan_voice'), 'abdulbasit');

      expect(
        nativeCalls.any((c) {
          final args = c.arguments;
          return c.method == 'setAdhanVoice' &&
              args is Map &&
              args['voice'] == 'abdulbasit';
        }),
        isTrue,
      );
    });

    test('togglePrayer updates toggle and persists to SharedPreferences',
        () async {
      final notifier = container.read(adhanAudioProvider.notifier);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await notifier.togglePrayer('fajr');

      final state = container.read(adhanAudioProvider);
      expect(state.isPrayerAudioEnabled('fajr'), isFalse);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('adhan_prayer_fajr'), isFalse);
    });

    test('setEnabled and toggleEnabled update state and persist', () async {
      final notifier = container.read(adhanAudioProvider.notifier);
      await notifier.setEnabled(false);

      var state = container.read(adhanAudioProvider);
      expect(state.enabled, isFalse);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('adhan_audio_enabled'), isFalse);

      await notifier.toggleEnabled();
      state = container.read(adhanAudioProvider);
      expect(state.enabled, isTrue);
    });

    test('testPlayback triggers native adhan playback', () async {
      final notifier = container.read(adhanAudioProvider.notifier);
      await notifier.testPlayback();

      expect(nativeCalls.any((c) => c.method == 'testAdhanPlayback'), isTrue);
    });
  });

  group('AdhanAudioCard Widget Tests', () {
    late NoorDatabase db;

    setUp(() {
      SharedPreferences.setMockInitialValues({
        'adhan_audio_enabled': true,
        'adhan_voice': 'makkah',
      });

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('org.noor.noor/real_alarms'),
        (MethodCall call) async {
          if (call.method == 'getUserAdhanAudioInfo') {
            return {
              'exists': true,
              'hasCustomAudio': false,
              'isBuiltIn': true,
              'voiceKey': 'makkah',
            };
          }
          if (call.method == 'setAdhanVoice') return true;
          return null;
        },
      );

      db = NoorDatabase.forTesting(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
    });

    Widget buildCard() {
      return ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          settingsRepositoryProvider
              .overrideWithValue(FakeSettingsRepository(db)),
          notificationServiceProvider
              .overrideWithValue(TestNotificationService()),
          userLocationProvider.overrideWith(
            (ref) => FakeUserLocationNotifier(),
          ),
        ],
        child: const MaterialApp(
          locale: Locale('ar'),
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: AdhanAudioCard(),
            ),
          ),
        ),
      );
    }

    testWidgets('renders card with master switch, voice options, and toggles',
        (tester) async {
      await tester.pumpWidget(buildCard());
      await tester.pumpAndSettle();

      expect(find.text('صوت الأذان لمواقيت الصلاة'), findsOneWidget);
      expect(find.byKey(const Key('adhan_audio_switch')), findsOneWidget);
      expect(find.byKey(const Key('adhan_voice_option_makkah')), findsOneWidget);
      expect(find.byKey(const Key('adhan_voice_option_abdulbasit')), findsOneWidget);
      expect(find.byKey(const Key('adhan_voice_option_alafasy')), findsOneWidget);
      expect(find.byKey(const Key('adhan_voice_option_refaat')), findsOneWidget);
      expect(find.byKey(const Key('adhan_prayer_toggle_fajr')), findsOneWidget);
      expect(find.byKey(const Key('test_adhan_playback_button')), findsOneWidget);
    });

    testWidgets('tapping voice option selects new voice', (tester) async {
      await tester.pumpWidget(buildCard());
      await tester.pumpAndSettle();

      final abdulbasitOption = find.byKey(const Key('adhan_voice_option_abdulbasit'));
      await tester.tap(abdulbasitOption);
      await tester.pumpAndSettle();

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('adhan_voice'), 'abdulbasit');
    });

    testWidgets('master switch toggles adhan audio enabled state', (tester) async {
      await tester.pumpWidget(buildCard());
      await tester.pumpAndSettle();

      final switchFinder = find.byKey(const Key('adhan_audio_switch'));
      expect(switchFinder, findsOneWidget);

      await tester.tap(switchFinder);
      await tester.pumpAndSettle();

      final updatedSwitch = tester.widget<Switch>(switchFinder);
      expect(updatedSwitch.value, isFalse);

      expect(find.byKey(const Key('adhan_prayer_toggle_fajr')), findsNothing);
      expect(find.byKey(const Key('test_adhan_playback_button')), findsNothing);
    });
  });
}
