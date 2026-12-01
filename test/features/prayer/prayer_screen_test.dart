import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/localization/generated/app_localizations.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/features/prayer/presentation/screens/prayer_home_screen.dart';
import 'package:noor/features/qibla/presentation/widgets/qibla_compass.dart';

import 'package:noor/core/providers/location_provider.dart';
import 'package:noor/services/location/city_database.dart';

Widget _buildPrayerTestApp({Widget? home}) {
  return ProviderScope(
    overrides: [
      userLocationProvider.overrideWith(
        (ref) => UserLocationNotifier(ref.watch(locationServiceProvider))
          ..setManualCity(CityDatabase.cities.first),
      ),
    ],
    child: MaterialApp(
      theme: AppTheme.light(),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: home ?? const PrayerHomeScreen(),
    ),
  );
}

void main() {
  group('PrayerHomeScreen', () {
    testWidgets('renders daily prayer timetable and next prayer banner', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_buildPrayerTestApp());
      await tester.pumpAndSettle();

      // Timetable prayers (any prayer may also appear in the next-prayer banner depending on time of day)
      expect(find.text('Fajr'), findsWidgets);
      expect(find.text('Sunrise'), findsWidgets);
      expect(find.text('Dhuhr'), findsWidgets);
      expect(find.text('Asr'), findsWidgets);
      expect(find.text('Maghrib'), findsWidgets);
      expect(find.text('Isha'), findsWidgets);

      // Next prayer focus card
      expect(find.textContaining('Next:'), findsOneWidget);

      // Notification toggle icons
      expect(find.byIcon(Icons.notifications_active_outlined), findsWidgets);
    });

    testWidgets('switches to Qibla compass tab', (tester) async {
      await tester.pumpWidget(_buildPrayerTestApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Qibla'));
      await tester.pumpAndSettle();

      expect(find.byType(QiblaCompass), findsOneWidget);
      expect(find.textContaining('KAABA'), findsOneWidget);
    });

    testWidgets('allows toggling prayer reminder notification state', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_buildPrayerTestApp());
      await tester.pumpAndSettle();

      final firstReminder = find.byIcon(Icons.notifications_active_outlined).first;
      await tester.ensureVisible(firstReminder);
      await tester.pumpAndSettle();
      await tester.tap(firstReminder);
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.notifications_off_outlined), findsOneWidget);
    });
  });
}
