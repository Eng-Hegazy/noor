import 'package:adhan_dart/adhan_dart.dart';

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
  });

  final DateTime fajr;
  final DateTime sunrise;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;
  final Prayer currentPrayer;
  final Prayer nextPrayer;
  final DateTime timeForNextPrayer;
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
    required double latitude,
    required double longitude,
    required DateTime date,
    String calculationMethod = 'muslim_world_league',
    String madhhab = 'shafi',
    double manualAdjustmentMinutes = 0.0,
  }) {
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
      date: date,
      calculationParameters: params,
      precision: true,
    );

    final currentPrayer = prayerTimes.currentPrayer(date: date);
    final nextPrayer = prayerTimes.nextPrayer(date: date);
    final nextTime = prayerTimes.timeForPrayer(nextPrayer);

    return PrayerSchedule(
      fajr: prayerTimes.fajr,
      sunrise: prayerTimes.sunrise,
      dhuhr: prayerTimes.dhuhr,
      asr: prayerTimes.asr,
      maghrib: prayerTimes.maghrib,
      isha: prayerTimes.isha,
      currentPrayer: currentPrayer,
      nextPrayer: nextPrayer,
      timeForNextPrayer: nextTime,
    );
  }
}
