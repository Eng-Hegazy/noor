/// Pure offline, deterministic Islamic Hijri date calculation.
///
/// Implements the astronomical tabular algorithm with support for
/// user-configurable manual day adjustments (+/- 1-2 days) to match
/// local moon-sighting. Zero network calls or external dependencies.
class HijriDate {
  const HijriDate({
    required this.year,
    required this.month,
    required this.day,
  });

  final int year;
  final int month;
  final int day;

  static const List<String> monthsArabic = [
    'محرم',
    'صفر',
    'ربيع الأول',
    'ربيع الآخر',
    'جمادى الأولى',
    'جمادى الآخرة',
    'رجب',
    'شعبان',
    'رمضان',
    'شوال',
    'ذو القعدة',
    'ذو الحجة',
  ];

  static const List<String> monthsEnglish = [
    'Muharram',
    'Safar',
    "Rabi' al-Awwal",
    "Rabi' al-Thani",
    'Jumada al-Awwal',
    'Jumada al-Thani',
    'Rajab',
    "Sha'ban",
    'Ramadan',
    'Shawwal',
    "Dhu al-Qi'dah",
    'Dhu al-Hijjah',
  ];

  /// Converts a Gregorian [DateTime] into a [HijriDate], with optional [adjustmentDays].
  static HijriDate fromGregorian(DateTime date, {int adjustmentDays = 0}) {
    final adjusted = date.add(Duration(days: adjustmentDays));
    int y = adjusted.year;
    int m = adjusted.month;
    final int d = adjusted.day;

    if (m < 3) {
      y -= 1;
      m += 12;
    }

    final int a = (y / 100).floor();
    final int b = 2 - a + (a / 4).floor();
    final int jd = (365.25 * (y + 4716)).floor() + (30.6001 * (m + 1)).floor() + d + b - 1524;

    int l = jd - 1948440 + 10632;
    final int n = ((l - 1) / 10631).floor();
    l = l - 10631 * n + 354;
    final int j = (((10985 - l) / 5316).floor()) * (((50 * l) / 17719).floor()) +
        ((l / 5670).floor()) * (((43 * l) / 15238).floor());
    l = l -
        (((30 - j) / 15).floor()) * (((17719 * j) / 50).floor()) -
        ((j / 16).floor()) * (((15238 * j) / 43).floor()) +
        29;
    final int month = ((24 * l) / 709).floor();
    final int day = l - ((709 * month) / 24).floor();
    final int year = 30 * n + j - 30;

    return HijriDate(
      year: year,
      month: month.clamp(1, 12),
      day: day.clamp(1, 30),
    );
  }

  /// Formats the date with localized month names.
  String format(String localeCode) {
    final isArabic = localeCode.startsWith('ar');
    final monthName = isArabic ? monthsArabic[month - 1] : monthsEnglish[month - 1];
    if (isArabic) {
      return '$day $monthName $year هـ';
    } else {
      return '$day $monthName $year AH';
    }
  }
}
