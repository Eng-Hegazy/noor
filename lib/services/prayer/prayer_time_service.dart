import 'package:adhan_dart/adhan_dart.dart';

import '../timezone/timezone_service.dart';

class PrayerSchedule {
  const PrayerSchedule({
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.currentPrayer,
    required this.nextPrayer,
    required this.timeForNextPrayer,
    required this.timezoneId,
    this.isLocationConfigured = true,
  });

  /// All times are in the local wall-clock timezone of the user's location.
  final DateTime fajr;
  final DateTime sunrise;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;
  final Prayer? currentPrayer;
  final Prayer? nextPrayer;
  final DateTime timeForNextPrayer;
  final String timezoneId;
  final bool isLocationConfigured;

  factory PrayerSchedule.unconfigured() {
    final now = DateTime.now();
    return PrayerSchedule(
      fajr: now,
      sunrise: now,
      dhuhr: now,
      asr: now,
      maghrib: now,
      isha: now,
      currentPrayer: null,
      nextPrayer: null,
      timeForNextPrayer: now,
      timezoneId: 'UTC',
      isLocationConfigured: false,
    );
  }

  /// Duha (Chast) window starts ~20 min after sunrise and concludes ~15 min before Dhuhr.
  DateTime get duhaStart => sunrise.add(const Duration(minutes: 20));
  DateTime get duhaEnd => dhuhr.subtract(const Duration(minutes: 15));

  Duration get _nightDuration {
    final nextFajr = fajr.isBefore(maghrib) ? fajr.add(const Duration(days: 1)) : fajr;
    return nextFajr.difference(maghrib);
  }

  /// Islamic Midnight (Nisf al-Layl): midpoint between sunset (Maghrib) and true dawn (Fajr).
  DateTime get islamicMidnight {
    return maghrib.add(Duration(milliseconds: (_nightDuration.inMilliseconds / 2).round()));
  }

  /// Last third of the night (Thuluth al-Layl al-Akhir): optimal time for Tahajjud & Istighfar.
  DateTime get lastThirdStart {
    return maghrib.add(Duration(milliseconds: (_nightDuration.inMilliseconds * 2 / 3).round()));
  }

  DateTime get lastThirdEnd {
    return fajr.isBefore(maghrib) ? fajr.add(const Duration(days: 1)) : fajr;
  }
}

class PrayerTimeService {
  PrayerTimeService();

  CalculationParameters _resolveParameters(String methodName, String madhhabName) {
    CalculationParameters params;
    switch (methodName.toLowerCase()) {
      case 'egyptian':
        params = CalculationMethodParameters.egyptian();
        break;
      case 'karachi':
        params = CalculationMethodParameters.karachi();
        break;
      case 'umm_al_qura':
        params = CalculationMethodParameters.ummAlQura();
        break;
      case 'dubai':
        params = CalculationMethodParameters.dubai();
        break;
      case 'north_america':
        params = CalculationMethodParameters.northAmerica();
        break;
      case 'kuwait':
        params = CalculationMethodParameters.kuwait();
        break;
      case 'qatar':
        params = CalculationMethodParameters.qatar();
        break;
      case 'singapore':
        params = CalculationMethodParameters.singapore();
        break;
      case 'tehran':
        params = CalculationMethodParameters.tehran();
        break;
      case 'turkey':
      case 'turkiye':
        params = CalculationMethodParameters.turkiye();
        break;
      case 'muslim_world_league':
      default:
        params = CalculationMethodParameters.muslimWorldLeague();
        break;
    }

    if (madhhabName.toLowerCase() == 'hanafi') {
      params.madhab = Madhab.hanafi;
    } else {
      params.madhab = Madhab.shafi;
    }

    return params;
  }

  PrayerSchedule calculateSchedule({
    required double? latitude,
    required double? longitude,
    required String? timezoneId,
    DateTime? date,
    String calculationMethod = 'muslim_world_league',
    String madhhab = 'shafi',
    double manualAdjustmentMinutes = 0.0,
  }) {
    if (latitude == null || longitude == null) {
      return PrayerSchedule.unconfigured();
    }

    final localNow = TimezoneService.toLocationTime(date ?? DateTime.now(), timezoneId);
    final coordinates = Coordinates(latitude, longitude);
    final params = _resolveParameters(calculationMethod, madhhab);

    if (manualAdjustmentMinutes != 0.0) {
      final adj = manualAdjustmentMinutes.round();
      params.adjustments = {
        Prayer.fajr: adj,
        Prayer.sunrise: adj,
        Prayer.dhuhr: adj,
        Prayer.asr: adj,
        Prayer.maghrib: adj,
        Prayer.isha: adj,
      };
    }

    final prayerTimes = PrayerTimes(
      coordinates: coordinates,
      date: localNow,
      calculationParameters: params,
      precision: true,
    );

    final fajr = TimezoneService.toLocationTime(prayerTimes.fajr, timezoneId);
    final sunrise = TimezoneService.toLocationTime(prayerTimes.sunrise, timezoneId);
    final dhuhr = TimezoneService.toLocationTime(prayerTimes.dhuhr, timezoneId);
    final asr = TimezoneService.toLocationTime(prayerTimes.asr, timezoneId);
    final maghrib = TimezoneService.toLocationTime(prayerTimes.maghrib, timezoneId);
    final isha = TimezoneService.toLocationTime(prayerTimes.isha, timezoneId);

    // Explicit interval determination relative to local wall-clock time
    Prayer? current;
    Prayer next;
    DateTime nextTime;

    if (localNow.isBefore(fajr)) {
      current = null;
      next = Prayer.fajr;
      nextTime = fajr;
    } else if (localNow.isBefore(sunrise)) {
      current = Prayer.fajr;
      next = Prayer.sunrise;
      nextTime = sunrise;
    } else if (localNow.isBefore(dhuhr)) {
      current = Prayer.sunrise;
      next = Prayer.dhuhr;
      nextTime = dhuhr;
    } else if (localNow.isBefore(asr)) {
      current = Prayer.dhuhr;
      next = Prayer.asr;
      nextTime = asr;
    } else if (localNow.isBefore(maghrib)) {
      current = Prayer.asr;
      next = Prayer.maghrib;
      nextTime = maghrib;
    } else if (localNow.isBefore(isha)) {
      current = Prayer.maghrib;
      next = Prayer.isha;
      nextTime = isha;
    } else {
      // Past Isha: next prayer is tomorrow's Fajr
      current = Prayer.isha;
      next = Prayer.fajr;
      final tomorrow = localNow.add(const Duration(days: 1));
      final tomorrowPt = PrayerTimes(
        coordinates: coordinates,
        date: tomorrow,
        calculationParameters: params,
        precision: true,
      );
      nextTime = TimezoneService.toLocationTime(tomorrowPt.fajr, timezoneId);
    }

    return PrayerSchedule(
      fajr: fajr,
      sunrise: sunrise,
      dhuhr: dhuhr,
      asr: asr,
      maghrib: maghrib,
      isha: isha,
      currentPrayer: current,
      nextPrayer: next,
      timeForNextPrayer: nextTime,
      timezoneId: timezoneId ?? 'UTC',
      isLocationConfigured: true,
    );
  }
}
