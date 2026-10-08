import 'package:flutter_test/flutter_test.dart';
import 'package:noor/services/prayer/prayer_time_service.dart';
import 'package:noor/services/timezone/timezone_service.dart';

void main() {
  group('PrayerTimeService', () {
    late PrayerTimeService service;

    setUp(() {
      service = PrayerTimeService();
      TimezoneService.ensureInitialized();
    });

    test('calculates prayer times accurately for Makkah with Asia/Riyadh timezone', () {
      // Makkah coordinates: 21.4225° N, 39.8262° E
      final date = DateTime(2026, 3, 15, 12, 0);
      final schedule = service.calculateSchedule(
        latitude: 21.4225,
        longitude: 39.8262,
        date: date,
        timezoneId: 'Asia/Riyadh',
        calculationMethod: 'umm_al_qura',
      );

      expect(schedule.fajr, isNotNull);
      expect(schedule.sunrise, isNotNull);
      expect(schedule.dhuhr, isNotNull);
      expect(schedule.asr, isNotNull);
      expect(schedule.maghrib, isNotNull);
      expect(schedule.isha, isNotNull);
      expect(schedule.timezoneId, equals('Asia/Riyadh'));

      // Verify sequence of times
      expect(schedule.fajr.isBefore(schedule.sunrise), isTrue);
      expect(schedule.sunrise.isBefore(schedule.dhuhr), isTrue);
      expect(schedule.dhuhr.isBefore(schedule.asr), isTrue);
      expect(schedule.asr.isBefore(schedule.maghrib), isTrue);
      expect(schedule.maghrib.isBefore(schedule.isha), isTrue);
    });

    test('calculates local wall-clock prayer times accurately for Cairo without 3-hour shift', () {
      // Cairo coordinates: 30.0444° N, 31.2357° E
      final date = DateTime(2026, 10, 8, 12, 0);
      final schedule = service.calculateSchedule(
        latitude: 30.0444,
        longitude: 31.2357,
        date: date,
        timezoneId: 'Africa/Cairo',
        calculationMethod: 'egyptian',
      );

      // On Oct 8 in Cairo, Dhuhr is around 12:43 PM local time (not 9:43 AM UTC!)
      expect(schedule.dhuhr.hour, equals(12));
      expect(schedule.fajr.hour, equals(5));
      expect(schedule.maghrib.hour, equals(18));
      expect(schedule.timezoneId, equals('Africa/Cairo'));
    });

    test('respects different calculation methods and madhhabs', () {
      final date = DateTime(2026, 6, 21, 10, 0);

      final shafiSchedule = service.calculateSchedule(
        latitude: 30.0444, // Cairo
        longitude: 31.2357,
        date: date,
        timezoneId: 'Africa/Cairo',
        calculationMethod: 'egyptian',
        madhhab: 'shafi',
      );

      final hanafiSchedule = service.calculateSchedule(
        latitude: 30.0444,
        longitude: 31.2357,
        date: date,
        timezoneId: 'Africa/Cairo',
        calculationMethod: 'egyptian',
        madhhab: 'hanafi',
      );

      // Hanafi Asr is later than Shafi Asr
      expect(hanafiSchedule.asr.isAfter(shafiSchedule.asr), isTrue);
    });

    test('applies manual adjustments correctly', () {
      final date = DateTime(2026, 1, 1, 12, 0);
      final unadjusted = service.calculateSchedule(
        latitude: 51.5074, // London
        longitude: -0.1278,
        date: date,
        timezoneId: 'Europe/London',
        manualAdjustmentMinutes: 0,
      );

      final adjusted = service.calculateSchedule(
        latitude: 51.5074,
        longitude: -0.1278,
        date: date,
        timezoneId: 'Europe/London',
        manualAdjustmentMinutes: 5,
      );

      expect(adjusted.dhuhr.difference(unadjusted.dhuhr).inMinutes, equals(5));
    });

    test('calculates Mansoura independently from its own coordinates (differing from Cairo)', () {
      final date = DateTime(2026, 10, 8, 12, 0);

      // Mansoura: 31.0409° N, 31.3785° E
      final mansoura = service.calculateSchedule(
        latitude: 31.0409,
        longitude: 31.3785,
        date: date,
        timezoneId: 'Africa/Cairo',
        calculationMethod: 'egyptian',
      );

      // Cairo: 30.0444° N, 31.2357° E
      final cairo = service.calculateSchedule(
        latitude: 30.0444,
        longitude: 31.2357,
        date: date,
        timezoneId: 'Africa/Cairo',
        calculationMethod: 'egyptian',
      );

      // Mansoura is ~110 km north-northeast of Cairo (longitude differs by +0.1428 deg, latitude by +0.9965 deg)
      // Dhuhr, Fajr, Sunrise, Maghrib MUST not be identical
      expect(
        mansoura.dhuhr.isBefore(cairo.dhuhr),
        isTrue,
        reason: 'Mansoura is east of Cairo, so solar noon (Dhuhr) must occur earlier',
      );
      expect(
        mansoura.sunrise.isBefore(cairo.sunrise),
        isTrue,
        reason: 'Sunrise in Mansoura occurs earlier than in Cairo',
      );
      expect(
        mansoura.maghrib.isBefore(cairo.maghrib),
        isTrue,
        reason: 'Maghrib in Mansoura occurs earlier than in Cairo',
      );

      // Verify sequence is preserved
      expect(mansoura.fajr.isBefore(mansoura.sunrise), isTrue);
      expect(mansoura.sunrise.isBefore(mansoura.dhuhr), isTrue);
      expect(mansoura.dhuhr.isBefore(mansoura.asr), isTrue);
      expect(mansoura.asr.isBefore(mansoura.maghrib), isTrue);
      expect(mansoura.maghrib.isBefore(mansoura.isha), isTrue);
    });

    test('verifies accurate calculations across all 18 required cities without failure', () {
      final date = DateTime(2026, 10, 8, 12, 0);

      final cities = [
        {'id': 'eg_cairo', 'lat': 30.0444, 'lon': 31.2357, 'tz': 'Africa/Cairo', 'method': 'egyptian'},
        {'id': 'eg_giza', 'lat': 30.0131, 'lon': 31.2089, 'tz': 'Africa/Cairo', 'method': 'egyptian'},
        {'id': 'eg_alexandria', 'lat': 31.2001, 'lon': 29.9187, 'tz': 'Africa/Cairo', 'method': 'egyptian'},
        {'id': 'eg_mansoura', 'lat': 31.0409, 'lon': 31.3785, 'tz': 'Africa/Cairo', 'method': 'egyptian'},
        {'id': 'eg_tanta', 'lat': 30.7865, 'lon': 31.0004, 'tz': 'Africa/Cairo', 'method': 'egyptian'},
        {'id': 'eg_ismailia', 'lat': 30.5965, 'lon': 32.2715, 'tz': 'Africa/Cairo', 'method': 'egyptian'},
        {'id': 'eg_port_said', 'lat': 31.2653, 'lon': 32.3019, 'tz': 'Africa/Cairo', 'method': 'egyptian'},
        {'id': 'eg_suez', 'lat': 29.9668, 'lon': 32.5498, 'tz': 'Africa/Cairo', 'method': 'egyptian'},
        {'id': 'eg_aswan', 'lat': 24.0889, 'lon': 32.8998, 'tz': 'Africa/Cairo', 'method': 'egyptian'},
        {'id': 'sa_makkah', 'lat': 21.4225, 'lon': 39.8262, 'tz': 'Asia/Riyadh', 'method': 'umm_al_qura'},
        {'id': 'sa_madinah', 'lat': 24.4672, 'lon': 39.6111, 'tz': 'Asia/Riyadh', 'method': 'umm_al_qura'},
        {'id': 'sa_riyadh', 'lat': 24.7136, 'lon': 46.6753, 'tz': 'Asia/Riyadh', 'method': 'umm_al_qura'},
        {'id': 'sa_jeddah', 'lat': 21.5433, 'lon': 39.1728, 'tz': 'Asia/Riyadh', 'method': 'umm_al_qura'},
        {'id': 'tr_istanbul', 'lat': 41.0082, 'lon': 28.9784, 'tz': 'Europe/Istanbul', 'method': 'turkiye'},
        {'id': 'gb_london', 'lat': 51.5074, 'lon': -0.1278, 'tz': 'Europe/London', 'method': 'muslim_world_league'},
        {'id': 'us_new_york', 'lat': 40.7128, 'lon': -74.0060, 'tz': 'America/New_York', 'method': 'north_america'},
        {'id': 'id_jakarta', 'lat': -6.2088, 'lon': 106.8456, 'tz': 'Asia/Jakarta', 'method': 'singapore'},
        {'id': 'my_kuala_lumpur', 'lat': 3.1390, 'lon': 101.6869, 'tz': 'Asia/Kuala_Lumpur', 'method': 'singapore'},
      ];

      expect(cities.length, equals(18));

      for (final city in cities) {
        final schedule = service.calculateSchedule(
          latitude: city['lat'] as double,
          longitude: city['lon'] as double,
          date: date,
          timezoneId: city['tz'] as String,
          calculationMethod: city['method'] as String,
        );

        expect(schedule.fajr, isNotNull, reason: 'Failed for ${city['id']}');
        expect(schedule.sunrise, isNotNull, reason: 'Failed for ${city['id']}');
        expect(schedule.dhuhr, isNotNull, reason: 'Failed for ${city['id']}');
        expect(schedule.asr, isNotNull, reason: 'Failed for ${city['id']}');
        expect(schedule.maghrib, isNotNull, reason: 'Failed for ${city['id']}');
        expect(schedule.isha, isNotNull, reason: 'Failed for ${city['id']}');
        expect(schedule.timezoneId, equals(city['tz']));

        expect(schedule.fajr.isBefore(schedule.sunrise), isTrue);
        expect(schedule.sunrise.isBefore(schedule.dhuhr), isTrue);
        expect(schedule.dhuhr.isBefore(schedule.asr), isTrue);
        expect(schedule.asr.isBefore(schedule.maghrib), isTrue);
        expect(schedule.maghrib.isBefore(schedule.isha), isTrue);
      }
    });
  });
}
