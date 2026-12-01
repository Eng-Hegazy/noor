import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/localization/generated/app_localizations.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/features/settings/presentation/screens/settings_home_screen.dart';

Widget _buildSettingsTestApp({Locale locale = const Locale('en')}) {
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
      home: const SettingsHomeScreen(),
    ),
  );
}

void main() {
  group('SettingsHomeScreen', () {
    testWidgets('renders all settings sections, licensing, and privacy pledge', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_buildSettingsTestApp());
      await tester.pumpAndSettle();

      // Title
      expect(find.text('Settings'), findsOneWidget);

      // Language & Theme segments
      expect(find.text('Language / اللغة'), findsOneWidget);
      expect(find.text('English'), findsWidgets);
      expect(find.text('العربية'), findsWidgets);
      expect(find.text('Appearance'), findsOneWidget);

      // Calculation method & Madhhab
      expect(find.text('Calculation method'), findsOneWidget);
      expect(find.text('Madhhab'), findsOneWidget);

      // Licensing notices
      expect(find.text('Content & Licensing'), findsOneWidget);
      expect(find.text('Tanzil Project (CC BY 3.0)'), findsOneWidget);
      expect(find.textContaining('tanzil.net'), findsOneWidget);
      expect(find.text('Amiri Quran Typeface (SIL OFL 1.1)'), findsOneWidget);
      expect(find.textContaining('SIL Open Font License 1.1'), findsOneWidget);

      // Sadaqah Jariyah & zero ads/tracking pledge
      await tester.scrollUntilVisible(
        find.text('Sadaqah Jariyah (صدقة جارية)'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Sadaqah Jariyah (صدقة جارية)'), findsOneWidget);
      expect(find.textContaining('zero ads, zero tracking, zero telemetries'), findsOneWidget);
    });

    testWidgets('opens calculation method selection dialog', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_buildSettingsTestApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Calculation method'));
      await tester.pumpAndSettle();

      expect(find.text('Egyptian General Authority of Survey'), findsOneWidget);
      expect(find.text('Muslim World League'), findsOneWidget);
    });
  });
}
