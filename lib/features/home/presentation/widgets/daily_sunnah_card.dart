import 'package:flutter/material.dart';

import '../../../../core/accessibility/accessible_tap_target.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';

/// Daily Sunnah Reflection Card for the Home screen.
///
/// Features a verified Hadith snippet with full attribution.
/// Offers a non-gamified contemplation reflection toggle with zero streaks,
/// zero points, and zero psychological pressure.
class DailySunnahCard extends StatefulWidget {
  const DailySunnahCard({
    this.arabicText = 'تَبَسُّمُكَ فِي وَجْهِ أَخِيكَ لَكَ صَدَقَةٌ',
    this.englishText = 'Smiling in the face of your brother is an act of charity.',
    this.attribution = 'Jami` at-Tirmidhi 1956 (Sahih)',
    super.key,
  });

  final String arabicText;
  final String englishText;
  final String attribution;

  @override
  State<DailySunnahCard> createState() => _DailySunnahCardState();
}

class _DailySunnahCardState extends State<DailySunnahCard> {
  bool _reflected = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppCard(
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
                    Icons.auto_awesome,
                    size: 20,
                    color: isDark ? AppColors.gold : AppColors.goldMuted,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    l10n.dailySunnah,
                    style: AppTypography.cardTitle(context),
                  ),
                ],
              ),
              AccessibleTapTarget(
                semanticLabel: _reflected ? 'Reflected today' : 'Reflect on Sunnah',
                onTap: () => setState(() => _reflected = !_reflected),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _reflected ? Icons.check_circle : Icons.radio_button_unchecked,
                      size: 20,
                      color: _reflected
                          ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                          : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _reflected ? (isArabic ? 'تم التأمل' : 'Reflected') : l10n.reflectDone,
                      style: AppTypography.caption(context).copyWith(
                        color: _reflected
                            ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                            : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                        fontWeight: _reflected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            widget.arabicText,
            style: AppTypography.hadithArabic(context),
            textDirection: TextDirection.rtl,
          ),
          if (!isArabic) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              widget.englishText,
              style: AppTypography.bodyMedium(context).copyWith(
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          Text(
            widget.attribution,
            style: AppTypography.caption(context).copyWith(
              color: isDark ? AppColors.gold : AppColors.goldMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
