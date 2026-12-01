import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/accessibility/accessible_tap_target.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';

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

    final progressPercent = ((pageNumber.clamp(1, 604) / 604) * 100).toInt();

    return AppCard(
      onTap: handleResume,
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
                Icons.menu_book_rounded,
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
                  '${l10n.continueReading} • $metadataString',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary(context),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  displayName,
                  style: AppTypography.cardTitle(context).copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 14.5,
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: pageNumber.clamp(1, 604) / 604,
                    minHeight: 5,
                    backgroundColor: isDark
                        ? AppColors.darkSurfaceSubtle
                        : const Color(0xFFEDF0F5),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.accent(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                '$progressPercent%',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppColors.accent(context),
                ),
              ),
              const SizedBox(height: 4),
              AccessibleTapTarget(
                semanticLabel: l10n.continueReading,
                onTap: handleResume,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.accent(context),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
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
