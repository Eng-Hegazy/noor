import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../services/prayer/prayer_time_service.dart';

/// An expandable card displaying verified Sunnah and astronomical prayer timings:
/// - Duha (Forenoon / Ishraq)
/// - Islamic Midnight (Nisf al-Layl)
/// - Last Third of the Night (Thuluth al-Layl al-Akhir)
class AstronomicalTimesCard extends StatefulWidget {
  const AstronomicalTimesCard({
    super.key,
    required this.schedule,
  });

  final PrayerSchedule schedule;

  @override
  State<AstronomicalTimesCard> createState() => _AstronomicalTimesCardState();
}

class _AstronomicalTimesCardState extends State<AstronomicalTimesCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final locale = Localizations.localeOf(context).languageCode;
    final timeFormatter = DateFormat.jm(locale);

    final sched = widget.schedule;
    if (!sched.isLocationConfigured) {
      return const SizedBox.shrink();
    }

    final duhaText = '${timeFormatter.format(sched.duhaStart)} – ${timeFormatter.format(sched.duhaEnd)}';
    final midnightText = timeFormatter.format(sched.islamicMidnight);
    final lastThirdText = '${timeFormatter.format(sched.lastThirdStart)} – ${timeFormatter.format(sched.lastThirdEnd)}';

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.nights_stay_outlined,
                      size: 20,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      isArabic ? 'أوقات النوافل والفلك الشرعي' : 'Astronomical & Sunnah Times',
                      style: AppTypography.titleMedium(context).copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Icon(
                  _isExpanded ? Icons.expand_less : Icons.expand_more,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                ),
              ],
            ),
          ),
          if (_isExpanded) ...[
            const SizedBox(height: AppSpacing.md),
            Divider(
              height: 1,
              color: isDark ? AppColors.darkDivider : AppColors.lightDivider,
            ),
            const SizedBox(height: AppSpacing.sm),

            // Duha
            _buildTimeRow(
              context: context,
              icon: Icons.wb_sunny_outlined,
              title: isArabic ? 'وقت صلاة الضحى' : 'Duha (Forenoon)',
              timeText: duhaText,
              explanation: isArabic
                  ? 'يبدأ بعد الشروق بربع ساعة وينتهي قبيل أذان الظهر بعشر دقائق'
                  : 'Begins ~20m after sunrise until ~15m before Dhuhr',
              isDark: isDark,
            ),

            const SizedBox(height: AppSpacing.sm),

            // Islamic Midnight
            _buildTimeRow(
              context: context,
              icon: Icons.bedtime_outlined,
              title: isArabic ? 'منتصف الليل الشرعي' : 'Islamic Midnight',
              timeText: midnightText,
              explanation: isArabic
                  ? 'منتصف الوقت بين أذان المغرب وأذان الفجر (نهاية وقت العشاء المختار)'
                  : 'Halfway between Maghrib and Fajr (preferred Isha limit)',
              isDark: isDark,
            ),

            const SizedBox(height: AppSpacing.sm),

            // Last Third of the Night
            _buildTimeRow(
              context: context,
              icon: Icons.star_border_purple500_outlined,
              title: isArabic ? 'الثلث الأخير من الليل' : 'Last Third of Night',
              timeText: lastThirdText,
              explanation: isArabic
                  ? 'أفضل أوقات قيام الليل، وصلاة التهجد، والاستغفار بالأسحار'
                  : 'Optimal time for Tahajjud prayer and seeking forgiveness',
              isDark: isDark,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTimeRow({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String timeText,
    required String explanation,
    required bool isDark,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 16,
                color: isDark ? AppColors.gold : AppColors.tealPrimary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.bodyMedium(context).copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                timeText,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: isDark ? AppColors.gold : AppColors.tealPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 24),
            child: Text(
              explanation,
              style: AppTypography.caption(context).copyWith(
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
