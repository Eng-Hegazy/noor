import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/localization/generated/app_localizations.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/features/home/presentation/screens/home_screen.dart';
import 'package:noor/features/home/presentation/widgets/continue_reading_card.dart';
import 'package:noor/features/home/presentation/widgets/daily_sunnah_card.dart';
import 'package:noor/features/home/presentation/widgets/prayer_timeline_card.dart';

import 'package:noor/core/providers/location_provider.dart';
import 'package:noor/services/location/city_database.dart';

Widget _buildHomeTestApp({Locale locale = const Locale('en')}) {
  return ProviderScope(
    overrides: [
      userLocationProvider.overrideWith(
        (ref) => UserLocationNotifier(ref.watch(locationServiceProvider))
          ..setManualCity(CityDatabase.cities.first),
      ),
    ],
    child: MaterialApp(
      locale: locale,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: const HomeScreen(),
    ),
  );
}

void main() {
  group('HomeScreen', () {
    testWidgets('renders all 4 vertical card hierarchy sections in English', (tester) async {
      await tester.pumpWidget(_buildHomeTestApp());
      await tester.pumpAndSettle();

      // 1. Header greeting
      expect(find.text('Peace be upon you'), findsOneWidget);

      // 2. Prayer Timeline Card
      expect(find.byType(PrayerTimelineCard), findsOneWidget);
      expect(find.text('Prayer'), findsOneWidget);
      expect(find.text('Fajr'), findsOneWidget);
      expect(find.text('Dhuhr'), findsOneWidget);
      expect(find.text('Asr'), findsOneWidget);
      expect(find.text('Maghrib'), findsOneWidget);
      expect(find.text('Isha'), findsOneWidget);

      // 3. Continue Reading Card
      expect(find.byType(ContinueReadingCard), findsOneWidget);
      expect(find.text('Last Read'), findsOneWidget);
      expect(find.text('Continue Reading'), findsOneWidget);
      expect(find.text('Surah Al-Fatihah'), findsOneWidget);

      // 4. Daily Sunnah Reflection Card
      expect(find.byType(DailySunnahCard), findsOneWidget);
      expect(find.text('Daily Sunnah'), findsOneWidget);
      expect(find.text('Smiling in the face of your brother is an act of charity.'), findsOneWidget);
      expect(find.text('Jami` at-Tirmidhi 1956 (Sahih)'), findsOneWidget);

      // 5. Settings action in NoorAppBar
      expect(find.byIcon(Icons.settings_outlined), findsOneWidget);
    });

    testWidgets('renders correctly in Arabic locale', (tester) async {
      await tester.pumpWidget(_buildHomeTestApp(locale: const Locale('ar')));
      await tester.pumpAndSettle();

      // 1. Header greeting in Arabic
      expect(find.text('السلام عليكم ورحمة الله'), findsOneWidget);

      // 2. Prayer Timeline in Arabic
      expect(find.text('الصلاة'), findsOneWidget);
      expect(find.text('الفجر'), findsOneWidget);
      expect(find.text('الظهر'), findsOneWidget);
      expect(find.text('العصر'), findsOneWidget);
      expect(find.text('المغرب'), findsOneWidget);
      expect(find.text('العشاء'), findsOneWidget);

      // 3. Continue Reading in Arabic
      expect(find.text('آخر موضع للقراءة'), findsOneWidget);
      expect(find.text('متابعة القراءة'), findsOneWidget);
      expect(find.text('سورة الفاتحة'), findsOneWidget);

      // 4. Daily Sunnah in Arabic
      expect(find.text('سُنّة اليوم'), findsOneWidget);
      expect(find.text('تَبَسُّمُكَ فِي وَجْهِ أَخِيكَ لَكَ صَدَقَةٌ'), findsOneWidget);
    });

    testWidgets('allows toggling reflection state without gamification', (tester) async {
      await tester.pumpWidget(_buildHomeTestApp());
      await tester.pumpAndSettle();

      final toggle = find.text('Reflect / Done Today');
      expect(toggle, findsOneWidget);

      await tester.tap(toggle);
      await tester.pumpAndSettle();

      expect(find.text('Reflected'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);

      // Untoggle
      await tester.tap(find.text('Reflected'));
      await tester.pumpAndSettle();

      expect(find.text('Reflect / Done Today'), findsOneWidget);
    });
  });
}
