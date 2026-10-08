import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'ayah_rosette.dart';

/// Subtle spatial-memory page boundary divider in Verse-Flow reading mode.
///
/// Example: `──────── صَفْحَة ٢٩٣ • جُزْء ١٥ ────────`
/// Serves as a quiet spatial reference point to the printed Mushaf without
/// altering natural vertical reflow.
class PageBoundaryDivider extends StatelessWidget {
  const PageBoundaryDivider({
    required this.pageNumber,
    required this.juzNumber,
    super.key,
  });

  final int pageNumber;
  final int juzNumber;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dividerColor = isDark ? AppColors.darkDivider : AppColors.lightDivider;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    final pageStr = isArabic ? AyahRosette.toArabicDigits(pageNumber) : pageNumber.toString();
    final juzStr = isArabic ? AyahRosette.toArabicDigits(juzNumber) : juzNumber.toString();

    final label = isArabic
        ? 'صَفْحَة $pageStr • جُزْء $juzStr'
        : 'PAGE $pageStr • JUZ $juzStr';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      child: Row(
        children: [
          Expanded(child: Divider(color: dividerColor, thickness: 1.0)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Text(
              label,
              style: AppTypography.quranPageMarker(context),
            ),
          ),
          Expanded(child: Divider(color: dividerColor, thickness: 1.0)),
        ],
      ),
    );
  }
}
