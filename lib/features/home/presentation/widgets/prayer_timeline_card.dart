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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');

    // Unconfigured state: show prompt to configure location
    if (!schedule.isLocationConfigured) {
      return AppCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.accentSubtle(context),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.accentBorder(context),
                ),
              ),
              child: Center(
                child: Icon(
                  Icons.location_on_rounded,
                  color: AppColors.accent(context),
                  size: 22,
                ),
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
                      color: AppColors.textSecondary(context),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isArabic ? Icons.arrow_back_ios : Icons.arrow_forward_ios,
              size: 14,
              color: AppColors.textSecondary(context),
            ),
          ],
        ),
      );
    }

    final locale = Localizations.localeOf(context).languageCode;
    final timeFormatter = DateFormat.jm(locale);

    final prayers = [
      (Prayer.fajr, schedule.fajr),
      (Prayer.sunrise, schedule.sunrise),
      (Prayer.dhuhr, schedule.dhuhr),
      (Prayer.asr, schedule.asr),
      (Prayer.maghrib, schedule.maghrib),
      (Prayer.isha, schedule.isha),
    ];

    final nextName = _formatPrayerName(schedule.nextPrayer, l10n, isArabic);
    final nowLocal = TimezoneService.nowInLocation(schedule.timezoneId);
    final nextTime = schedule.timeForNextPrayer;
    final diff = nextTime.difference(nowLocal);
    final hours = diff.inHours.clamp(0, 99);
    final minutes = (diff.inMinutes % 60).clamp(0, 59);
    final countdownFormatted = diff.isNegative
        ? (isArabic ? 'الآن' : 'Now')
        : '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1D2D4A),
              Color(0xFF263D69),
              Color(0xFF475CF5),
            ],
            stops: [0.0, 0.57, 1.0],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1D2D4A).withValues(alpha: 0.22),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // Ambient subtle rings
            Positioned(
              left: -40,
              top: -50,
              child: Container(
                width: 170,
                height: 170,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.12),
                    width: 1.5,
                  ),
                ),
              ),
            ),
            Positioned(
              left: -20,
              top: -30,
              child: Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.06),
                    width: 1,
                  ),
                ),
              ),
            ),

            // Card Content
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top Row: Next Prayer label + Live Countdown badge
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isArabic ? 'الصلاة القادمة' : 'Next Prayer',
                        style: const TextStyle(
                          color: Color(0xFFD2DCF6),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.mintAccent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          isArabic ? 'مباشر · الوقت المتبقي' : 'Live · Remaining',
                          style: const TextStyle(
                            color: Color(0xFF133849),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Main Row: Next prayer name & time + Remaining Countdown
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            nextName,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            timeFormatter.format(nextTime),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFFCFDBF2),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            isArabic ? 'المتبقي' : 'Remaining',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFFDCE6FF),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            countdownFormatted,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // 6 Prayer Times Row
                  Container(
                    padding: const EdgeInsets.only(top: 12),
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(
                          color: Colors.white.withValues(alpha: 0.15),
                          width: 1,
                        ),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: prayers.map((item) {
                        final prayer = item.$1;
                        final time = item.$2;
                        final isNext = schedule.nextPrayer == prayer;

                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _formatPrayerName(prayer, l10n, isArabic),
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: isNext ? FontWeight.bold : FontWeight.normal,
                                color: isNext ? Colors.white : const Color(0xFFC8D2E6),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Container(
                              padding: isNext
                                  ? const EdgeInsets.symmetric(horizontal: 5, vertical: 2)
                                  : EdgeInsets.zero,
                              decoration: isNext
                                  ? BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(6),
                                    )
                                  : null,
                              child: Text(
                                timeFormatter.format(time),
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
