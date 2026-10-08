import 'package:adhan_dart/adhan_dart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/services/prayer/prayer_time_service.dart';

void main() {
  group('PrayerTimeService', () {
    late PrayerTimeService service;

    setUp(() {
      service = PrayerTimeService();
    });

    test('calculates prayer times accurately for Makkah', () {
      // Makkah coordinates: 21.4225° N, 39.8262° E
      final date = DateTime(2026, 3, 15, 12, 0);
      final schedule = service.calculateSchedule(
        latitude: 21.4225,
        longitude: 39.8262,
        date: date,
        calculationMethod: 'umm_al_qura',
      );

      expect(schedule.fajr, isNotNull);
      expect(schedule.sunrise, isNotNull);
      expect(schedule.dhuhr, isNotNull);
      expect(schedule.asr, isNotNull);
      expect(schedule.maghrib, isNotNull);
      expect(schedule.isha, isNotNull);

      // Verify sequence of times
      expect(schedule.fajr.isBefore(schedule.sunrise), isTrue);
      expect(schedule.sunrise.isBefore(schedule.dhuhr), isTrue);
      expect(schedule.dhuhr.isBefore(schedule.asr), isTrue);
      expect(schedule.asr.isBefore(schedule.maghrib), isTrue);
      expect(schedule.maghrib.isBefore(schedule.isha), isTrue);

      expect(schedule.currentPrayer, isA<Prayer>());
      expect(schedule.nextPrayer, isA<Prayer>());
      expect(schedule.timeForNextPrayer, isNotNull);
    });

    test('respects different calculation methods and madhhabs', () {
      final date = DateTime(2026, 6, 21, 10, 0);
      
      final shafiSchedule = service.calculateSchedule(
        latitude: 30.0444, // Cairo
        longitude: 31.2357,
        date: date,
        calculationMethod: 'egyptian',
        madhhab: 'shafi',
      );

      final hanafiSchedule = service.calculateSchedule(
        latitude: 30.0444,
        longitude: 31.2357,
        date: date,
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
        manualAdjustmentMinutes: 0,
      );

      final adjusted = service.calculateSchedule(
        latitude: 51.5074,
        longitude: -0.1278,
        date: date,
        manualAdjustmentMinutes: 5,
      );

      expect(adjusted.dhuhr.difference(unadjusted.dhuhr).inMinutes, equals(5));
    });
  });
}
