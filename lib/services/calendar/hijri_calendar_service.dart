import 'hijri_date.dart';

class IslamicOccasion {
  const IslamicOccasion({
    required this.arabic,
    required this.english,
    this.isHoliday = false,
  });

  final String arabic;
  final String english;
  final bool isHoliday;
}

class HijriCalendarDay {
  const HijriCalendarDay({
    required this.hijriDay,
    required this.hijriMonth,
    required this.hijriYear,
    required this.gregorianDate,
    this.occasion,
  });

  final int hijriDay;
  final int hijriMonth;
  final int hijriYear;
  final DateTime gregorianDate;
  final IslamicOccasion? occasion;

  bool get isWhiteDay => hijriDay >= 13 && hijriDay <= 15;
  bool get isFriday => gregorianDate.weekday == DateTime.friday;
}

class HijriCalendarMonthData {
  const HijriCalendarMonthData({
    required this.hijriYear,
    required this.hijriMonth,
    required this.referenceDate,
    required this.days,
  });

  final int hijriYear;
  final int hijriMonth;
  final DateTime referenceDate;
  final List<HijriCalendarDay> days;

  String get monthNameArabic => HijriDate.monthsArabic[hijriMonth - 1];
  String get monthNameEnglish => HijriDate.monthsEnglish[hijriMonth - 1];

  /// Weekday of the first day of the Hijri month where Saturday is 0, Sunday is 1, ..., Friday is 6.
  int get firstDayWeekdayOffset {
    if (days.isEmpty) return 0;
    final weekday = days.first.gregorianDate.weekday; // Mon=1..Sun=7
    return (weekday % 7 + 1) % 7; // Sat=0, Sun=1, Mon=2, Tue=3, Wed=4, Thu=5, Fri=6
  }
}

class HijriCalendarService {
  const HijriCalendarService();

  static const Map<String, IslamicOccasion> _occasions = {
    '1-1': IslamicOccasion(arabic: 'رأس السنة الهجرية', english: 'Islamic New Year', isHoliday: true),
    '1-9': IslamicOccasion(arabic: 'تاسوعاء', english: "Tasu'a (Fasting)", isHoliday: false),
    '1-10': IslamicOccasion(arabic: 'يوم عاشوراء', english: 'Day of Ashura (Fasting)', isHoliday: true),
    '3-12': IslamicOccasion(arabic: 'المولد النبوي الشريف', english: "Prophet's Birthday", isHoliday: false),
    '7-27': IslamicOccasion(arabic: 'الإسراء والمعراج', english: "Isra & Mi'raj", isHoliday: false),
    '8-15': IslamicOccasion(arabic: 'ليلة النصف من شعبان', english: 'Mid-Sha\'ban', isHoliday: false),
    '9-1': IslamicOccasion(arabic: 'بداية شهر رمضان المبارك', english: 'Start of Ramadan', isHoliday: true),
    '9-17': IslamicOccasion(arabic: 'غزوة بدر الكبرى', english: 'Battle of Badr', isHoliday: false),
    '9-27': IslamicOccasion(arabic: 'ليلة القدر (المتحرّاة)', english: 'Laylat al-Qadr', isHoliday: false),
    '10-1': IslamicOccasion(arabic: 'عيد الفطر المبارك', english: 'Eid al-Fitr (Day 1)', isHoliday: true),
    '10-2': IslamicOccasion(arabic: 'ثاني أيام عيد الفطر', english: 'Eid al-Fitr (Day 2)', isHoliday: true),
    '10-3': IslamicOccasion(arabic: 'ثالث أيام عيد الفطر', english: 'Eid al-Fitr (Day 3)', isHoliday: true),
    '12-9': IslamicOccasion(arabic: 'يوم عرفة', english: 'Day of Arafah', isHoliday: true),
    '12-10': IslamicOccasion(arabic: 'عيد الأضحى المبارك', english: 'Eid al-Adha (Day of Sacrifice)', isHoliday: true),
    '12-11': IslamicOccasion(arabic: 'أيام التشريق (اليوم الأول)', english: 'Tashreeq Day 1', isHoliday: true),
    '12-12': IslamicOccasion(arabic: 'أيام التشريق (اليوم الثاني)', english: 'Tashreeq Day 2', isHoliday: true),
    '12-13': IslamicOccasion(arabic: 'أيام التشريق (اليوم الثالث)', english: 'Tashreeq Day 3', isHoliday: true),
  };

  static IslamicOccasion? getOccasion(int month, int day) {
    return _occasions['$month-$day'];
  }

  /// Calculates all days in the Hijri month containing [referenceDate] with [adjustmentDays].
  HijriCalendarMonthData getMonthData({
    required DateTime referenceDate,
    int adjustmentDays = 0,
  }) {
    final cleanRef = DateTime(referenceDate.year, referenceDate.month, referenceDate.day, 12);
    final refHijri = HijriDate.fromGregorian(cleanRef, adjustmentDays: adjustmentDays);

    // Step back to day 1 of this Hijri month
    final day1Gregorian = cleanRef.subtract(Duration(days: refHijri.day - 1));

    final days = <HijriCalendarDay>[];
    var currentG = day1Gregorian;

    while (true) {
      final h = HijriDate.fromGregorian(currentG, adjustmentDays: adjustmentDays);
      if (h.month != refHijri.month || h.year != refHijri.year) {
        break;
      }
      final occasion = getOccasion(h.month, h.day);
      days.add(
        HijriCalendarDay(
          hijriDay: h.day,
          hijriMonth: h.month,
          hijriYear: h.year,
          gregorianDate: DateTime(currentG.year, currentG.month, currentG.day),
          occasion: occasion,
        ),
      );
      currentG = currentG.add(const Duration(days: 1));
      if (days.length >= 32) break; // Defensive guard
    }

    return HijriCalendarMonthData(
      hijriYear: refHijri.year,
      hijriMonth: refHijri.month,
      referenceDate: cleanRef,
      days: days,
    );
  }

  /// Returns a reference DateTime for the previous Hijri month.
  DateTime getPreviousMonthReference({
    required DateTime currentReferenceDate,
    int adjustmentDays = 0,
  }) {
    final cleanRef = DateTime(currentReferenceDate.year, currentReferenceDate.month, currentReferenceDate.day, 12);
    final refHijri = HijriDate.fromGregorian(cleanRef, adjustmentDays: adjustmentDays);
    // Day 1 minus 1 day is the last day of the previous Hijri month
    return cleanRef.subtract(Duration(days: refHijri.day));
  }

  /// Returns a reference DateTime for the next Hijri month.
  DateTime getNextMonthReference({
    required DateTime currentReferenceDate,
    int adjustmentDays = 0,
  }) {
    final monthData = getMonthData(referenceDate: currentReferenceDate, adjustmentDays: adjustmentDays);
    // Day 1 plus number of days in month is day 1 of the next Hijri month
    final day1 = monthData.days.first.gregorianDate;
    return DateTime(day1.year, day1.month, day1.day, 12).add(Duration(days: monthData.days.length));
  }
}
