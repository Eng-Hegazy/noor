import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/localization/generated/app_localizations.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/features/calendar/presentation/screens/calendar_home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _buildCalendarApp({
  Locale locale = const Locale('ar'),
}) {
  return ProviderScope(
    child: MaterialApp(
      locale: locale,
      theme: AppTheme.light(),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: const CalendarHomeScreen(),
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('CalendarHomeScreen - Interactive Monthly Hijri Grid (WP-4.2)', () {
    testWidgets('renders monthly grid with weekdays and day cells', (tester) async {
      await tester.pumpWidget(_buildCalendarApp(locale: const Locale('ar')));
      await tester.pumpAndSettle();

      // Check header weekdays in Arabic
      expect(find.text('السبت'), findsOneWidget);
      expect(find.text('الجمعة'), findsOneWidget);

      // Check that day 1 and day 15 are visible
      expect(find.text('1'), findsWidgets);
      expect(find.text('15'), findsWidgets);

      // Check crescent adjustment section
      expect(find.text('رؤية الهلال:'), findsOneWidget);
      expect(find.text('0'), findsWidgets);
      expect(find.text('+1'), findsWidgets);
      expect(find.text('-1'), findsWidgets);
    });

    testWidgets('adjusting crescent sighting updates adjustment state', (tester) async {
      await tester.pumpWidget(_buildCalendarApp(locale: const Locale('ar')));
      await tester.pumpAndSettle();

      // Tap on +1 chip
      final plusOneFinder = find.widgetWithText(Container, '+1');
      expect(plusOneFinder, findsOneWidget);

      await tester.tap(plusOneFinder);
      await tester.pumpAndSettle();

      // Verify that +1 day text appears in the crescent description
      expect(find.text('+1 يوم'), findsOneWidget);
    });

    testWidgets('navigates to next and previous months', (tester) async {
      await tester.pumpWidget(_buildCalendarApp(locale: const Locale('en')));
      await tester.pumpAndSettle();

      // In English: Sat, Fri
      expect(find.text('Sat'), findsOneWidget);
      expect(find.text('Fri'), findsOneWidget);

      // Next month button
      final semanticsNext = find.bySemanticsLabel('Next month');
      expect(semanticsNext, findsOneWidget);

      await tester.tap(semanticsNext);
      await tester.pumpAndSettle();

      // Today button should now be visible to return
      expect(find.text('Today'), findsOneWidget);

      await tester.tap(find.text('Today'));
      await tester.pumpAndSettle();
    });

    testWidgets('tapping a day selects it and updates the detail card', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(_buildCalendarApp(locale: const Locale('ar')));
      await tester.pumpAndSettle();

      // Tap on day 15 (which is one of the White Days)
      final day15Finder = find.byKey(const Key('hijri_day_15'));
      expect(day15Finder, findsOneWidget);

      await tester.tap(day15Finder);
      await tester.pumpAndSettle();

      // Detail card should display White Day badge and Fasting Hub shortcut
      expect(find.text('الأيام البيض (صيام مسنون)'), findsOneWidget);
      expect(find.text('فتح مركز الصيام ورمضان'), findsOneWidget);
    });

    testWidgets('renders Fasting & Ramadan Hub shortcut in top AppBar actions', (tester) async {
      await tester.pumpWidget(_buildCalendarApp(locale: const Locale('ar')));
      await tester.pumpAndSettle();

      final ramadanActionFinder = find.bySemanticsLabel('مركز الصيام ورمضان');
      expect(ramadanActionFinder, findsOneWidget);
    });
  });
}
