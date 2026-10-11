import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/localization/generated/app_localizations.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/features/adhkar/presentation/screens/adhkar_home_screen.dart';
import 'package:noor/features/calendar/presentation/screens/calendar_home_screen.dart';
import 'package:noor/features/hadith/presentation/screens/hadith_home_screen.dart';
import 'package:noor/features/tasbeeh/presentation/screens/tasbeeh_home_screen.dart';

Widget _buildTestApp(Widget home) {
  return ProviderScope(
    child: MaterialApp(
      theme: AppTheme.light(),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ),
  );
}

void main() {
  group('Remembrance Feature Suite', () {
    testWidgets('AdhkarHomeScreen renders categories and increments dhikr counter', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_buildTestApp(const AdhkarHomeScreen()));
      await tester.pumpAndSettle();

      // Quick links
      expect(find.text('Tasbeeh'), findsOneWidget);
      expect(find.text('Hadith'), findsOneWidget);
      expect(find.text('Calendar'), findsOneWidget);

      // Morning & Post-Prayer sections
      expect(find.text('Morning Adhkar'), findsOneWidget);
      expect(find.text('After Prayer Adhkar'), findsOneWidget);

      // Increment counter
      final counter = find.text('0 / 1').first;
      expect(counter, findsOneWidget);

      await tester.tap(counter);
      await tester.pumpAndSettle();

      expect(find.text('1 / 1'), findsOneWidget);
    });

    testWidgets('AdhkarHomeScreen category filtering updates visible sections dynamically', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_buildTestApp(const AdhkarHomeScreen()));
      await tester.pumpAndSettle();

      // Initially All is selected: both Morning and After Prayer headers are present
      expect(find.text('Morning Adhkar'), findsOneWidget);
      expect(find.text('After Prayer Adhkar'), findsOneWidget);

      // Select 'Morning' filter
      await tester.tap(find.widgetWithText(ChoiceChip, 'Morning'));
      await tester.pumpAndSettle();

      expect(find.text('Morning Adhkar'), findsOneWidget);
      expect(find.text('After Prayer Adhkar'), findsNothing);
      expect(find.text('Evening Adhkar'), findsNothing);

      // Select 'After Prayer' filter
      await tester.tap(find.widgetWithText(ChoiceChip, 'After Prayer'));
      await tester.pumpAndSettle();

      expect(find.text('Morning Adhkar'), findsNothing);
      expect(find.text('After Prayer Adhkar'), findsOneWidget);
      expect(find.text('Evening Adhkar'), findsNothing);

      // Switch back to 'All Adhkar'
      await tester.tap(find.widgetWithText(ChoiceChip, 'All Adhkar'));
      await tester.pumpAndSettle();

      expect(find.text('Morning Adhkar'), findsOneWidget);
      expect(find.text('After Prayer Adhkar'), findsOneWidget);
    });

    testWidgets('TasbeehHomeScreen increments count and changes presets', (tester) async {
      await tester.pumpWidget(_buildTestApp(const TasbeehHomeScreen()));
      await tester.pumpAndSettle();

      expect(find.text('0'), findsOneWidget);
      expect(find.text('SubhanAllah'), findsOneWidget);

      // Tap to increment
      await tester.tap(find.text('0'));
      await tester.pumpAndSettle();

      expect(find.text('1'), findsOneWidget);

      // Switch preset to Alhamdulillah
      await tester.tap(find.text('Alhamdulillah'));
      await tester.pumpAndSettle();

      expect(find.text('0'), findsOneWidget);
      expect(find.textContaining('Alhamdulillah • Target: 33'), findsOneWidget);
    });

    testWidgets('HadithHomeScreen renders 40 Hadith items with attribution', (tester) async {
      await tester.pumpWidget(_buildTestApp(const HadithHomeScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Hadith 1'), findsOneWidget);
      expect(find.text('Actions are by intentions'), findsOneWidget);
      expect(find.text('Sahih al-Bukhari 1, Sahih Muslim 1907'), findsOneWidget);
    });

    testWidgets('CalendarHomeScreen renders offline Hijri date and sacred occasions', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_buildTestApp(const CalendarHomeScreen()));
      await tester.pumpAndSettle();

      expect(find.textContaining('AH'), findsOneWidget);
      expect(find.text('Day of Ashura'), findsOneWidget);
      expect(find.text('Eid al-Fitr'), findsOneWidget);
      expect(find.text('Day of Arafah (Fasting for non-pilgrims)'), findsOneWidget);
    });
  });
}
