import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/accessibility/accessible_tap_target.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../services/audio/audio_providers.dart';
import '../../application/quran_audio_controller.dart';
import '../screens/reciters_downloads_screen.dart';

/// Modal bottom sheet allowing users to change the active reciter directly
/// from within the Quran reader experience, preserving active Surah & Ayah.
Future<void> showReciterSelectorBottomSheet(
  BuildContext context,
  WidgetRef ref, {
  bool requireAyahSupport = false,
}) async {
  final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final audioProv = ref.read(audioProvider);
  var reciters = await audioProv.getAvailableReciters();
  if (requireAyahSupport) {
    reciters = reciters.where((r) => r.supportsAyahPlayback).toList();
  }

  if (!context.mounted) return;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusLg)),
    ),
    builder: (modalCtx) {
      return Consumer(
        builder: (context, ref, _) {
          final currentAudioState = ref.watch(quranAudioControllerProvider);

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Drag handle
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: AppSpacing.md),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white24 : Colors.black26,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),

                  // Header with title and Downloads shortcut
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.record_voice_over_outlined,
                            size: 22,
                            color: isDark ? AppColors.gold : AppColors.tealPrimary,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            isArabic ? 'اختيار القارئ' : 'Select Reciter',
                            style: AppTypography.cardTitle(context).copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      TextButton.icon(
                        onPressed: () {
                          Navigator.of(modalCtx).pop();
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const RecitersDownloadsScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.download_rounded, size: 18),
                        label: Text(
                          isArabic ? 'إدارة التنزيلات' : 'Downloads',
                          style: const TextStyle(fontSize: 13),
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: isDark ? AppColors.gold : AppColors.tealPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),

                  Text(
                    isArabic
                        ? 'تغيير القارئ فوري مع الاحتفاظ بالآية الحالية واستمرار التلاوة'
                        : 'Switching reciter preserves current verse and continues playback smoothly',
                    style: AppTypography.caption(context).copyWith(
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Scrollable reciter list to completely prevent bottom overflow
                  Flexible(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(context).size.height * 0.60,
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: reciters.length,
                        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
                        itemBuilder: (context, index) {
                          final reciter = reciters[index];
                          final isSelected = currentAudioState.reciterId == reciter.id;

                          return AccessibleTapTarget(
                            semanticLabel: isArabic ? reciter.nameArabic : reciter.name,
                            onTap: () async {
                              await ref
                                  .read(quranAudioControllerProvider.notifier)
                                  .switchReciter(
                                    reciter.id,
                                    reciter.name,
                                    reciter.nameArabic,
                                  );
                              try {
                                final prefs = await SharedPreferences.getInstance();
                                await prefs.setString('default_reciter_id', reciter.id);
                              } catch (_) {}
                              if (modalCtx.mounted) {
                                Navigator.of(modalCtx).pop();
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? (isDark
                                        ? AppColors.darkSurfaceSubtle
                                        : AppColors.lightSurfaceSubtle)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                                border: Border.all(
                                  color: isSelected
                                      ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                                      : (isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder),
                                  width: isSelected ? 1.8 : 1.0,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    isSelected
                                        ? Icons.radio_button_checked
                                        : Icons.radio_button_unchecked,
                                    color: isSelected
                                        ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                                        : (isDark
                                            ? AppColors.darkTextSecondary
                                            : AppColors.lightTextSecondary),
                                    size: 22,
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          isArabic ? reciter.nameArabic : reciter.name,
                                          style: AppTypography.bodyMedium(context).copyWith(
                                            fontWeight:
                                                isSelected ? FontWeight.bold : FontWeight.normal,
                                            color: isSelected
                                              ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                                              : null,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          isArabic
                                              ? 'رواية حفص عن عاصم • جودة عالية (${reciter.quality})'
                                              : 'Hafs an Asim • High Quality (${reciter.quality})',
                                          style: AppTypography.caption(context).copyWith(
                                            color: isDark
                                                ? AppColors.darkTextSecondary
                                                : AppColors.lightTextSecondary,
                                            fontSize: 12,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Wrap(
                                          spacing: 6,
                                          runSpacing: 4,
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: (reciter.supportsAyahPlayback ? Colors.green : Colors.amber).withValues(alpha: 0.15),
                                                borderRadius: BorderRadius.circular(4),
                                                border: Border.all(color: (reciter.supportsAyahPlayback ? Colors.green : Colors.amber).withValues(alpha: 0.3)),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(reciter.supportsAyahPlayback ? Icons.check_circle_outline : Icons.info_outline, size: 10, color: (reciter.supportsAyahPlayback ? Colors.green : Colors.amber)),
                                                  const SizedBox(width: 3),
                                                  Text(
                                                    isArabic ? (reciter.supportsAyahPlayback ? 'تلاوة آية بآية وترديد تعليمي' : 'تلاوة سور كاملة فقط') : (reciter.supportsAyahPlayback ? 'Ayah-by-Ayah & Repetition' : 'Full Surahs Only'),
                                                    style: TextStyle(
                                                      fontSize: 10,
                                                      fontWeight: FontWeight.bold,
                                                      color: reciter.supportsAyahPlayback ? Colors.green : Colors.amber,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.15),
                                                borderRadius: BorderRadius.circular(4),
                                                border: Border.all(
                                                  color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.3),
                                                ),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    Icons.all_inclusive_rounded,
                                                    size: 10,
                                                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                                                  ),
                                                  const SizedBox(width: 3),
                                                  Text(
                                                    isArabic
                                                        ? (reciter.isPartialCollection ? 'مجموعة مختارة' : 'المصحف المرتل كاملاً')
                                                        : (reciter.isPartialCollection ? 'Selected Surahs' : 'Complete Murattal Collection'),
                                                    style: TextStyle(
                                                      fontSize: 10,
                                                      fontWeight: FontWeight.bold,
                                                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (isSelected)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: (isDark ? AppColors.gold : AppColors.tealPrimary)
                                            .withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        isArabic ? 'النشط' : 'Active',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: isDark ? AppColors.gold : AppColors.tealPrimary,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
