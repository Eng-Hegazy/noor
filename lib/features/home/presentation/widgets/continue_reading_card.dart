import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/accessibility/accessible_tap_target.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/ayah_rosette.dart';

/// Continue Reading Card for the Home screen.
///
/// Surfaces the user's active Khatmah / last-read verse with 1-tap resume action.
/// Displays Surah name, Ayah number with geometric rosette, and Juz/Page metadata.
/// Defaults to Surah Al-Fatihah 1:1 when no prior reading position is recorded.
class ContinueReadingCard extends StatelessWidget {
  const ContinueReadingCard({
    this.surahName = 'Al-Fatihah',
    this.surahNameArabic = 'الفاتحة',
    this.surahNumber = 1,
    this.ayahNumber = 1,
    this.juzNumber = 1,
    this.pageNumber = 1,
    this.onResume,
    super.key,
  });

  final String surahName;
  final String surahNameArabic;
  final int surahNumber;
  final int ayahNumber;
  final int juzNumber;
  final int pageNumber;
  final VoidCallback? onResume;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final displayName = isArabic ? 'سورة $surahNameArabic' : 'Surah $surahName';
    final metadataString = isArabic
        ? 'آية $ayahNumber • جزء $juzNumber • صفحة $pageNumber'
        : 'Ayah $ayahNumber • Juz $juzNumber • Page $pageNumber';

    void handleResume() {
      if (onResume != null) {
        onResume!();
      } else {
        context.go('/quran');
      }
    }

    return AppCard(
      onTap: handleResume,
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
                    Icons.menu_book,
                    size: 20,
                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    l10n.navQuran,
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
                  l10n.continueReading,
                  style: AppTypography.caption(context).copyWith(
                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              AyahRosette(
                ayahNumber: ayahNumber,
                size: 42,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      style: AppTypography.cardTitle(context).copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      metadataString,
                      style: AppTypography.bodySmall(context),
                    ),
                  ],
                ),
              ),
              AccessibleTapTarget(
                semanticLabel: l10n.continueReading,
                onTap: handleResume,
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.tealPrimaryDark : AppColors.tealPrimary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
