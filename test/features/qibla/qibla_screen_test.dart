import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/localization/generated/app_localizations.dart';
import 'package:noor/core/providers/location_provider.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/features/qibla/presentation/screens/qibla_home_screen.dart';
import 'package:noor/features/qibla/presentation/widgets/qibla_compass.dart';
import 'package:noor/services/location/city_database.dart';

Widget _buildQiblaTestApp({
  bool configured = true,
  Locale locale = const Locale('en'),
  double? customLat,
  double? customLng,
}) {
  return ProviderScope(
    overrides: [
      userLocationProvider.overrideWith(
        (ref) {
          final notifier = UserLocationNotifier(ref.watch(locationServiceProvider));
          if (configured) {
            notifier.setManualCity(CityDatabase.cities.first); // Cairo
          } else {
            notifier.clearLocation();
          }
          return notifier;
        },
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
      home: QiblaHomeScreen(
        latitude: customLat,
        longitude: customLng,
      ),
    ),
  );
}

void main() {
  group('QiblaHomeScreen', () {
    testWidgets('renders unconfigured location prompt when location is not set', (tester) async {
      await tester.pumpWidget(_buildQiblaTestApp(configured: false));
      await tester.pumpAndSettle();

      expect(find.text('Location Required for Qibla'), findsOneWidget);
      expect(find.text('Use GPS'), findsOneWidget);
      expect(find.text('Choose City'), findsOneWidget);
      expect(find.byType(QiblaCompass), findsNothing);
    });

    testWidgets('renders unconfigured prompt in Arabic locale', (tester) async {
      await tester.pumpWidget(_buildQiblaTestApp(configured: false, locale: const Locale('ar')));
      await tester.pumpAndSettle();

      expect(find.text('يلزم تحديد الموقع لحساب القبلة'), findsOneWidget);
      expect(find.text('تفعيل GPS'), findsOneWidget);
      expect(find.text('اختر مدينة'), findsOneWidget);
      expect(find.byType(QiblaCompass), findsNothing);
    });

    testWidgets('renders QiblaCompass and city banner when location is configured', (tester) async {
      await tester.pumpWidget(_buildQiblaTestApp(configured: true));
      await tester.pumpAndSettle();

      expect(find.byType(QiblaCompass), findsOneWidget);
      expect(find.text('Cairo'), findsOneWidget);
      expect(find.text('Change'), findsOneWidget);
    });

    testWidgets('renders QiblaCompass in Arabic when configured', (tester) async {
      await tester.pumpWidget(_buildQiblaTestApp(configured: true, locale: const Locale('ar')));
      await tester.pumpAndSettle();

      expect(find.byType(QiblaCompass), findsOneWidget);
      expect(find.text('القاهرة'), findsOneWidget);
      expect(find.text('تغيير'), findsOneWidget);
    });

    testWidgets('uses explicit custom coordinates if provided', (tester) async {
      await tester.pumpWidget(
        _buildQiblaTestApp(
          configured: false,
          customLat: 24.4672,
          customLng: 39.6111, // Madinah
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(QiblaCompass), findsOneWidget);
      expect(find.text('24.47°, 39.61°'), findsOneWidget);
    });
  });
}
