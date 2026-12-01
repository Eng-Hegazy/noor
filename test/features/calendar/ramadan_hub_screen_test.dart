import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/localization/generated/app_localizations.dart';
import 'package:noor/core/providers/database_providers.dart';
import 'package:noor/core/providers/location_provider.dart';
import 'package:noor/data/database/drift/noor_database.dart';
import 'package:noor/data/repositories/fasting_repository.dart';
import 'package:noor/features/calendar/presentation/screens/ramadan_hub_screen.dart';
import 'package:noor/services/location/location_service.dart';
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
        userLocationProvider.overrideWith((ref) {
          final notifier = UserLocationNotifier(LocationService());
          notifier.setCustomCoordinates(
            latitude: 21.4225,
            longitude: 39.8262,
            cityName: 'Makkah',
            cityNameArabic: 'مكة المكرمة',
            countryName: 'Saudi Arabia',
            countryNameArabic: 'المملكة العربية السعودية',
            timezoneId: 'Asia/Riyadh',
          );
          return notifier;
        }),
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

  testWidgets('RamadanHubScreen renders countdown card and authentic Duas', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(buildTestableWidget(const RamadanHubScreen()));
    await tester.pumpAndSettle();

    // Verify Title
    expect(find.text('رمضان ومتابعة الصيام'), findsOneWidget);

    // Verify Fasting status / countdown card elements
    expect(find.text('تسجيل صيام اليوم'), findsOneWidget);
    expect(find.text('اضغط لتسجيل صيام اليوم'), findsOneWidget);

    // Verify Authentic Duas
    expect(find.text('أدعية الإفطار والسحور المأثورة'), findsOneWidget);
    expect(find.text('دعاء الإفطار (الأصح ثبوتاً)'), findsOneWidget);
    expect(
      find.text('ذَهَبَ الظَّمَأُ وَابْتَلَّتِ العُرُوقُ، وَثَبَتَ الأَجْرُ إِنْ شَاءَ اللهُ'),
      findsOneWidget,
    );

    // Verify Taraweeh Tracker
    expect(find.text('عداد صلاة التراويح والقيام'), findsOneWidget);
    expect(find.text('+٢ ركعتين'), findsOneWidget);
  });

  testWidgets('RamadanHubScreen updates Taraweeh rakaat counter and Witr toggle', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(buildTestableWidget(const RamadanHubScreen()));
    await tester.pumpAndSettle();

    // Initially 0 rakaat
    expect(find.text('0'), findsOneWidget);

    // Tap +2 Rakaat
    await tester.tap(find.text('+٢ ركعتين'));
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);

    // Tap +2 Rakaat again -> 4
    await tester.tap(find.text('+٢ ركعتين'));
    await tester.pumpAndSettle();
    expect(find.text('4'), findsOneWidget);

    // Tap -2 Rakaat -> 2
    await tester.tap(find.text('-٢ ركعتين'));
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);

    // Toggle Witr checkbox
    final witrTile = find.text('تمت صلاة الشفع والوتر بحمد الله');
    expect(witrTile, findsOneWidget);
    await tester.tap(witrTile);
    await tester.pumpAndSettle();
  });

  testWidgets('RamadanHubScreen toggles today fast log and renders fast type chips', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final fastingRepo = FastingRepository(db);

    await tester.pumpWidget(
      buildTestableWidget(
        const RamadanHubScreen(),
        overrides: [
          fastingRepositoryProvider.overrideWithValue(fastingRepo),
        ],
      ),
    );
    await tester.pumpAndSettle();

    // Tap log today as fasted
    await tester.tap(find.text('اضغط لتسجيل صيام اليوم'));
    await tester.pumpAndSettle();

    // Now it should show "صائم اليوم بإذن الله"
    expect(find.text('صائم اليوم بإذن الله'), findsOneWidget);
    expect(find.text('فرض رمضان المبارك'), findsWidgets);
  });
}
