import 'package:adhan_dart/adhan_dart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../services/prayer/prayer_time_service.dart';
import '../../../../services/timezone/timezone_service.dart';

/// Minimal Prayer Timeline Card displaying a 5-point linear timeline
/// and next prayer countdown, with full timezone and unconfigured location handling.
class PrayerTimelineCard extends StatelessWidget {
  const PrayerTimelineCard({
    required this.schedule,
    this.onTap,
    super.key,
  });

  final PrayerSchedule schedule;
  final VoidCallback? onTap;

  String _formatPrayerName(Prayer? prayer, AppLocalizations l10n, bool isArabic) {
    if (prayer == null) {
      return isArabic ? 'الصلاة القادمة' : 'Next Prayer';
    }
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

  String _formatCountdown(DateTime target, String timezoneId, bool isArabic) {
    final nowLocal = TimezoneService.nowInLocation(timezoneId);
    final diff = target.difference(nowLocal);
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

    // Unconfigured state: show prompt to configure location
    if (!schedule.isLocationConfigured) {
      return AppCard(
        onTap: onTap,
        padding: const EdgeInsets.all(AppSpacing.lg),
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.location_on_outlined,
                color: isDark ? AppColors.gold : AppColors.tealPrimary,
                size: 24,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isArabic ? 'تحديد الموقع للمواقيت' : 'Set Location for Prayer Times',
                    style: AppTypography.cardTitle(context).copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isArabic
                        ? 'اضغط لاختيار مدينتك أو تفعيل GPS'
                        : 'Tap to select your city or enable GPS',
                    style: AppTypography.bodySmall(context).copyWith(
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isArabic ? Icons.arrow_back_ios : Icons.arrow_forward_ios,
              size: 14,
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
          ],
        ),
      );
    }

    final locale = Localizations.localeOf(context).languageCode;
    final timeFormatter = DateFormat.jm(locale);

    final prayers = [
      (Prayer.fajr, schedule.fajr),
      (Prayer.dhuhr, schedule.dhuhr),
      (Prayer.asr, schedule.asr),
      (Prayer.maghrib, schedule.maghrib),
      (Prayer.isha, schedule.isha),
    ];

    final nextName = _formatPrayerName(schedule.nextPrayer, l10n, isArabic);
    final countdown = _formatCountdown(schedule.timeForNextPrayer, schedule.timezoneId, isArabic);
    final nowLocal = TimezoneService.nowInLocation(schedule.timezoneId);

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: "Prayer Times" + Next prayer countdown badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.navPrayer,
                style: AppTypography.cardTitle(context),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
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
              final isNext = schedule.nextPrayer == prayer;
              final isPassed = nowLocal.isAfter(time);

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
