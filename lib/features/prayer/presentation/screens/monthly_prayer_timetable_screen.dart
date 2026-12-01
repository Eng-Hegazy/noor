import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/navigation/app_shell.dart';
import '../../../../core/providers/database_providers.dart';
import '../../../../core/providers/location_provider.dart';
import '../../../../core/providers/settings_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_state_widget.dart';
import '../../../../services/prayer/prayer_time_service.dart';

/// Full monthly prayer timetable screen with offline calculation and text export.
class MonthlyPrayerTimetableScreen extends ConsumerStatefulWidget {
  const MonthlyPrayerTimetableScreen({super.key});

  @override
  ConsumerState<MonthlyPrayerTimetableScreen> createState() => _MonthlyPrayerTimetableScreenState();
}

class _MonthlyPrayerTimetableScreenState extends ConsumerState<MonthlyPrayerTimetableScreen> {
  late DateTime _selectedMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month, 1);
  }

  void _previousMonth() {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1, 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 1);
    });
  }

  int _daysInMonth(DateTime month) {
    return DateTime(month.year, month.month + 1, 0).day;
  }

  List<PrayerSchedule> _calculateMonthSchedules({
    required double latitude,
    required double longitude,
    required String timezoneId,
    required String method,
    required String madhhab,
    required double manualAdj,
  }) {
    final service = ref.read(prayerTimeServiceProvider);
    final days = _daysInMonth(_selectedMonth);
    final list = <PrayerSchedule>[];

    for (int day = 1; day <= days; day++) {
      final date = DateTime(_selectedMonth.year, _selectedMonth.month, day, 12, 0);
      final sched = service.calculateSchedule(
        latitude: latitude,
        longitude: longitude,
        timezoneId: timezoneId,
        date: date,
        calculationMethod: method,
        madhhab: madhhab,
        manualAdjustmentMinutes: manualAdj,
      );
      list.add(sched);
    }
    return list;
  }

  void _copyMonthScheduleToClipboard(
    BuildContext context,
    String cityName,
    List<PrayerSchedule> schedules,
    bool isArabic,
  ) {
    final monthName = DateFormat('MMMM yyyy', isArabic ? 'ar' : 'en').format(_selectedMonth);
    final timeFmt = DateFormat('HH:mm');

    final buffer = StringBuffer();
    buffer.writeln(
      isArabic
          ? 'جدول مواقيت الصلاة لشهر $monthName - $cityName'
          : 'Prayer Times Timetable for $monthName - $cityName',
    );
    buffer.writeln('----------------------------------------------------');
    buffer.writeln(
      isArabic
          ? 'اليوم | الفجر  | الشروق | الظهر  | العصر  | المغرب | العشاء'
          : 'Day | Fajr  | Shuruk | Dhuhr | Asr   | Maghrib| Isha',
    );
    buffer.writeln('----------------------------------------------------');

    for (int i = 0; i < schedules.length; i++) {
      final s = schedules[i];
      final dayNum = (i + 1).toString().padLeft(2, '0');
      buffer.writeln(
        '$dayNum  | ${timeFmt.format(s.fajr)} | ${timeFmt.format(s.sunrise)}  | ${timeFmt.format(s.dhuhr)} | ${timeFmt.format(s.asr)} | ${timeFmt.format(s.maghrib)}  | ${timeFmt.format(s.isha)}',
      );
    }
    buffer.writeln('----------------------------------------------------');
    buffer.writeln(
      isArabic
          ? 'تم الحساب بواسطة تطبيق نور الرحمن (NOOR) - حساب محلي غير متصل'
          : 'Calculated by Noor Al-Rahman (NOOR) - Offline Local Precision Engine',
    );

    Clipboard.setData(ClipboardData(text: buffer.toString()));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isArabic
              ? 'تم نسخ جدول الشهر بالكامل إلى الحافظة بنجاح 📋'
              : 'Full month timetable copied to clipboard 📋',
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final location = ref.watch(userLocationProvider);
    final settings = ref.watch(appSettingsProvider);

    final monthTitle = DateFormat('MMMM yyyy', isArabic ? 'ar' : 'en').format(_selectedMonth);
    final timeFmt = DateFormat('HH:mm');
    final today = DateTime.now();

    return Scaffold(
      appBar: NoorAppBar(
        title: Text(isArabic ? 'جدول المواقيت الشهري' : 'Monthly Timetable'),
        showSettings: false,
        actions: [
          if (location.isConfigured && location.latitude != null)
            IconButton(
              icon: const Icon(Icons.copy_all_outlined),
              tooltip: isArabic ? 'نسخ جدول الشهر' : 'Copy Timetable',
              onPressed: () {
                final schedules = _calculateMonthSchedules(
                  latitude: location.latitude!,
                  longitude: location.longitude!,
                  timezoneId: location.timezoneId,
                  method: settings.calculationMethod,
                  madhhab: settings.madhhab,
                  manualAdj: settings.manualAdjustmentMinutes,
                );
                _copyMonthScheduleToClipboard(
                  context,
                  location.localizedCity(isArabic),
                  schedules,
                  isArabic,
                );
              },
            ),
        ],
      ),
      body: !location.isConfigured || location.latitude == null || location.longitude == null
          ? AppStateWidget.empty(
              icon: Icons.location_off_outlined,
              title: isArabic ? 'الموقع غير محدد' : 'Location Not Set',
              message: isArabic
                  ? 'يرجى تحديد المدينة أولاً من شاشة الصلاة لحساب الجدول الشهري.'
                  : 'Please set your location on the Prayer screen first to calculate the monthly schedule.',
            )
          : Column(
              children: [
                // Month Selector Bar
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left),
                        onPressed: _previousMonth,
                      ),
                      Column(
                        children: [
                          Text(
                            monthTitle,
                            style: AppTypography.cardTitle(context).copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            location.localizedCity(isArabic),
                            style: AppTypography.caption(context),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_right),
                        onPressed: _nextMonth,
                      ),
                    ],
                  ),
                ),

                // Table Header
                Container(
                  color: (isDark ? AppColors.tealPrimary : AppColors.tealPrimary).withValues(alpha: 0.15),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 32,
                        child: Text(
                          isArabic ? 'اليوم' : 'Day',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          isArabic ? 'الفجر' : 'Fajr',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          isArabic ? 'الشروق' : 'Shuruk',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          isArabic ? 'الظهر' : 'Dhuhr',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          isArabic ? 'العصر' : 'Asr',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          isArabic ? 'المغرب' : 'Maghrib',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          isArabic ? 'العشاء' : 'Isha',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                ),

                // Month Rows
                Expanded(
                  child: Builder(
                    builder: (context) {
                      final schedules = _calculateMonthSchedules(
                        latitude: location.latitude!,
                        longitude: location.longitude!,
                        timezoneId: location.timezoneId,
                        method: settings.calculationMethod,
                        madhhab: settings.madhhab,
                        manualAdj: settings.manualAdjustmentMinutes,
                      );

                      return ListView.separated(
                        itemCount: schedules.length,
                        separatorBuilder: (_, __) => Divider(
                          height: 1,
                          color: isDark ? AppColors.darkDivider : AppColors.lightDivider,
                        ),
                        itemBuilder: (context, index) {
                          final sched = schedules[index];
                          final dayNum = index + 1;
                          final isToday = _selectedMonth.year == today.year &&
                              _selectedMonth.month == today.month &&
                              dayNum == today.day;

                          return Container(
                            color: isToday
                                ? (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.12)
                                : null,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 32,
                                  child: Text(
                                    dayNum.toString(),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontWeight: isToday ? FontWeight.bold : FontWeight.w500,
                                      color: isToday
                                          ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                                          : null,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    timeFmt.format(sched.fajr),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    timeFmt.format(sched.sunrise),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    timeFmt.format(sched.dhuhr),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    timeFmt.format(sched.asr),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    timeFmt.format(sched.maghrib),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    timeFmt.format(sched.isha),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
