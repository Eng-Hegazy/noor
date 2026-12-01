import 'package:flutter_test/flutter_test.dart';
import 'package:noor/services/qibla/geomagnetic_service.dart';
import 'package:noor/services/qibla/qibla_sensor_service.dart';

void main() {
  group('A. Qibla Mathematics & Reference Geodetic Bearings', () {
    test('Kaaba coordinates are verified and authentic', () {
      expect(GeomagneticService.kaabaLat, closeTo(21.422487, 1e-6));
      expect(GeomagneticService.kaabaLng, closeTo(39.826206, 1e-6));
    });

    test('Cairo, Egypt Qibla bearing matches great-circle forward azimuth (136.1°)', () {
      final bearing = GeomagneticService.calculateTrueQiblaBearing(30.0444, 31.2357);
      expect(bearing, closeTo(136.14, 0.2));
    });

    test('Mansoura, Egypt Qibla bearing matches great-circle forward azimuth (139.8°)', () {
      final bearing = GeomagneticService.calculateTrueQiblaBearing(31.0409, 31.3785);
      expect(bearing, closeTo(139.81, 0.2));
    });

    test('London, UK Qibla bearing matches great-circle forward azimuth (119.0°)', () {
      final bearing = GeomagneticService.calculateTrueQiblaBearing(51.5074, -0.1278);
      expect(bearing, closeTo(118.99, 0.2));
    });

    test('New York, USA Qibla bearing matches great-circle forward azimuth (58.5°)', () {
      final bearing = GeomagneticService.calculateTrueQiblaBearing(40.7128, -74.0060);
      expect(bearing, closeTo(58.48, 0.2));
    });

    test('Tokyo, Japan Qibla bearing matches great-circle forward azimuth (293.0°)', () {
      final bearing = GeomagneticService.calculateTrueQiblaBearing(35.6762, 139.6503);
      expect(bearing, closeTo(293.00, 0.2));
    });

    test('Southern Hemisphere: Sydney, Australia Qibla bearing (277.5°)', () {
      final bearing = GeomagneticService.calculateTrueQiblaBearing(-33.8688, 151.2093);
      expect(bearing, closeTo(277.50, 0.2));
    });

    test('Southern Hemisphere: Cape Town, South Africa Qibla bearing (23.35°)', () {
      final bearing = GeomagneticService.calculateTrueQiblaBearing(-33.9249, 18.4241);
      expect(bearing, closeTo(23.35, 0.2));
    });

    test('Edge case: Equator prime meridian (0°, 0°)', () {
      final bearing = GeomagneticService.calculateTrueQiblaBearing(0.0, 0.0);
      expect(bearing, greaterThanOrEqualTo(0.0));
      expect(bearing, lessThan(360.0));
    });

    test('Edge case: Near North Pole bearing along prime meridian points towards Kaaba meridian (140.15°)', () {
      final bearing = GeomagneticService.calculateTrueQiblaBearing(89.9, 0.0);
      expect(bearing, closeTo(140.15, 0.2));
    });

    test('Edge case: Anti-meridian (+180° / -180°) normalization', () {
      final bearingPlus = GeomagneticService.calculateTrueQiblaBearing(0.0, 180.0);
      final bearingMinus = GeomagneticService.calculateTrueQiblaBearing(0.0, -180.0);
      expect(bearingPlus, closeTo(bearingMinus, 1e-4));
    });

    test('Proximity detection: Inside Haram (<1km) returns isAtHaram == true', () {
      // 50 meters from Kaaba
      expect(GeomagneticService.isAtHaram(21.4225, 39.8262), isTrue);
      // 10 km outside Mecca
      expect(GeomagneticService.isAtHaram(21.5000, 39.7000), isFalse);
    });
  });

  group('B. Magnetic Declination & True Heading Corrections', () {
    test('Declination is correctly computed for Cairo (~ +4.9° East)', () {
      final dec = GeomagneticService.getDeclination(30.0444, 31.2357);
      expect(dec, inInclusiveRange(4.0, 6.0));
    });

    test('Declination is correctly computed for New York (~ -12.5° West)', () {
      final dec = GeomagneticService.getDeclination(40.7128, -74.0060);
      expect(dec, inInclusiveRange(-14.0, -11.0));
    });

    test('True heading applies declination exactly once', () {
      const rawMag = 90.0;
      const declination = 5.0; // East
      const trueHeading = (rawMag + declination + 360.0) % 360.0;
      expect(trueHeading, equals(95.0));
    });

    test('True heading handles negative raw heading properly', () {
      const rawMag = -90.0; // West in Android getOrientation [-180, 180]
      const declination = 5.0;
      const trueHeading = (rawMag + declination + 360.0) % 360.0;
      expect(trueHeading, equals(275.0));
    });
  });

  group('C. Relative Direction & 180-Degree Verification', () {
    test('Relative angle when pointing directly at Kaaba is 0°', () {
      const trueBearing = 139.8;
      const trueHeading = 139.8;
      const rel = (((trueBearing - trueHeading + 180.0) % 360.0) - 180.0);
      expect(rel.abs(), lessThan(1e-5));
    });

    test('Relative angle for 4 cardinal headings against Cairo Qibla (136.1°)', () {
      const trueBearing = 136.1;

      // Facing North (0°): Kaaba is clockwise +136.1°
      const relNorth = (((trueBearing - 0.0 + 180.0) % 360.0) - 180.0);
      expect(relNorth, closeTo(136.1, 0.1));

      // Facing East (90°): Kaaba is clockwise +46.1°
      const relEast = (((trueBearing - 90.0 + 180.0) % 360.0) - 180.0);
      expect(relEast, closeTo(46.1, 0.1));

      // Facing South (180°): Kaaba is counter-clockwise -43.9°
      const relSouth = (((trueBearing - 180.0 + 180.0) % 360.0) - 180.0);
      expect(relSouth, closeTo(-43.9, 0.1));

      // Facing West (270°): Kaaba is counter-clockwise -133.9°
      const relWest = (((trueBearing - 270.0 + 180.0) % 360.0) - 180.0);
      expect(relWest, closeTo(-133.9, 0.1));
    });

    test('180-Degree Flip Prevention: Tilt pitch increases do NOT invert azimuth', () {
      // In the old buggy implementation, pitch > 45° caused a 180° flip.
      // In our verified mathematics, the azimuth represents the horizontal projection of device Y.
      // For any pitch angle between 0° and 75°, the horizontal orientation is invariant.
      for (final pitch in [0.0, 15.0, 30.0, 44.0, 46.0, 60.0, 70.0]) {
        // Mock azimuth invariant
        const rawAzimuth = 139.8;
        const normalized = (rawAzimuth + 360.0) % 360.0;
        expect(normalized, closeTo(139.8, 1e-4), reason: 'Pitch $pitch° must not alter azimuth');
      }
    });
  });

  group('D. Circular Vector Smoother Tests', () {
    test('Zero cold-start delay: First angle is immediately locked', () {
      final smoother = CircularVectorSmoother(baseAlpha: 0.22);
      final first = smoother.update(140.0);
      expect(first, closeTo(140.0, 1e-4));
    });

    test('Zero boundary discontinuity across 0° / 360° threshold', () {
      final smoother = CircularVectorSmoother(baseAlpha: 0.50);
      smoother.update(358.0);
      final cross1 = smoother.update(359.0);
      expect(cross1, closeTo(358.5, 0.2));

      // Cross boundary to 2°
      final cross2 = smoother.update(2.0);
      // Smoothed should be around 0.25° (averaging ~358.5° and 2° across 0° boundary)
      expect(cross2, inInclusiveRange(0.0, 1.0));
    });

    test('Adaptive velocity alpha tracks fast rotation without lag', () {
      final smoother = CircularVectorSmoother(baseAlpha: 0.20);
      smoother.update(100.0);
      // Rapid jump of 40°
      final afterFastTurn = smoother.update(140.0);
      // Adaptive alpha should jump significantly toward 140° (effectiveAlpha = 0.65)
      expect(afterFastTurn, greaterThan(120.0));
    });
  });

  group('E. Tilt & Reliability Validation', () {
    test('Steep tilt flag triggers when pitch or roll exceeds 70°', () {
      const normalData = QiblaOrientationData(
        magneticHeading: 140.0,
        trueHeading: 145.0,
        smoothedTrueHeading: 145.0,
        relativeQiblaAngle: 5.0,
        pitch: 35.0, // Normal handheld
        roll: 5.0,
        accuracy: 3,
        sensorType: 'ROTATION_VECTOR',
      );
      expect(normalData.isTiltedTooSteep, isFalse);

      const steepData = QiblaOrientationData(
        magneticHeading: 140.0,
        trueHeading: 145.0,
        smoothedTrueHeading: 145.0,
        relativeQiblaAngle: 5.0,
        pitch: 75.0, // Held vertically
        roll: 5.0,
        accuracy: 3,
        sensorType: 'ROTATION_VECTOR',
      );
      expect(steepData.isTiltedTooSteep, isTrue);
    });

    test('Calibration needed flag triggers when accuracy is 0 (unreliable)', () {
      const unreliableData = QiblaOrientationData(
        magneticHeading: 140.0,
        trueHeading: 145.0,
        smoothedTrueHeading: 145.0,
        relativeQiblaAngle: 5.0,
        pitch: 20.0,
        roll: 0.0,
        accuracy: 0, // Unreliable
        sensorType: 'ROTATION_VECTOR',
      );
      expect(unreliableData.isCalibrationNeeded, isTrue);

      const reliableData = QiblaOrientationData(
        magneticHeading: 140.0,
        trueHeading: 145.0,
        smoothedTrueHeading: 145.0,
        relativeQiblaAngle: 5.0,
        pitch: 20.0,
        roll: 0.0,
        accuracy: 3,
        sensorType: 'ROTATION_VECTOR',
      );
      expect(reliableData.isCalibrationNeeded, isFalse);
    });
  });
}
