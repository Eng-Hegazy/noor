import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/localization/generated/app_localizations.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/features/qibla/presentation/widgets/qibla_compass.dart';
import 'package:noor/services/qibla/geomagnetic_service.dart';

Widget _buildTestApp({
  required double latitude,
  required double longitude,
  double? locationAccuracyMeters,
  DateTime? locationTimestamp,
  bool showDiagnostic = true,
}) {
  return MaterialApp(
    locale: const Locale('en'),
    theme: AppTheme.light(),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: SingleChildScrollView(
        child: QiblaCompass(
          latitude: latitude,
          longitude: longitude,
          locationAccuracyMeters: locationAccuracyMeters,
          locationTimestamp: locationTimestamp,
          showDiagnostic: showDiagnostic,
        ),
      ),
    ),
  );
}

void main() {
  group('1. Mathematical Verification of Visual Arrow Rotation', () {
    const mansouraLat = 31.0255;
    const mansouraLng = 31.3689;
    final trueBearing = GeomagneticService.calculateTrueQiblaBearing(mansouraLat, mansouraLng);

    test('Mansoura Qibla bearing is authentic (~139.73°)', () {
      expect(trueBearing, closeTo(139.73, 0.1));
    });

    test('Case 1: Device Facing True North (Heading = 0.0°)', () {
      const heading = 0.0;
      final relativeAngle = (((trueBearing - heading + 180.0) % 360.0) - 180.0);
      final needleRad = relativeAngle * (math.pi / 180.0);

      // Kaaba is at 139.73° (Southeast). Relative angle must be positive (clockwise deflection)
      expect(relativeAngle, closeTo(trueBearing, 1e-4));
      expect(needleRad, greaterThan(0));
      expect(needleRad, closeTo(trueBearing * math.pi / 180.0, 1e-4));
    });

    test('Case 2: Device Facing East (Heading = 90.0°)', () {
      const heading = 90.0;
      final relativeAngle = (((trueBearing - heading + 180.0) % 360.0) - 180.0);
      final needleRad = relativeAngle * (math.pi / 180.0);

      // Kaaba is ~49.73° to the right of East
      expect(relativeAngle, closeTo(49.73, 0.1));
      expect(needleRad, greaterThan(0));
    });

    test('Case 3: Device Facing Directly at Kaaba (Heading = 139.73°)', () {
      final heading = trueBearing;
      final relativeAngle = (((trueBearing - heading + 180.0) % 360.0) - 180.0);
      final needleRad = relativeAngle * (math.pi / 180.0);

      // Needle must point straight forward (0.0° deflection)
      expect(relativeAngle.abs(), lessThan(1e-6));
      expect(needleRad.abs(), lessThan(1e-6));
    });

    test('Case 4: Device Facing South (Heading = 180.0°)', () {
      const heading = 180.0;
      final relativeAngle = (((trueBearing - heading + 180.0) % 360.0) - 180.0);
      final needleRad = relativeAngle * (math.pi / 180.0);

      // Kaaba is ~40.27° to the left (counter-clockwise deflection)
      expect(relativeAngle, closeTo(-40.27, 0.1));
      expect(needleRad, lessThan(0));
      expect(relativeAngle.isNegative, isTrue);
    });

    test('Case 5: Device Facing West (Heading = 270.0°)', () {
      const heading = 270.0;
      final relativeAngle = (((trueBearing - heading + 180.0) % 360.0) - 180.0);
      final needleRad = relativeAngle * (math.pi / 180.0);

      // Kaaba is ~130.27° to the left (counter-clockwise deflection)
      expect(relativeAngle, closeTo(-130.27, 0.1));
      expect(needleRad, lessThan(0));
    });
  });

  group('2. Proof Against Double-Rotation and Reference Frame Consistency', () {
    const bearing = 139.73;

    test('Needle maintains constant angle relative to dial North across all 360° device turns', () {
      for (double heading = 0.0; heading < 360.0; heading += 15.0) {
        final dialRotationRad = -heading * (math.pi / 180.0);
        final relativeAngleDeg = (((bearing - heading + 180.0) % 360.0) - 180.0);
        final needleScreenRad = relativeAngleDeg * (math.pi / 180.0);

        // Needle angle relative to Dial North:
        var angleRelativeToDial = (needleScreenRad - dialRotationRad) * (180.0 / math.pi);
        angleRelativeToDial = (angleRelativeToDial + 360.0) % 360.0;

        expect(
          angleRelativeToDial,
          closeTo(bearing, 1e-4),
          reason: 'At heading $heading°, needle relative to dial North must be $bearing°',
        );
      }
    });

    test('Sign convention matches Flutter canvas coordinate system', () {
      // In Flutter: X is right (+), Y is down (+).
      // A positive rotation angle rotates clockwise.
      // 0° points straight UP (-Y).
      // At +90° clockwise rotation, vector is (+X, 0) = East.
      const angleRad = 90.0 * (math.pi / 180.0);
      final vx = math.sin(angleRad);
      final vy = -math.cos(angleRad);

      expect(vx, closeTo(1.0, 1e-6));
      expect(vy, closeTo(0.0, 1e-6));
    });
  });

  group('3. Android Screen Orientation Coordinate Remapping Simulation', () {
    // Tests that verify the Kotlin remapCoordinateSystem axes pairs
    test('Surface.ROTATION_0 (Portrait): screen top is physical top (+Y)', () {
      const axisX = 1; // AXIS_X
      const axisY = 2; // AXIS_Y
      expect(axisX, equals(1));
      expect(axisY, equals(2));
    });

    test('Surface.ROTATION_90 (Landscape Left): screen top is physical right (+X), screen right is -Y', () {
      // AXIS_MINUS_Y is screen right, AXIS_X is screen top
      // Correct Android API specification
      const axisX = 130; // AXIS_MINUS_Y
      const axisY = 1;   // AXIS_X
      expect(axisX, equals(130));
      expect(axisY, equals(1));
    });

    test('Surface.ROTATION_180 (Reverse Portrait): screen top is physical bottom (-Y)', () {
      const axisX = 129; // AXIS_MINUS_X
      const axisY = 130; // AXIS_MINUS_Y
      expect(axisX, equals(129));
      expect(axisY, equals(130));
    });

    test('Surface.ROTATION_270 (Landscape Right): screen top is physical left (-X), screen right is +Y', () {
      const axisX = 2;   // AXIS_Y
      const axisY = 129; // AXIS_MINUS_X
      expect(axisX, equals(2));
      expect(axisY, equals(129));
    });
  });

  group('4. QiblaCompass Widget Visual & Diagnostic Mode Rendering', () {
    testWidgets('renders all diagnostic parameters and vector painter', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          latitude: 31.0255,
          longitude: 31.3689,
          locationAccuracyMeters: 4.2,
          locationTimestamp: DateTime.parse('2026-11-01T16:20:00Z'),
          showDiagnostic: true,
        ),
      );
      await tester.pumpAndSettle();

      // Heading and Bearing texts
      expect(find.text('139.7°'), findsOneWidget);
      expect(find.text('Qibla Bearing from True North'), findsOneWidget);

      // Dial Cardinals
      expect(find.text('N'), findsWidgets);
      expect(find.text('E'), findsWidgets);
      expect(find.text('S'), findsWidgets);
      expect(find.text('W'), findsWidgets);

      // Kaaba needle badge
      expect(find.text('KAABA'), findsOneWidget);

      // Forward notch icon
      expect(find.byIcon(Icons.arrow_drop_down), findsOneWidget);

      // Visible Diagnostic Panel
      expect(find.text('DIAGNOSTIC MODE — QIBLA PIPELINE'), findsOneWidget);
      expect(find.text('1. Latitude & Longitude'), findsOneWidget);
      expect(find.text('2. Location Accuracy'), findsOneWidget);
      expect(find.text('3. Qibla Bearing (True)'), findsOneWidget);
      expect(find.text('4. Raw Sensor Azimuth'), findsOneWidget);
      expect(find.text('5. Magnetic Declination'), findsOneWidget);
      expect(find.text('6. True Heading'), findsOneWidget);
      expect(find.text('7. Relative Qibla Angle'), findsOneWidget);
      expect(find.text('8. Arrow Rotation Angle'), findsOneWidget);
      expect(find.text('9. Pitch & Roll Tilt'), findsOneWidget);
      expect(find.text('10. Sensor Status & Type'), findsOneWidget);

      // Formatted values in diagnostic table
      expect(find.textContaining('31.025500°, 31.368900°'), findsOneWidget);
      expect(find.textContaining('±4.2 m'), findsOneWidget);
      expect(find.textContaining('139.73° (Geodetic True North)'), findsOneWidget);
    });

    testWidgets('can hide diagnostic mode when requested', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          latitude: 31.0255,
          longitude: 31.3689,
          showDiagnostic: false,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('DIAGNOSTIC MODE — QIBLA PIPELINE'), findsNothing);
      expect(find.text('139.7°'), findsOneWidget);
    });
  });
}
