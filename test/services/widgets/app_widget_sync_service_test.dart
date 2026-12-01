import 'package:adhan_dart/adhan_dart.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/services/prayer/prayer_time_service.dart';
import 'package:noor/services/widgets/app_widget_sync_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AppWidgetSyncService (WP-5.1)', () {
    const service = AppWidgetSyncService();

    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('syncs upcoming prayer and hijri date into SharedPreferences for native widget', () async {
      final prefs = await SharedPreferences.getInstance();
      final baseDate = DateTime(2026, 4, 15);

      final schedule = PrayerSchedule(
        fajr: DateTime(baseDate.year, baseDate.month, baseDate.day, 4, 30),
        sunrise: DateTime(baseDate.year, baseDate.month, baseDate.day, 6, 0),
        dhuhr: DateTime(baseDate.year, baseDate.month, baseDate.day, 12, 15),
        asr: DateTime(baseDate.year, baseDate.month, baseDate.day, 15, 45),
        maghrib: DateTime(baseDate.year, baseDate.month, baseDate.day, 18, 20),
        isha: DateTime(baseDate.year, baseDate.month, baseDate.day, 19, 50),
        currentPrayer: Prayer.dhuhr,
        nextPrayer: Prayer.asr,
        timeForNextPrayer: DateTime(baseDate.year, baseDate.month, baseDate.day, 15, 45),
        timezoneId: 'UTC',
      );

      final currentTime = DateTime(baseDate.year, baseDate.month, baseDate.day, 14, 0); // Before Asr

      await service.syncPrayerWidgetData(
        schedule: schedule,
        currentTime: currentTime,
        localeCode: 'ar',
        crescentAdjustment: 0,
        preferences: prefs,
      );

      // Verify stored keys
      expect(prefs.getString(AppWidgetSyncService.keyPrayerTitle), equals('العصر'));
      expect(prefs.getString(AppWidgetSyncService.keyPrayerTime), equals('15:45'));
      expect(prefs.getString(AppWidgetSyncService.keyHijriDate), contains('1447'));
    });

    test('syncs in English when locale is en', () async {
      final prefs = await SharedPreferences.getInstance();
      final baseDate = DateTime(2026, 4, 15);

      final schedule = PrayerSchedule(
        fajr: DateTime(baseDate.year, baseDate.month, baseDate.day, 4, 30),
        sunrise: DateTime(baseDate.year, baseDate.month, baseDate.day, 6, 0),
        dhuhr: DateTime(baseDate.year, baseDate.month, baseDate.day, 12, 15),
        asr: DateTime(baseDate.year, baseDate.month, baseDate.day, 15, 45),
        maghrib: DateTime(baseDate.year, baseDate.month, baseDate.day, 18, 20),
        isha: DateTime(baseDate.year, baseDate.month, baseDate.day, 19, 50),
        currentPrayer: Prayer.fajr,
        nextPrayer: Prayer.dhuhr,
        timeForNextPrayer: DateTime(baseDate.year, baseDate.month, baseDate.day, 12, 15),
        timezoneId: 'UTC',
      );

      final currentTime = DateTime(baseDate.year, baseDate.month, baseDate.day, 10, 0); // Before Dhuhr

      await service.syncPrayerWidgetData(
        schedule: schedule,
        currentTime: currentTime,
        localeCode: 'en',
        crescentAdjustment: 0,
        preferences: prefs,
      );

      expect(prefs.getString(AppWidgetSyncService.keyPrayerTitle), equals('Dhuhr'));
      expect(prefs.getString(AppWidgetSyncService.keyPrayerTime), equals('12:15'));
      expect(prefs.getString(AppWidgetSyncService.keyHijriDate), contains('AH'));
    });

    test('invokes iOS MethodChannel bridge with matching payload', () async {
      final prefs = await SharedPreferences.getInstance();
      final baseDate = DateTime(2026, 4, 15);

      final schedule = PrayerSchedule(
        fajr: DateTime(baseDate.year, baseDate.month, baseDate.day, 4, 30),
        sunrise: DateTime(baseDate.year, baseDate.month, baseDate.day, 6, 0),
        dhuhr: DateTime(baseDate.year, baseDate.month, baseDate.day, 12, 15),
        asr: DateTime(baseDate.year, baseDate.month, baseDate.day, 15, 45),
        maghrib: DateTime(baseDate.year, baseDate.month, baseDate.day, 18, 20),
        isha: DateTime(baseDate.year, baseDate.month, baseDate.day, 19, 50),
        currentPrayer: Prayer.asr,
        nextPrayer: Prayer.maghrib,
        timeForNextPrayer: DateTime(baseDate.year, baseDate.month, baseDate.day, 18, 20),
        timezoneId: 'UTC',
      );

      final currentTime = DateTime(baseDate.year, baseDate.month, baseDate.day, 17, 0);

      Map<dynamic, dynamic>? capturedArgs;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('org.noor.noor/widget_sync'),
        (call) async {
          if (call.method == 'syncPrayerWidgetData') {
            capturedArgs = call.arguments as Map<dynamic, dynamic>?;
            return true;
          }
          return null;
        },
      );

      await service.syncPrayerWidgetData(
        schedule: schedule,
        currentTime: currentTime,
        localeCode: 'ar',
        crescentAdjustment: 0,
        preferences: prefs,
      );

      expect(capturedArgs, isNotNull);
      expect(capturedArgs!['prayerTitle'], equals('المغرب'));
      expect(capturedArgs!['prayerTime'], equals('18:20'));
      expect(capturedArgs!['hijriDate'], contains('1447'));
    });
  });
}
