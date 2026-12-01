import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/ayah_rosette.dart';
import '../../../../core/widgets/page_boundary_divider.dart';
import '../../../../data/database/drift/noor_database.dart' as db;
import '../../../../domain/entities/ayah.dart';

/// Renders the Quran in an authentic continuous Mushaf-style page layout (Mushaf Mode).
///
/// Ayahs flow naturally together across lines with inline Uthmani Ayah rosettes,
/// page boundary dividers, and traditional surah headers, rather than forcing
/// each verse into an isolated card.
class MushafContinuousView extends StatefulWidget {
  const MushafContinuousView({
    super.key,
    required this.surah,
    required this.ayahs,
    required this.selectedAyahNumber,
    required this.onAyahSelected,
    required this.fontSize,
    required this.isArabic,
    required this.isDark,
    required this.bookmarkedAyahIds,
    required this.getDisplayArabicText,
    required this.translations,
    required this.showTranslation,
    this.header,
    this.scrollController,
  });

  final db.Surah surah;
  final List<Ayah> ayahs;
  final int? selectedAyahNumber;
  final void Function(Ayah ayah) onAyahSelected;
  final double fontSize;
  final bool isArabic;
  final bool isDark;
  final Set<String> bookmarkedAyahIds;
  final String Function(Ayah ayah) getDisplayArabicText;
  final Map<int, String> translations;
  final bool showTranslation;
  final Widget? header;
  final ScrollController? scrollController;

  static const String _basmalaUthmani = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ';

  @override
  State<MushafContinuousView> createState() => _MushafContinuousViewState();
}

class _MushafContinuousViewState extends State<MushafContinuousView> {
  final Map<int, TapGestureRecognizer> _recognizers = {};

  TapGestureRecognizer _getRecognizer(Ayah ayah) {
    var recognizer = _recognizers[ayah.ayahNumberInSurah];
    if (recognizer == null) {
      recognizer = TapGestureRecognizer()
        ..onTap = () => widget.onAyahSelected(ayah);
      _recognizers[ayah.ayahNumberInSurah] = recognizer;
    }
    return recognizer;
  }

  @override
  void dispose() {
    for (final r in _recognizers.values) {
      r.dispose();
    }
    _recognizers.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.ayahs.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    // Group ayahs by Mushaf page for structured continuous reading
    final pageMap = <int, List<Ayah>>{};
    for (final ayah in widget.ayahs) {
      pageMap.putIfAbsent(ayah.page, () => []).add(ayah);
    }
    final sortedPages = pageMap.keys.toList()..sort();

    // Canonical Basmala rule:
    // Surah 1: Basmala IS Verse 1. Header does not show separate Basmala banner.
    // Surah 9 (At-Tawbah): NO Basmala anywhere.
    // Surahs 2..114: Header displays decorative Basmala banner.
    final showBismillahHeader = widget.surah.number != 1 && widget.surah.number != 9;

    return ListView.builder(
      controller: widget.scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: sortedPages.length + 1, // Header + pages
      itemBuilder: (context, index) {
        if (index == 0) {
          return widget.header ?? _buildSurahHeaderBanner(context, showBismillahHeader);
        }

        final pageNumber = sortedPages[index - 1];
        final pageAyahs = pageMap[pageNumber]!;
        final firstAyah = pageAyahs.first;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Page Boundary Header
            if (index > 1)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: PageBoundaryDivider(
                  pageNumber: pageNumber,
                  juzNumber: firstAyah.juz,
                ),
              ),

            // Continuous Mushaf Page Card
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
              decoration: BoxDecoration(
                color: widget.isDark ? AppColors.darkSurface : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                border: Border.all(
                  color: widget.isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                  width: 1.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: widget.isDark ? 0.25 : 0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Page top indicator: Juz & Page
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.isArabic ? 'الجزء ${firstAyah.juz}' : 'Juz ${firstAyah.juz}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: widget.isDark ? AppColors.gold : AppColors.tealPrimary,
                        ),
                      ),
                      Text(
                        widget.isArabic ? 'صفحة $pageNumber' : 'Page $pageNumber',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: widget.isDark ? AppColors.gold : AppColors.tealPrimary,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 18, thickness: 0.5),

                  // Continuous flowing Arabic Uthmani text
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: Text.rich(
                      TextSpan(
                        children: [
                          for (final ayah in pageAyahs) ...[
                            TextSpan(
                              text: '${widget.getDisplayArabicText(ayah)} ',
                              style: AppTypography.quranVerse(context, fontSize: widget.fontSize).copyWith(
                                fontFamily: 'AmiriQuran',
                                height: 2.2,
                                backgroundColor: widget.selectedAyahNumber == ayah.ayahNumberInSurah
                                    ? AppColors.gold.withValues(alpha: 0.25)
                                    : (widget.bookmarkedAyahIds.contains(ayah.contentId)
                                        ? AppColors.gold.withValues(alpha: 0.12)
                                        : null),
                              ),
                              recognizer: _getRecognizer(ayah),
                            ),
                            WidgetSpan(
                              alignment: PlaceholderAlignment.middle,
                              child: GestureDetector(
                                onTap: () => widget.onAyahSelected(ayah),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 2.0),
                                  child: AyahRosette(
                                    ayahNumber: ayah.ayahNumberInSurah,
                                    size: 24,
                                  ),
                                ),
                              ),
                            ),
                            const TextSpan(text: ' '),
                          ],
                        ],
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ),

                  // Optional inline translation section below the continuous page text
                  if (widget.showTranslation) ...[
                    const SizedBox(height: 16),
                    const Divider(height: 20, thickness: 0.5),
                    Text(
                      widget.isArabic ? 'معاني الآيات (The Clear Quran)' : 'Verse Meanings (The Clear Quran)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: widget.isDark ? AppColors.gold : AppColors.tealPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final ayah in pageAyahs)
                      if (widget.translations.containsKey(ayah.ayahNumberInSurah))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: InkWell(
                            onTap: () => widget.onAyahSelected(ayah),
                            borderRadius: BorderRadius.circular(4),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '[${ayah.ayahNumberInSurah}] ',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      color: widget.isDark ? AppColors.gold : AppColors.tealPrimary,
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      widget.translations[ayah.ayahNumberInSurah]!,
                                      style: AppTypography.translation(context).copyWith(
                                        fontSize: 13,
                                        height: 1.45,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSurahHeaderBanner(BuildContext context, bool showBismillah) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: widget.isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(
          color: AppColors.gold.withValues(alpha: 0.6),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Text(
            widget.isArabic ? 'سُـورَةُ ${widget.surah.nameArabic}' : 'Surah ${widget.surah.nameTransliteration}',
            style: AppTypography.headlineMedium(context).copyWith(
              fontFamily: 'AmiriQuran',
              color: widget.isDark ? AppColors.gold : AppColors.tealPrimary,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            widget.isArabic
                ? '${widget.surah.revelationPlace == "meccan" ? "مكية" : "مدنية"} • عدد آياتها ${widget.surah.ayahCount}'
                : '${widget.surah.revelationPlace.toUpperCase()} • ${widget.surah.ayahCount} VERSES',
            style: AppTypography.caption(context).copyWith(
              color: widget.isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
          ),
          if (showBismillah) ...[
            const SizedBox(height: 12),
            const Divider(height: 1, indent: 40, endIndent: 40),
            const SizedBox(height: 12),
            Text(
              MushafContinuousView._basmalaUthmani,
              style: AppTypography.quranVerse(context, fontSize: 22).copyWith(
                fontFamily: 'AmiriQuran',
                color: widget.isDark ? AppColors.gold : AppColors.tealPrimary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
