import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/localization/generated/app_localizations.dart';
import 'package:noor/core/providers/database_providers.dart';
import 'package:noor/core/providers/location_provider.dart';
import 'package:noor/data/database/drift/noor_database.dart';
import 'package:noor/data/repositories/mosque_profile_repository.dart';
import 'package:noor/data/repositories/qada_repository.dart';
import 'package:noor/data/repositories/saved_places_repository.dart';
import 'package:noor/features/prayer/presentation/screens/monthly_prayer_timetable_screen.dart';
import 'package:noor/features/prayer/presentation/screens/mosque_profile_screen.dart';
import 'package:noor/features/prayer/presentation/screens/qada_tracker_screen.dart';
import 'package:noor/features/prayer/presentation/screens/travel_hub_screen.dart';
import 'package:noor/features/prayer/presentation/widgets/astronomical_times_card.dart';
import 'package:noor/features/prayer/presentation/widgets/calculation_settings_sheet.dart';
import 'package:noor/features/prayer/presentation/widgets/saved_places_sheet.dart';
import 'package:noor/services/location/location_service.dart';
import 'package:noor/services/prayer/prayer_time_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late NoorDatabase db;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = NoorDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Widget buildTestableWidget(
    Widget child, {
    List<Override> overrides = const [],
    Locale locale = const Locale('ar'),
  }) {
    return ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        ...overrides,
      ],
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    );
  }

  group('Prayer Extended Features & Astronomical Calculations', () {
    test('PrayerSchedule calculates Duha, Islamic Midnight, and Last Third of Night correctly', () {
      final service = PrayerTimeService();
      // Cairo coordinates
      final schedule = service.calculateSchedule(
        latitude: 30.0444,
        longitude: 31.2357,
        timezoneId: 'Africa/Cairo',
        date: DateTime(2026, 10, 16, 12, 0),
        calculationMethod: 'egyptian',
        madhhab: 'shafi',
      );

      expect(schedule.isLocationConfigured, isTrue);
      expect(schedule.duhaStart.isAfter(schedule.sunrise), isTrue);
      expect(schedule.duhaEnd.isBefore(schedule.dhuhr), isTrue);
      expect(schedule.islamicMidnight.isAfter(schedule.maghrib), isTrue);
      expect(schedule.lastThirdStart.isAfter(schedule.islamicMidnight), isTrue);
      expect(schedule.lastThirdEnd.isAfter(schedule.lastThirdStart), isTrue);
    });

    testWidgets('AstronomicalTimesCard expands and renders Duha and Night times', (tester) async {
      final service = PrayerTimeService();
      final schedule = service.calculateSchedule(
        latitude: 30.0444,
        longitude: 31.2357,
        timezoneId: 'Africa/Cairo',
        date: DateTime(2026, 10, 16, 12, 0),
      );

      await tester.pumpWidget(
        buildTestableWidget(
          Scaffold(
            body: AstronomicalTimesCard(schedule: schedule),
          ),
        ),
      );

      expect(find.byType(AstronomicalTimesCard), findsOneWidget);
      // Tap to expand
      await tester.tap(find.byType(InkWell).first);
      await tester.pumpAndSettle();

      // Check expanded rows
      expect(find.textContaining('صلاة الضحى'), findsOneWidget);
      expect(find.textContaining('منتصف الليل الشرعي'), findsOneWidget);
      expect(find.textContaining('الثلث الأخير من الليل'), findsOneWidget);
    });

    testWidgets('MonthlyPrayerTimetableScreen renders table with configured location', (tester) async {
      await tester.pumpWidget(
        buildTestableWidget(
          const MonthlyPrayerTimetableScreen(),
          overrides: [
            userLocationProvider.overrideWith((ref) {
              final notifier = UserLocationNotifier(LocationService());
              notifier.setCustomCoordinates(
                latitude: 30.0444,
                longitude: 31.2357,
                cityName: 'Cairo',
                cityNameArabic: 'القاهرة',
                countryName: 'Egypt',
                countryNameArabic: 'مصر',
                timezoneId: 'Africa/Cairo',
              );
              return notifier;
            }),
          ],
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(MonthlyPrayerTimetableScreen), findsOneWidget);
      expect(find.textContaining('القاهرة'), findsWidgets);
      expect(find.byIcon(Icons.copy_all_outlined), findsOneWidget);
    });

    testWidgets('QadaTrackerScreen renders counts and supports increment and decrement', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        buildTestableWidget(
          const QadaTrackerScreen(),
          overrides: [
            qadaRepositoryProvider.overrideWithValue(QadaRepository(db)),
          ],
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(QadaTrackerScreen), findsOneWidget);
      expect(find.text('الفجر'), findsOneWidget);
      expect(find.text('الظهر'), findsOneWidget);
      expect(find.text('العصر'), findsOneWidget);
      expect(find.text('المغرب'), findsOneWidget);
      expect(find.text('العشاء'), findsOneWidget);

      // Increment Fajr (+1)
      final addButtons = find.byIcon(Icons.add);
      await tester.tap(addButtons.first);
      await tester.pumpAndSettle();

      expect(find.text('1'), findsWidgets);

      // Decrement Fajr (-1)
      final removeButtons = find.byIcon(Icons.remove);
      await tester.tap(removeButtons.first);
      await tester.pumpAndSettle();

      expect(find.text('0'), findsWidgets);
    });

    testWidgets('TravelHubScreen renders travel Duas with authentic references', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        buildTestableWidget(
          const TravelHubScreen(),
          overrides: [
            userLocationProvider.overrideWith((ref) {
              final notifier = UserLocationNotifier(LocationService());
              notifier.setCustomCoordinates(
                latitude: 24.4672,
                longitude: 39.6111,
                cityName: 'Madinah',
                cityNameArabic: 'المدينة المنورة',
                countryName: 'Saudi Arabia',
                countryNameArabic: 'المملكة العربية السعودية',
                timezoneId: 'Asia/Riyadh',
              );
              return notifier;
            }),
          ],
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(TravelHubScreen), findsOneWidget);
      expect(find.textContaining('دعاء ركوب وسيلة السفر'), findsOneWidget);
      expect(find.textContaining('صحيح مسلم'), findsWidgets);
      expect(find.textContaining('قصر الصلاة'), findsOneWidget);
    });

    testWidgets('CalculationSettingsSheet renders methods and madhhab options', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        buildTestableWidget(
          const Scaffold(
            body: CalculationSettingsSheet(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(CalculationSettingsSheet), findsOneWidget);
      expect(find.textContaining('الهيئة المصرية العامة للمساحة'), findsOneWidget);
      expect(find.textContaining('جامعة أم القرى'), findsOneWidget);
      expect(find.textContaining('الحنفي'), findsWidgets);
    });

    testWidgets('SavedPlacesSheet renders saved places and quick switch', (tester) async {
      await tester.pumpWidget(
        buildTestableWidget(
          const Scaffold(
            body: SavedPlacesSheet(),
          ),
          overrides: [
            savedPlacesRepositoryProvider.overrideWithValue(SavedPlacesRepository(db)),
          ],
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(SavedPlacesSheet), findsOneWidget);
      expect(find.textContaining('مكة المكرمة'), findsWidgets);
      expect(find.textContaining('المدينة المنورة'), findsWidgets);
    });

    testWidgets('MosqueProfileScreen renders and supports adding mosque profile', (tester) async {
      await tester.pumpWidget(
        buildTestableWidget(
          const MosqueProfileScreen(),
          overrides: [
            mosqueProfileRepositoryProvider.overrideWithValue(MosqueProfileRepository(db)),
          ],
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(MosqueProfileScreen), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsOneWidget);
    });
  });
}
