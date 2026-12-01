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
import 'package:noor/data/repositories/daily_sunnah_repository.dart';
import 'package:noor/services/location/city_database.dart';

class _FixedDailySunnahRepository extends DailySunnahRepository {
  @override
  DailySunnahItem getDailySunnah([DateTime? date]) {
    return DailySunnahRepository.verifiedCollection.first;
  }
}

Widget _buildHomeTestApp({Locale locale = const Locale('en')}) {
  return ProviderScope(
    overrides: [
      userLocationProvider.overrideWith(
        (ref) => UserLocationNotifier(ref.watch(locationServiceProvider))
          ..setManualCity(CityDatabase.cities.first),
      ),
      dailySunnahRepositoryProvider.overrideWithValue(
        _FixedDailySunnahRepository(),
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
      expect(find.text('Next Prayer'), findsOneWidget);
      expect(find.text('Fajr'), findsWidgets);
      expect(find.text('Dhuhr'), findsWidgets);
      expect(find.text('Asr'), findsWidgets);
      expect(find.text('Maghrib'), findsWidgets);
      expect(find.text('Isha'), findsWidgets);

      // 3. Continue Reading Card
      expect(find.byType(ContinueReadingCard), findsOneWidget);
      expect(find.text('Surah Al-Fatihah'), findsOneWidget);

      // 4. Daily Sunnah Reflection Card
      expect(find.byType(DailySunnahCard), findsOneWidget);
      expect(find.text('Daily Sunnah'), findsOneWidget);
      expect(find.text('Do not belittle any good deed, even if it be meeting your brother with a cheerful face.'), findsOneWidget);
      expect(find.text('Sahih Muslim 2626'), findsOneWidget);

      // 5. Settings action in NoorAppBar
      expect(find.byIcon(Icons.settings_outlined), findsOneWidget);
    });

    testWidgets('renders correctly in Arabic locale', (tester) async {
      await tester.pumpWidget(_buildHomeTestApp(locale: const Locale('ar')));
      await tester.pumpAndSettle();

      // 1. Header greeting in Arabic
      expect(find.text('السلام عليكم ورحمة الله'), findsOneWidget);

      // 2. Prayer Timeline in Arabic
      expect(find.text('الصلاة القادمة'), findsOneWidget);
      expect(find.text('الفجر'), findsWidgets);
      expect(find.text('الظهر'), findsWidgets);
      expect(find.text('العصر'), findsWidgets);
      expect(find.text('المغرب'), findsWidgets);
      expect(find.text('العشاء'), findsWidgets);

      // 3. Continue Reading in Arabic
      expect(find.text('سورة الفاتحة'), findsOneWidget);

      // 4. Daily Sunnah in Arabic
      expect(find.text('سُنّة اليوم'), findsOneWidget);
      expect(find.text('لا تَحْقِرَنَّ مِنَ الْمَعْرُوفِ شَيْئًا، وَلَوْ أَنْ تَلْقَى أَخَاكَ بِوَجْهٍ طَلْقٍ'), findsOneWidget);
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
