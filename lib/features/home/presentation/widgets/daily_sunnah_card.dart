import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/accessibility/accessible_tap_target.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../data/repositories/daily_sunnah_repository.dart';

/// Daily Sunnah Reflection Card for the Home screen.
///
/// Features a verified Hadith snippet with full attribution, date-aware
/// deterministic selection, and user reflection/bookmark/share actions.
class DailySunnahCard extends ConsumerStatefulWidget {
  const DailySunnahCard({
    this.arabicText,
    this.englishText,
    this.attribution,
    this.targetDate,
    super.key,
  });

  final String? arabicText;
  final String? englishText;
  final String? attribution;
  final DateTime? targetDate;

  @override
  ConsumerState<DailySunnahCard> createState() => _DailySunnahCardState();
}

class _DailySunnahCardState extends ConsumerState<DailySunnahCard> {
  bool _reflected = false;
  bool _bookmarked = false;
  DailySunnahItem? _item;

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  Future<void> _loadState() async {
    final repo = ref.read(dailySunnahRepositoryProvider);
    final item = repo.getDailySunnah(widget.targetDate);
    final reflected = await repo.isReflectedToday(widget.targetDate);
    final bookmarked = await repo.isBookmarked(item.id);
    if (mounted) {
      setState(() {
        _item = item;
        _reflected = reflected;
        _bookmarked = bookmarked;
      });
    }
  }

  Future<void> _toggleReflected() async {
    final repo = ref.read(dailySunnahRepositoryProvider);
    final newVal = !_reflected;
    setState(() => _reflected = newVal);
    await repo.setReflectedToday(newVal, widget.targetDate);
  }

  Future<void> _toggleBookmark() async {
    if (_item == null) return;
    final repo = ref.read(dailySunnahRepositoryProvider);
    final newVal = await repo.toggleBookmark(_item!.id);
    if (mounted) {
      setState(() => _bookmarked = newVal);
      final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newVal
                ? (isArabic ? 'تم حفظ الحديث في المفضلة' : 'Hadith saved to bookmarks')
                : (isArabic ? 'تمت إزالة الحديث من المفضلة' : 'Removed from bookmarks'),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _shareHadith() async {
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final text = widget.arabicText ?? _item?.arabicText ?? '';
    final refText = widget.attribution ?? _item?.reference ?? '';
    final engText = widget.englishText ?? _item?.englishText ?? '';

    final shareString = '$text\n\n$engText\n\n[$refText]\n(عبر تطبيق نُور - NOOR)';
    await Clipboard.setData(ClipboardData(text: shareString));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabic
                ? 'تم نسخ الحديث الشريف للمشاركة'
                : 'Hadith copied to clipboard for sharing',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _showCollectionModal() {
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusLg)),
      ),
      builder: (modalCtx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (_, scrollController) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white24 : Colors.black26,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                    child: Text(
                      isArabic ? 'مختارات من السُّنّة النبوية المطهرة' : 'Verified Sunnah Collection',
                      style: AppTypography.cardTitle(context).copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Expanded(
                    child: ListView.separated(
                      controller: scrollController,
                      itemCount: DailySunnahRepository.verifiedCollection.length,
                      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
                      itemBuilder: (context, index) {
                        final h = DailySunnahRepository.verifiedCollection[index];
                        final isToday = _item?.id == h.id;

                        return Container(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
                            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                            border: Border.all(
                              color: isToday
                                  ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                                  : (isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder),
                              width: isToday ? 1.5 : 1.0,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (isToday)
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    margin: const EdgeInsets.only(bottom: 6),
                                    decoration: BoxDecoration(
                                      color: (isDark ? AppColors.gold : AppColors.tealPrimary)
                                          .withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      isArabic ? 'سُنّة اليوم' : "Today's Sunnah",
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: isDark ? AppColors.gold : AppColors.tealPrimary,
                                      ),
                                    ),
                                  ),
                                ),
                              Text(
                                h.arabicText,
                                style: AppTypography.hadithArabic(context).copyWith(fontSize: 16),
                                textDirection: TextDirection.rtl,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                h.englishText,
                                style: AppTypography.bodySmall(context).copyWith(
                                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    h.reference,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: isDark ? AppColors.gold : AppColors.goldMuted,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.copy_rounded, size: 16),
                                    tooltip: isArabic ? 'نسخ' : 'Copy',
                                    onPressed: () {
                                      Clipboard.setData(
                                        ClipboardData(
                                          text: '${h.arabicText}\n\n${h.englishText}\n\n[${h.reference}]',
                                        ),
                                      );
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            isArabic ? 'تم نسخ الحديث' : 'Hadith copied',
                                          ),
                                          duration: const Duration(seconds: 1),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final repo = ref.watch(dailySunnahRepositoryProvider);
    final currentItem = _item ?? repo.getDailySunnah(widget.targetDate);

    final displayArabic = widget.arabicText ?? currentItem.arabicText;
    final displayEnglish = widget.englishText ?? currentItem.englishText;
    final displayAttribution = widget.attribution ?? currentItem.reference;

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
                onTap: _toggleReflected,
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
            displayArabic,
            style: AppTypography.hadithArabic(context),
            textDirection: TextDirection.rtl,
          ),
          if (!isArabic) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              displayEnglish,
              style: AppTypography.bodyMedium(context).copyWith(
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          Text(
            displayAttribution,
            style: AppTypography.caption(context).copyWith(
              color: isDark ? AppColors.gold : AppColors.goldMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          // Actions row: Share, Bookmark, and Browse library
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                icon: const Icon(Icons.menu_book_outlined, size: 18),
                tooltip: isArabic ? 'تصفح الأحاديث' : 'Browse Collection',
                onPressed: _showCollectionModal,
                visualDensity: VisualDensity.compact,
              ),
              IconButton(
                icon: Icon(
                  _bookmarked ? Icons.bookmark : Icons.bookmark_border,
                  size: 18,
                  color: _bookmarked ? AppColors.gold : null,
                ),
                tooltip: isArabic ? 'حفظ الحديث' : 'Bookmark Hadith',
                onPressed: _toggleBookmark,
                visualDensity: VisualDensity.compact,
              ),
              IconButton(
                icon: const Icon(Icons.share_outlined, size: 18),
                tooltip: isArabic ? 'مشاركة الحديث' : 'Share Hadith',
                onPressed: _shareHadith,
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
