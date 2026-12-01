import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/ayah_rosette.dart';
import '../../../../data/database/drift/noor_database.dart' as db;
import '../../../../data/models/user_note.dart';
import '../../../../domain/entities/ayah.dart';

/// Renders the Quran in Ayah-by-Ayah Mode (آية بآية).
///
/// Focuses on one ayah at a time with full sacred typography, translation,
/// transliteration, bookmarking, reflections, and accurate non-pretending audio actions.
class AyahByAyahView extends StatelessWidget {
  const AyahByAyahView({
    super.key,
    required this.surah,
    required this.ayahs,
    required this.currentAyahIndex,
    required this.onAyahIndexChanged,
    required this.onPlayAyahAudio,
    required this.onToggleBookmark,
    required this.isBookmarked,
    required this.fontSize,
    required this.isArabic,
    required this.isDark,
    required this.getDisplayArabicText,
    required this.translation,
    required this.showTranslation,
    required this.transliteration,
    required this.showTransliteration,
    required this.userNote,
    required this.onOpenNote,
    required this.onShareAyah,
    required this.onCopyAyah,
  });

  final db.Surah surah;
  final List<Ayah> ayahs;
  final int currentAyahIndex;
  final ValueChanged<int> onAyahIndexChanged;
  final void Function(Ayah ayah) onPlayAyahAudio;
  final void Function(Ayah ayah) onToggleBookmark;
  final bool isBookmarked;
  final double fontSize;
  final bool isArabic;
  final bool isDark;
  final String Function(Ayah ayah) getDisplayArabicText;
  final String? translation;
  final bool showTranslation;
  final String? transliteration;
  final bool showTransliteration;
  final UserNote? userNote;
  final void Function(Ayah ayah) onOpenNote;
  final void Function(Ayah ayah) onShareAyah;
  final void Function(Ayah ayah) onCopyAyah;

  @override
  Widget build(BuildContext context) {
    if (ayahs.isEmpty || currentAyahIndex < 0 || currentAyahIndex >= ayahs.length) {
      return const Center(child: CircularProgressIndicator());
    }

    final ayah = ayahs[currentAyahIndex];
    final displayText = getDisplayArabicText(ayah);
    final isFirst = currentAyahIndex == 0;
    final isLast = currentAyahIndex == ayahs.length - 1;

    return Column(
      children: [
        // Top Ayah Context Bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: (isDark ? AppColors.darkSurface : AppColors.lightSurfaceSubtle).withValues(alpha: 0.6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isArabic
                    ? 'سُـورَةُ ${surah.nameArabic} • الآية ${ayah.ayahNumberInSurah} من ${ayahs.length}'
                    : 'Surah ${surah.nameTransliteration} • Ayah ${ayah.ayahNumberInSurah} of ${ayahs.length}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.gold : AppColors.tealPrimary,
                ),
              ),
              Text(
                isArabic
                    ? 'الجزء ${ayah.juz} • الصفحة ${ayah.page}'
                    : 'Juz ${ayah.juz} • Page ${ayah.page}',
                style: AppTypography.caption(context),
              ),
            ],
          ),
        ),

        // Main Single Ayah Card (Scrollable if translation/notes are long)
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    border: Border.all(
                      color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                      width: 1.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Ayah Rosette & Top Actions
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          AyahRosette(
                            ayahNumber: ayah.ayahNumberInSurah,
                            size: 32,
                          ),
                          Row(
                            children: [
                              IconButton(
                                icon: Icon(
                                  isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                                  color: isBookmarked ? AppColors.gold : null,
                                ),
                                tooltip: isArabic ? 'حفظ الفاصلة' : 'Bookmark Ayah',
                                onPressed: () => onToggleBookmark(ayah),
                              ),
                              IconButton(
                                icon: const Icon(Icons.copy_outlined, size: 20),
                                tooltip: isArabic ? 'نسخ الآية' : 'Copy Ayah',
                                onPressed: () => onCopyAyah(ayah),
                              ),
                              IconButton(
                                icon: const Icon(Icons.palette_outlined, size: 20),
                                tooltip: isArabic ? 'بطاقة مشاركة' : 'Share Card',
                                onPressed: () => onShareAyah(ayah),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Majestic Arabic Uthmani Text
                      Directionality(
                        textDirection: TextDirection.rtl,
                        child: Text(
                          displayText,
                          style: AppTypography.quranVerse(context, fontSize: fontSize + 2).copyWith(
                            fontFamily: 'AmiriQuran',
                            height: 2.3,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Transliteration (if active)
                      if (showTransliteration && transliteration != null && transliteration!.isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: (isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle)
                                .withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            transliteration!,
                            style: AppTypography.caption(context).copyWith(
                              fontStyle: FontStyle.italic,
                              fontSize: 13,
                              height: 1.5,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],

                      // ClearQuran Translation (if active)
                      if (showTranslation && translation != null && translation!.isNotEmpty) ...[
                        const Divider(height: 24, thickness: 0.5),
                        Text(
                          isArabic ? 'معنى الآية (The Clear Quran):' : 'ClearQuran Translation:',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppColors.gold : AppColors.tealPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          translation!,
                          style: AppTypography.translation(context).copyWith(
                            fontSize: 14.5,
                            height: 1.55,
                          ),
                        ),
                      ],

                      // Personal Note / Reflection if exists
                      if (userNote != null) ...[
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.gold.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.gold.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.edit_note, size: 18, color: AppColors.gold),
                                  const SizedBox(width: 6),
                                  Text(
                                    isArabic ? 'خاطرة وتدبر شخصي' : 'Personal Reflection',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      color: AppColors.gold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                userNote!.content,
                                style: const TextStyle(fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Ayah Audio & Reflection Actions Card
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          side: BorderSide(
                            color: isDark ? AppColors.gold : AppColors.tealPrimary,
                          ),
                        ),
                        onPressed: () => onPlayAyahAudio(ayah),
                        icon: Icon(
                          Icons.play_circle_outline,
                          color: isDark ? AppColors.gold : AppColors.tealPrimary,
                        ),
                        label: Text(
                          isArabic ? 'استماع للتلاوة' : 'Audio Recitation',
                          style: TextStyle(
                            color: isDark ? AppColors.gold : AppColors.tealPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          side: BorderSide(
                            color: isDark ? AppColors.gold : AppColors.tealPrimary,
                          ),
                        ),
                        onPressed: () => onOpenNote(ayah),
                        icon: Icon(
                          userNote != null ? Icons.edit_note : Icons.add_comment_outlined,
                          color: isDark ? AppColors.gold : AppColors.tealPrimary,
                        ),
                        label: Text(
                          userNote != null
                              ? (isArabic ? 'تعديل الخاطرة' : 'Edit Reflection')
                              : (isArabic ? 'تدوين خاطرة' : 'Add Reflection'),
                          style: TextStyle(
                            color: isDark ? AppColors.gold : AppColors.tealPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        // Bottom Navigation Bar (Previous, Progress, Next)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
            border: Border(
              top: BorderSide(
                color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Previous Ayah Button
              IconButton.filledTonal(
                icon: Icon(isArabic ? Icons.chevron_right : Icons.chevron_left),
                tooltip: isArabic ? 'الآية السابقة' : 'Previous Ayah',
                onPressed: isFirst ? null : () => onAyahIndexChanged(currentAyahIndex - 1),
              ),

              // Ayah Slider / Counter
              Text(
                '${ayah.ayahNumberInSurah} / ${ayahs.length}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),

              // Next Ayah Button
              IconButton.filledTonal(
                icon: Icon(isArabic ? Icons.chevron_left : Icons.chevron_right),
                tooltip: isArabic ? 'الآية التالية' : 'Next Ayah',
                onPressed: isLast ? null : () => onAyahIndexChanged(currentAyahIndex + 1),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
