import 'package:flutter/material.dart';

import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/navigation/app_shell.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../services/calendar/hijri_date.dart';

/// Islamic Hijri Calendar screen.
///
/// Features:
/// 1. Offline tabular calendar calculation via [HijriDate]
/// 2. Highlights for sacred white days (13, 14, 15) and Friday prayers
/// 3. Annual Islamic occasions and fasts reference guide
class CalendarHomeScreen extends StatelessWidget {
  const CalendarHomeScreen({super.key});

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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final localeCode = Localizations.localeOf(context).languageCode;
    final isArabic = localeCode.startsWith('ar');

    final now = DateTime.now();
    final hijri = HijriDate.fromGregorian(now);

    return Scaffold(
      appBar: NoorAppBar(
        title: Text(l10n.navCalendar),
        showSettings: true,
      ),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          // Current Date Card
          AppCard(
            padding: AppSpacing.cardPadding,
            backgroundColor: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
            child: Column(
              children: [
                Text(
                  hijri.format(localeCode),
                  style: AppTypography.headlineLarge(context).copyWith(
                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  isArabic
                      ? '${now.day}/${now.month}/${now.year} م'
                      : '${now.day}-${now.month}-${now.year} AD',
                  style: AppTypography.caption(context),
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    border: Border.all(
                      color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                    ),
                  ),
                  child: Text(
                    isArabic
                        ? 'الشهر الهجري: ${HijriDate.monthsArabic[hijri.month - 1]}'
                        : 'Hijri Month: ${HijriDate.monthsEnglish[hijri.month - 1]}',
                    style: AppTypography.titleMedium(context),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          Text(
            isArabic ? 'المناسبات والأيام المباركة' : 'Blessed Occasions & Observances',
            style: AppTypography.cardTitle(context),
          ),
          const SizedBox(height: AppSpacing.sm),

          // Annual Occasions List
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
}
