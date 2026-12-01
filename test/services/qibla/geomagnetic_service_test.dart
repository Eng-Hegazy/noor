import 'package:flutter_test/flutter_test.dart';
import 'package:noor/services/qibla/geomagnetic_service.dart';

void main() {
  group('GeomagneticService Qibla Bearings across Global Reference Locations',
      () {
    // Mathematical reference bearings calculated using spherical forward azimuth
    // to the Kaaba at (21.422487° N, 39.826206° E) relative to True Geodetic North.
    // Angular tolerance is ±0.1°.

    test('calculates accurate great-circle Qibla bearing for London, UK', () {
      // London: 51.5074° N, 0.1278° W
      final bearing =
          GeomagneticService.calculateTrueQiblaBearing(51.5074, -0.1278);
      expect(bearing, closeTo(118.99, 0.1));
    });

    test('calculates accurate great-circle Qibla bearing for New York, USA',
        () {
      // New York: 40.7128° N, 74.0060° W
      final bearing =
          GeomagneticService.calculateTrueQiblaBearing(40.7128, -74.0060);
      expect(bearing, closeTo(58.48, 0.1));
    });

    test('calculates accurate great-circle Qibla bearing for Tokyo, Japan', () {
      // Tokyo: 35.6762° N, 139.6503° E
      final bearing =
          GeomagneticService.calculateTrueQiblaBearing(35.6762, 139.6503);
      expect(bearing, closeTo(293.02, 0.1));
    });

    test(
        'calculates accurate great-circle Qibla bearing for Jakarta, Indonesia',
        () {
      // Jakarta: 6.2088° S, 106.8456° E
      final bearing =
          GeomagneticService.calculateTrueQiblaBearing(-6.2088, 106.8456);
      expect(bearing, closeTo(295.15, 0.1));
    });

    test('calculates accurate great-circle Qibla bearing for Cairo, Egypt', () {
      // Cairo: 30.0444° N, 31.2357° E
      final bearing =
          GeomagneticService.calculateTrueQiblaBearing(30.0444, 31.2357);
      expect(bearing, closeTo(136.12, 0.1));
    });

    test('calculates accurate great-circle Qibla bearing for Sydney, Australia',
        () {
      // Sydney: 33.8688° S, 151.2093° E
      final bearing =
          GeomagneticService.calculateTrueQiblaBearing(-33.8688, 151.2093);
      expect(bearing, closeTo(277.50, 0.1));
    });

    test('calculates accurate great-circle Qibla bearing for Jerusalem', () {
      // Jerusalem: 31.7683° N, 35.2137° E
      final bearing =
          GeomagneticService.calculateTrueQiblaBearing(31.7683, 35.2137);
      expect(bearing, closeTo(157.19, 0.1));
    });

    test(
        'calculates accurate great-circle Qibla bearing for Madinah, Saudi Arabia',
        () {
      // Madinah: 24.4672° N, 39.6111° E (South-Southeast to Makkah)
      final bearing =
          GeomagneticService.calculateTrueQiblaBearing(24.4672, 39.6111);
      expect(bearing, closeTo(176.24, 0.1));
    });
  });

  group('GeomagneticService Official NOAA WMM2025 Test Suite (All 12 Points)', () {
    // Authoritative test dataset from NOAA NCEI / BGS WMM2025 release:
    // https://www.ncei.noaa.gov/sites/default/files/2025-02/WMM2025_TEST_VALUES.txt
    // Evaluates 6 points at base epoch 2025.0 and 6 points at epoch 2027.5.

    final epoch2025 = DateTime.utc(2025, 1, 1);
    final epoch2027_5 = DateTime.utc(2027, 7, 2, 12); // Decimal year ~2027.5

    test('NOAA Test Point 1: 2025.0, Alt 0km, Lat 80°N, Lon 0°E', () {
      final res = GeomagneticService.getField(80.0, 0.0, altitudeMeters: 0.0, date: epoch2025);
      expect(res.declinationDeg, closeTo(1.28, 0.02));
      expect(res.x, closeTo(6521.6, 2.0));
      expect(res.y, closeTo(145.9, 2.0));
      expect(res.z, closeTo(54791.5, 2.0));
    });

    test('NOAA Test Point 2: 2025.0, Alt 0km, Lat 0°N, Lon 120°E', () {
      final res = GeomagneticService.getField(0.0, 120.0, altitudeMeters: 0.0, date: epoch2025);
      expect(res.declinationDeg, closeTo(-0.16, 0.02));
      expect(res.x, closeTo(39677.8, 2.0));
      expect(res.y, closeTo(-109.6, 2.0));
      expect(res.z, closeTo(-10580.2, 2.0));
    });

    test('NOAA Test Point 3: 2025.0, Alt 0km, Lat -80°N, Lon 240°E', () {
      final res = GeomagneticService.getField(-80.0, 240.0, altitudeMeters: 0.0, date: epoch2025);
      expect(res.declinationDeg, closeTo(68.78, 0.02));
      expect(res.x, closeTo(6117.5, 2.0));
      expect(res.y, closeTo(15751.9, 2.0));
      expect(res.z, closeTo(-52022.5, 2.0));
    });

    test('NOAA Test Point 4: 2025.0, Alt 100km, Lat 80°N, Lon 0°E', () {
      final res = GeomagneticService.getField(80.0, 0.0, altitudeMeters: 100000.0, date: epoch2025);
      expect(res.declinationDeg, closeTo(0.85, 0.02));
      expect(res.x, closeTo(6216.0, 2.0));
      expect(res.y, closeTo(92.4, 2.0));
      expect(res.z, closeTo(52598.8, 2.0));
    });

    test('NOAA Test Point 5: 2025.0, Alt 100km, Lat 0°N, Lon 120°E', () {
      final res = GeomagneticService.getField(0.0, 120.0, altitudeMeters: 100000.0, date: epoch2025);
      expect(res.declinationDeg, closeTo(-0.15, 0.02));
      expect(res.x, closeTo(37688.6, 2.0));
      expect(res.y, closeTo(-96.2, 2.0));
      expect(res.z, closeTo(-10152.1, 2.0));
    });

    test('NOAA Test Point 6: 2025.0, Alt 100km, Lat -80°N, Lon 240°E', () {
      final res = GeomagneticService.getField(-80.0, 240.0, altitudeMeters: 100000.0, date: epoch2025);
      expect(res.declinationDeg, closeTo(68.21, 0.02));
      expect(res.x, closeTo(5907.6, 2.0));
      expect(res.y, closeTo(14780.3, 2.0));
      expect(res.z, closeTo(-49540.7, 2.0));
    });

    test('NOAA Test Point 7: 2027.5, Alt 0km, Lat 80°N, Lon 0°E (Secular Variation)', () {
      final res = GeomagneticService.getField(80.0, 0.0, altitudeMeters: 0.0, date: epoch2027_5);
      expect(res.declinationDeg, closeTo(2.59, 0.02));
      expect(res.x, closeTo(6500.8, 2.0));
      expect(res.y, closeTo(294.5, 2.0));
      expect(res.z, closeTo(54869.4, 2.0));
    });

    test('NOAA Test Point 8: 2027.5, Alt 0km, Lat 0°N, Lon 120°E (Secular Variation)', () {
      final res = GeomagneticService.getField(0.0, 120.0, altitudeMeters: 0.0, date: epoch2027_5);
      expect(res.declinationDeg, closeTo(-0.24, 0.02));
      expect(res.x, closeTo(39701.6, 2.0));
      expect(res.y, closeTo(-167.4, 2.0));
      expect(res.z, closeTo(-10381.8, 2.0));
    });

    test('NOAA Test Point 9: 2027.5, Alt 0km, Lat -80°N, Lon 240°E (Secular Variation)', () {
      final res = GeomagneticService.getField(-80.0, 240.0, altitudeMeters: 0.0, date: epoch2027_5);
      expect(res.declinationDeg, closeTo(68.49, 0.02));
      expect(res.x, closeTo(6200.7, 2.0));
      expect(res.y, closeTo(15730.3, 2.0));
      expect(res.z, closeTo(-51783.7, 2.0));
    });

    test('NOAA Test Point 10: 2027.5, Alt 100km, Lat 80°N, Lon 0°E (Secular Variation)', () {
      final res = GeomagneticService.getField(80.0, 0.0, altitudeMeters: 100000.0, date: epoch2027_5);
      expect(res.declinationDeg, closeTo(2.16, 0.02));
      expect(res.x, closeTo(6196.7, 2.0));
      expect(res.y, closeTo(233.8, 2.0));
      expect(res.z, closeTo(52670.5, 2.0));
    });

    test('NOAA Test Point 11: 2027.5, Alt 100km, Lat 0°N, Lon 120°E (Secular Variation)', () {
      final res = GeomagneticService.getField(0.0, 120.0, altitudeMeters: 100000.0, date: epoch2027_5);
      expect(res.declinationDeg, closeTo(-0.23, 0.02));
      expect(res.x, closeTo(37711.5, 2.0));
      expect(res.y, closeTo(-148.7, 2.0));
      expect(res.z, closeTo(-9969.8, 2.0));
    });

    test('NOAA Test Point 12: 2027.5, Alt 100km, Lat -80°N, Lon 240°E (Secular Variation)', () {
      final res = GeomagneticService.getField(-80.0, 240.0, altitudeMeters: 100000.0, date: epoch2027_5);
      expect(res.declinationDeg, closeTo(67.93, 0.02));
      expect(res.x, closeTo(5984.0, 2.0));
      expect(res.y, closeTo(14760.1, 2.0));
      expect(res.z, closeTo(-49317.7, 2.0));
    });
  });

  group('GeomagneticService Global City Declinations (WMM2025 Verified)', () {
    final epoch2025 = DateTime.utc(2025, 1, 1);

    test('calculates accurate declination for Cairo, Egypt (+4.73° WMM2025)', () {
      // Cairo: 30.0444° N, 31.2357° E
      final decCairo = GeomagneticService.getDeclination(
        30.0444,
        31.2357,
        date: epoch2025,
      );
      expect(decCairo, closeTo(4.73, 0.05));
    });

    test('calculates accurate declination for London, UK (+0.91° WMM2025)', () {
      // London: 51.5074° N, 0.1278° W
      final decLondon = GeomagneticService.getDeclination(
        51.5074,
        -0.1278,
        date: epoch2025,
      );
      expect(decLondon, closeTo(0.91, 0.05));
    });

    test('calculates accurate declination for New York, USA (-12.53° WMM2025)', () {
      // New York: 40.7128° N, 74.0060° W
      final decNy = GeomagneticService.getDeclination(
        40.7128,
        -74.0060,
        date: epoch2025,
      );
      expect(decNy, closeTo(-12.53, 0.05));
    });

    test('calculates accurate declination for Tokyo, Japan (-7.87° WMM2025)', () {
      // Tokyo: 35.6762° N, 139.6503° E
      final decTokyo = GeomagneticService.getDeclination(
        35.6762,
        139.6503,
        date: epoch2025,
      );
      expect(decTokyo, closeTo(-7.87, 0.05));
    });

    test('calculates accurate declination for Sydney, Australia (+12.79° WMM2025)', () {
      // Sydney: 33.8688° S, 151.2093° E
      final decSydney = GeomagneticService.getDeclination(
        -33.8688,
        151.2093,
        date: epoch2025,
      );
      expect(decSydney, closeTo(12.79, 0.05));
    });

    test('calculates accurate declination for Makkah (+3.52° WMM2025)', () {
      // Makkah: 21.4225° N, 39.8262° E
      final decMakkah = GeomagneticService.getDeclination(
        21.4225,
        39.8262,
        date: epoch2025,
      );
      expect(decMakkah, closeTo(3.52, 0.05));
    });

    test('calculates accurate declination for Madinah (+3.86° WMM2025)', () {
      // Madinah: 24.4672° N, 39.6111° E
      final decMadinah = GeomagneticService.getDeclination(
        24.4672,
        39.6111,
        date: epoch2025,
      );
      expect(decMadinah, closeTo(3.86, 0.05));
    });

    test('clamps near polar extremes without NaN or divergence', () {
      final decNorth = GeomagneticService.getDeclination(89.9, 0.0);
      final decSouth = GeomagneticService.getDeclination(-89.9, 0.0);
      expect(decNorth.isNaN, isFalse);
      expect(decSouth.isNaN, isFalse);
    });

    test('handles longitude wrap-around deterministically', () {
      final decWrap = GeomagneticService.getDeclination(0.0, 190.0, date: epoch2025);
      final decNorm = GeomagneticService.getDeclination(0.0, -170.0, date: epoch2025);
      expect(decWrap, closeTo(decNorm, 0.0001));
    });
  });

  group('GeomagneticService Proximity & Distance to Haram', () {
    test(
        'correctly detects proximity when inside or within 1km of Masjid al-Haram',
        () {
      // Exactly at the Kaaba
      expect(GeomagneticService.isAtHaram(21.422487, 39.826206), isTrue);

      // 200m away (inside the courtyard / piazza)
      expect(GeomagneticService.isAtHaram(21.4230, 39.8265), isTrue);

      // 5 km away in Aziziyah (outside the 1km threshold)
      expect(GeomagneticService.isAtHaram(21.4100, 39.8700), isFalse);

      // In Jeddah (~70 km away)
      expect(GeomagneticService.isAtHaram(21.5433, 39.1728), isFalse);
    });

    test('calculates accurate great-circle distance to Kaaba in kilometers',
        () {
      // Cairo to Kaaba: ~1280 - 1300 km
      final distCairo = GeomagneticService.distanceToKaabaKm(30.0444, 31.2357);
      expect(distCairo, closeTo(1288.0, 20.0));

      // Madinah to Kaaba: ~340 km
      final distMadinah =
          GeomagneticService.distanceToKaabaKm(24.4672, 39.6111);
      expect(distMadinah, closeTo(340.0, 10.0));
    });
  });
}
