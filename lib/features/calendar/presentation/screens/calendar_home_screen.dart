import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/accessibility/accessible_tap_target.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/navigation/app_shell.dart';
import '../../../../core/providers/calendar_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../services/calendar/hijri_calendar_service.dart';
import '../../../../services/calendar/hijri_date.dart';

/// Islamic Hijri Calendar Screen.
///
/// Features:
/// 1. Interactive 29/30-day monthly Hijri calendar grid (WP-4.2).
/// 2. Highlights for White Days (13, 14, 15), Friday prayers, and Islamic occasions.
/// 3. Offline crescent sighting adjustment (-2 to +2 days).
/// 4. Bi-directional month navigation with instant return to "Today".
/// 5. 100% offline, zero network requests, zero analytics.
class CalendarHomeScreen extends ConsumerStatefulWidget {
  const CalendarHomeScreen({super.key});

  @override
  ConsumerState<CalendarHomeScreen> createState() => _CalendarHomeScreenState();
}

class _CalendarHomeScreenState extends ConsumerState<CalendarHomeScreen> {
  static const HijriCalendarService _calendarService = HijriCalendarService();

  late DateTime _referenceDate;
  HijriCalendarDay? _selectedDay;

  static const List<(String, String, String)> _annualOccasions = [
    ('1 Muharram', 'رأس السنة الهجرية', 'Islamic New Year'),
    ('10 Muharram', 'يوم عاشوراء', 'Day of Ashura'),
    ('1 Ramadan', 'بداية شهر رمضان', 'Start of Blessed Ramadan'),
    ('27 Ramadan', 'ليلة القدر (المتحرّاة)', 'Laylat al-Qadr (Sought Night)'),
    ('1 Shawwal', 'عيد الفطر المبارك', 'Eid al-Fitr'),
    ('9 Dhu al-Hijjah', 'يوم عرفة', 'Day of Arafah (Fasting for non-pilgrims)'),
    ('10 Dhu al-Hijjah', 'عيد الأضحى المبارك', 'Eid al-Adha'),
    ('13, 14, 15 Every Month', 'الأيام البيض', 'The White Days (Sunnah Fasting)'),
  ];

  static const List<String> _weekdaysArabic = [
    'السبت',
    'الأحد',
    'الإثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
  ];

  static const List<String> _weekdaysEnglish = [
    'Sat',
    'Sun',
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
  ];

  @override
  void initState() {
    super.initState();
    _referenceDate = DateTime.now();
  }

  void _goToPreviousMonth(int adjustment) {
    setState(() {
      _referenceDate = _calendarService.getPreviousMonthReference(
        currentReferenceDate: _referenceDate,
        adjustmentDays: adjustment,
      );
      _selectedDay = null;
    });
  }

  void _goToNextMonth(int adjustment) {
    setState(() {
      _referenceDate = _calendarService.getNextMonthReference(
        currentReferenceDate: _referenceDate,
        adjustmentDays: adjustment,
      );
      _selectedDay = null;
    });
  }

  void _goToToday() {
    setState(() {
      _referenceDate = DateTime.now();
      _selectedDay = null;
    });
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final localeCode = Localizations.localeOf(context).languageCode;
    final isArabic = localeCode.startsWith('ar');

    final adjustment = ref.watch(crescentAdjustmentProvider);
    final monthData = _calendarService.getMonthData(
      referenceDate: _referenceDate,
      adjustmentDays: adjustment,
    );

    final today = DateTime.now();
    final todayHijri = HijriDate.fromGregorian(today, adjustmentDays: adjustment);
    final isCurrentMonth = todayHijri.month == monthData.hijriMonth && todayHijri.year == monthData.hijriYear;

    // Default selected day to today if in current month, otherwise first day
    final effectiveSelectedDay = _selectedDay ??
        (isCurrentMonth
            ? monthData.days.firstWhere(
                (d) => _isSameDay(d.gregorianDate, today),
                orElse: () => monthData.days.first,
              )
            : monthData.days.first);

    return Scaffold(
      appBar: NoorAppBar(
        title: Text(l10n.navCalendar),
        showSettings: true,
        actions: [
          AccessibleTapTarget(
            semanticLabel: isArabic ? 'مركز الصيام ورمضان' : 'Fasting & Ramadan Hub',
            onTap: () => context.push('/ramadan'),
            child: const Icon(Icons.nights_stay_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          // 1. Current Date Banner
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            backgroundColor: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      todayHijri.format(localeCode),
                      style: AppTypography.titleMedium(context).copyWith(
                        color: isDark ? AppColors.gold : AppColors.tealPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isArabic
                          ? '${today.day}/${today.month}/${today.year} م'
                          : '${today.day}-${today.month}-${today.year} AD',
                      style: AppTypography.caption(context),
                    ),
                  ],
                ),
                if (!isCurrentMonth)
                  AccessibleTapTarget(
                    semanticLabel: isArabic ? 'العودة لليوم' : 'Return to today',
                    onTap: _goToToday,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        visualDensity: VisualDensity.compact,
                      ),
                      onPressed: _goToToday,
                      icon: const Icon(Icons.today, size: 16),
                      label: Text(isArabic ? 'اليوم' : 'Today'),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // 2. Crescent Adjustment Bar
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                Icon(
                  Icons.brightness_3_outlined,
                  size: 20,
                  color: isDark ? AppColors.gold : AppColors.tealPrimary,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isArabic ? 'رؤية الهلال:' : 'Crescent Sighting:',
                        style: AppTypography.bodySmall(context).copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        adjustment == 0
                            ? (isArabic ? 'حساب فلكي تقويمي' : 'Astronomical Tabular')
                            : (isArabic
                                ? '${adjustment > 0 ? "+$adjustment" : adjustment} يوم'
                                : '${adjustment > 0 ? "+$adjustment" : adjustment} day(s)'),
                        style: AppTypography.caption(context).copyWith(fontSize: 10),
                      ),
                    ],
                  ),
                ),
                Wrap(
                  spacing: 4,
                  children: [-2, -1, 0, 1, 2].map((days) {
                    final isSelected = adjustment == days;
                    return InkWell(
                      onTap: () {
                        ref.read(crescentAdjustmentProvider.notifier).setAdjustment(days);
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                              : (isDark ? Colors.white12 : Colors.grey.shade200),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          days > 0 ? '+$days' : '$days',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            color: isSelected
                                ? (isDark ? Colors.black : Colors.white)
                                : (isDark ? Colors.white70 : Colors.black87),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // 3. Month Navigation Header
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AccessibleTapTarget(
                  semanticLabel: isArabic ? 'الشهر السابق' : 'Previous month',
                  onTap: () => _goToPreviousMonth(adjustment),
                  child: IconButton(
                    icon: Icon(isArabic ? Icons.chevron_right : Icons.chevron_left),
                    onPressed: () => _goToPreviousMonth(adjustment),
                  ),
                ),
                Column(
                  children: [
                    Text(
                      '${isArabic ? monthData.monthNameArabic : monthData.monthNameEnglish} ${monthData.hijriYear} ${isArabic ? "هـ" : "AH"}',
                      style: AppTypography.titleMedium(context).copyWith(
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.gold : AppColors.tealPrimary,
                      ),
                    ),
                    Text(
                      '${monthData.days.first.gregorianDate.day}/${monthData.days.first.gregorianDate.month} — ${monthData.days.last.gregorianDate.day}/${monthData.days.last.gregorianDate.month}/${monthData.days.last.gregorianDate.year}',
                      style: AppTypography.caption(context).copyWith(fontSize: 10),
                    ),
                  ],
                ),
                AccessibleTapTarget(
                  semanticLabel: isArabic ? 'الشهر التالي' : 'Next month',
                  onTap: () => _goToNextMonth(adjustment),
                  child: IconButton(
                    icon: Icon(isArabic ? Icons.chevron_left : Icons.chevron_right),
                    onPressed: () => _goToNextMonth(adjustment),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.sm),

          // 4. Monthly Grid Card
          AppCard(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                // Weekday Header
                Row(
                  children: List.generate(7, (colIndex) {
                    final name = isArabic ? _weekdaysArabic[colIndex] : _weekdaysEnglish[colIndex];
                    final isColFriday = colIndex == 6; // Friday is 7th in Sat-first week
                    return Expanded(
                      child: Center(
                        child: Text(
                          name,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: isColFriday
                                ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                                : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 8),
                const Divider(height: 1),
                const SizedBox(height: 8),

                // Calendar Days Grid (7 columns)
                _buildCalendarGrid(
                  context: context,
                  monthData: monthData,
                  selectedDay: effectiveSelectedDay,
                  today: today,
                  isDark: isDark,
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // 5. Selected Day Detail Card
          _buildSelectedDayCard(
            context: context,
            day: effectiveSelectedDay,
            isArabic: isArabic,
            isDark: isDark,
          ),

          const SizedBox(height: AppSpacing.lg),

          // 6. Annual Occasions & Observances List
          Text(
            isArabic ? 'المناسبات والأيام المباركة' : 'Blessed Occasions & Observances',
            style: AppTypography.cardTitle(context),
          ),
          const SizedBox(height: AppSpacing.sm),

          ...List.generate(_annualOccasions.length, (index) {
            final occ = _annualOccasions[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.star_outline,
                        size: 18,
                        color: isDark ? AppColors.gold : AppColors.tealPrimary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isArabic ? occ.$2 : occ.$3,
                            style: AppTypography.titleMedium(context),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            occ.$1,
                            style: AppTypography.caption(context).copyWith(
                              color: isDark ? AppColors.gold : AppColors.goldMuted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildCalendarGrid({
    required BuildContext context,
    required HijriCalendarMonthData monthData,
    required HijriCalendarDay selectedDay,
    required DateTime today,
    required bool isDark,
  }) {
    final offset = monthData.firstDayWeekdayOffset;
    final totalCells = offset + monthData.days.length;
    final rowCount = (totalCells / 7).ceil();

    return Column(
      children: List.generate(rowCount, (rowIndex) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 2.0),
          child: Row(
            children: List.generate(7, (colIndex) {
              final cellIndex = rowIndex * 7 + colIndex;
              final dayIndex = cellIndex - offset;

              if (dayIndex < 0 || dayIndex >= monthData.days.length) {
                return const Expanded(child: SizedBox(height: 48));
              }

              final day = monthData.days[dayIndex];
              final isToday = _isSameDay(day.gregorianDate, today);
              final isSelected = day.hijriDay == selectedDay.hijriDay;
              final isWhiteDay = day.isWhiteDay;
              final isFriday = day.isFriday;
              final hasOccasion = day.occasion != null;

              return Expanded(
                child: AccessibleTapTarget(
                  key: Key('hijri_day_${day.hijriDay}'),
                  semanticLabel: 'Hijri day ${day.hijriDay}',
                  onTap: () => setState(() => _selectedDay = day),
                  child: Container(
                    height: 48,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? (isDark
                                ? AppColors.gold.withValues(alpha: 0.25)
                                : AppColors.tealPrimary.withValues(alpha: 0.15))
                            : isToday
                                ? (isDark ? Colors.white12 : Colors.grey.shade100)
                                : isWhiteDay
                                    ? (isDark
                                        ? AppColors.gold.withValues(alpha: 0.1)
                                        : const Color(0xFFFFF9E6))
                                    : null,
                        borderRadius: BorderRadius.circular(8),
                        border: isSelected
                            ? Border.all(
                                color: isDark ? AppColors.gold : AppColors.tealPrimary,
                                width: 1.5,
                              )
                            : isToday
                                ? Border.all(
                                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                                    width: 1,
                                  )
                                : null,
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '${day.hijriDay}',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: isSelected || isToday || isWhiteDay
                                      ? FontWeight.bold
                                      : FontWeight.w500,
                                  color: isFriday
                                      ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                                      : (isDark ? Colors.white : Colors.black87),
                                ),
                              ),
                              Text(
                                '${day.gregorianDate.day}',
                                style: TextStyle(
                                  fontSize: 9,
                                  color: isDark ? Colors.white54 : Colors.black54,
                                ),
                              ),
                            ],
                          ),
                          if (hasOccasion)
                            Positioned(
                              top: 2,
                              right: 2,
                              child: Container(
                                width: 5,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: isDark ? AppColors.gold : AppColors.tealPrimary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          if (isWhiteDay)
                            Positioned(
                              bottom: 2,
                              child: Container(
                                width: 4,
                                height: 4,
                                decoration: const BoxDecoration(
                                  color: AppColors.gold,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
              );
            }),
          ),
        );
      }),
    );
  }

  Widget _buildSelectedDayCard({
    required BuildContext context,
    required HijriCalendarDay day,
    required bool isArabic,
    required bool isDark,
  }) {
    final hijri = HijriDate(year: day.hijriYear, month: day.hijriMonth, day: day.hijriDay);
    final occasion = day.occasion;

    return AppCard(
      padding: const EdgeInsets.all(14),
      borderColor: isDark ? AppColors.gold.withValues(alpha: 0.4) : AppColors.tealPrimary.withValues(alpha: 0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                hijri.format(isArabic ? 'ar' : 'en'),
                style: AppTypography.titleMedium(context).copyWith(
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.gold : AppColors.tealPrimary,
                ),
              ),
              Text(
                '${day.gregorianDate.day}/${day.gregorianDate.month}/${day.gregorianDate.year} م',
                style: AppTypography.caption(context),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              if (day.isFriday)
                _buildBadge(
                  label: isArabic ? 'يوم الجمعة المبارك' : 'Blessed Friday',
                  color: isDark ? AppColors.gold : AppColors.tealPrimary,
                  isDark: isDark,
                ),
              if (day.isWhiteDay)
                _buildBadge(
                  label: isArabic ? 'الأيام البيض (صيام مسنون)' : 'White Day (Sunnah Fast)',
                  color: AppColors.gold,
                  isDark: isDark,
                ),
              if (occasion != null)
                _buildBadge(
                  label: isArabic ? occasion.arabic : occasion.english,
                  color: occasion.isHoliday ? Colors.deepOrange : AppColors.tealPrimary,
                  isDark: isDark,
                ),
            ],
          ),
          if (day.hijriMonth == 9 ||
              day.isWhiteDay ||
              (occasion != null &&
                  (occasion.arabic.contains('رمضان') ||
                      occasion.arabic.contains('عرفة') ||
                      occasion.arabic.contains('عاشوراء')))) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => context.push('/ramadan'),
                icon: const Icon(Icons.nights_stay_outlined, size: 16),
                label: Text(
                  isArabic ? 'فتح مركز الصيام ورمضان' : 'Open Fasting & Ramadan Hub',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBadge({
    required String label,
    required Color color,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.5), width: 1),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: isDark && color == AppColors.tealPrimary ? AppColors.tealPrimaryDark : color,
        ),
      ),
    );
  }
}
