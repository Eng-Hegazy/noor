import 'package:adhan_dart/adhan_dart.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../calendar/hijri_date.dart';
import '../prayer/prayer_time_service.dart';

/// Service responsible for syncing on-device prayer times and Hijri date
/// to native Android AppWidget and iOS WidgetKit shared data stores (WP-5.1).
///
/// 100% offline, privacy-first, zero remote network calls.
class AppWidgetSyncService {
  const AppWidgetSyncService({
    MethodChannel? methodChannel,
  }) : _channel = methodChannel ?? const MethodChannel('org.noor.noor/widget_sync');

  final MethodChannel _channel;

  static const String keyPrayerTitle = 'widget_prayer_title';
  static const String keyPrayerTime = 'widget_prayer_time';
  static const String keyHijriDate = 'widget_hijri_date';

  /// Returns localized prayer name.
  static String formatPrayerName(Prayer? prayer, bool isArabic) {
    switch (prayer) {
      case Prayer.fajr:
      case Prayer.fajrAfter:
        return isArabic ? 'الفجر' : 'Fajr';
      case Prayer.sunrise:
        return isArabic ? 'الشروق' : 'Sunrise';
      case Prayer.dhuhr:
        return isArabic ? 'الظهر' : 'Dhuhr';
      case Prayer.asr:
        return isArabic ? 'العصر' : 'Asr';
      case Prayer.maghrib:
        return isArabic ? 'المغرب' : 'Maghrib';
      case Prayer.isha:
      case Prayer.ishaBefore:
        return isArabic ? 'العشاء' : 'Isha';
      default:
        return isArabic ? 'الصلاة القادمة' : 'Next Prayer';
    }
  }

  /// Syncs upcoming prayer time and Hijri date for native home screen widgets (Android & iOS).
  Future<void> syncPrayerWidgetData({
    required PrayerSchedule schedule,
    required DateTime currentTime,
    required String localeCode,
    int crescentAdjustment = 0,
    SharedPreferences? preferences,
  }) async {
    final prefs = preferences ?? await SharedPreferences.getInstance();
    final isArabic = localeCode.startsWith('ar');
    final hijri = HijriDate.fromGregorian(currentTime, adjustmentDays: crescentAdjustment);

    final title = formatPrayerName(schedule.nextPrayer, isArabic);
    final time =
        '${schedule.timeForNextPrayer.hour.toString().padLeft(2, '0')}:${schedule.timeForNextPrayer.minute.toString().padLeft(2, '0')}';
    final hijriString = hijri.format(localeCode);

    // 1. Android AppWidget shared preference store
    await prefs.setString(keyPrayerTitle, title);
    await prefs.setString(keyPrayerTime, time);
    await prefs.setString(keyHijriDate, hijriString);

    // 2. iOS WidgetKit App Group shared preference bridge via MethodChannel
    try {
      await _channel.invokeMethod<bool>('syncPrayerWidgetData', {
        'prayerTitle': title,
        'prayerTime': time,
        'hijriDate': hijriString,
      });
    } on MissingPluginException {
      // Platform channel not available on current host (e.g. Android, tests, desktop)
    } catch (_) {
      // Graceful fallback
    }
  }
}
