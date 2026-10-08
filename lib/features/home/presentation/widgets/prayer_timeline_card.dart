import 'package:adhan_dart/adhan_dart.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../services/prayer/prayer_time_service.dart';

/// Minimal linear 5-point prayer timeline card for the Home screen.
///
/// Displays Fajr, Dhuhr, Asr, Maghrib, and Isha horizontally, highlights
/// the upcoming prayer, and shows a countdown badge.
/// Zero decorative noise, zero animations, 1-tap navigation to full prayer view.
class PrayerTimelineCard extends StatelessWidget {
  const PrayerTimelineCard({
    this.schedule,
    this.onTap,
    super.key,
  });

  final PrayerSchedule? schedule;
  final VoidCallback? onTap;

  PrayerSchedule _getEffectiveSchedule() {
    if (schedule != null) return schedule!;
    // Default fallback coordinates: Makkah al-Mukarramah
    final service = PrayerTimeService();
    return service.calculateSchedule(
      latitude: 21.4225,
      longitude: 39.8262,
      date: DateTime.now(),
      calculationMethod: 'umm_al_qura',
    );
  }

  String _formatPrayerName(Prayer prayer, AppLocalizations l10n, bool isArabic) {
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
    }
  }

  String _formatCountdown(DateTime target, bool isArabic) {
    final now = DateTime.now();
    final diff = target.difference(now);
    if (diff.isNegative) return isArabic ? 'الآن' : 'Now';

    final hours = diff.inHours;
    final minutes = diff.inMinutes % 60;
    if (hours > 0) {
      return isArabic ? 'خلال $hours س $minutes د' : 'In ${hours}h ${minutes}m';
    } else {
      return isArabic ? 'خلال $minutes د' : 'In ${minutes}m';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sched = _getEffectiveSchedule();

    final timeFormatter = DateFormat.jm(Localizations.localeOf(context).languageCode);

    final prayers = [
      (Prayer.fajr, sched.fajr),
      (Prayer.dhuhr, sched.dhuhr),
      (Prayer.asr, sched.asr),
      (Prayer.maghrib, sched.maghrib),
      (Prayer.isha, sched.isha),
    ];

    final nextName = _formatPrayerName(sched.nextPrayer, l10n, isArabic);
    final countdown = _formatCountdown(sched.timeForNextPrayer, isArabic);

    return AppCard(
      onTap: onTap ?? () => context.go('/prayer'),
      padding: AppSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.access_time_filled,
                    size: 20,
                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    l10n.navPrayer,
                    style: AppTypography.cardTitle(context),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkSurfaceSubtle
                      : AppColors.lightSurfaceSubtle,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: Text(
                  '$nextName • $countdown',
                  style: AppTypography.caption(context).copyWith(
                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          // 5-point linear prayer timeline
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: prayers.map((item) {
              final prayer = item.$1;
              final time = item.$2;
              final isNext = sched.nextPrayer == prayer;
              final isPassed = DateTime.now().isAfter(time);

              Color dotColor;
              if (isNext) {
                dotColor = isDark ? AppColors.gold : AppColors.goldMuted;
              } else if (isPassed) {
                dotColor = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
              } else {
                dotColor = isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder;
              }

              return Expanded(
                child: Column(
                  children: [
                    Text(
                      _formatPrayerName(prayer, l10n, isArabic),
                      style: AppTypography.caption(context).copyWith(
                        fontWeight: isNext ? FontWeight.bold : FontWeight.normal,
                        color: isNext
                            ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                            : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: isNext ? 12 : 8,
                      height: isNext ? 12 : 8,
                      decoration: BoxDecoration(
                        color: dotColor,
                        shape: BoxShape.circle,
                        border: isNext
                            ? Border.all(
                                color: isDark ? AppColors.tealPrimary : AppColors.lightBackground,
                                width: 2,
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      timeFormatter.format(time),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: isNext ? FontWeight.w600 : FontWeight.normal,
                        color: isNext
                            ? (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary)
                            : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(growable: false),
          ),
        ],
      ),
    );
  }
}
