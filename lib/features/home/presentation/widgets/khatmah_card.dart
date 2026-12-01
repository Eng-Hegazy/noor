import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../data/repositories/khatmah_repository.dart';

/// Interactive card on Home displaying Quran Khatmah reading plan and daily goals.
class KhatmahCard extends ConsumerWidget {
  const KhatmahCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final plan = ref.watch(khatmahProvider);
    final notifier = ref.read(khatmahProvider.notifier);

    if (!plan.isActive) {
      return AppCard(
        padding: AppSpacing.cardPadding,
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
                    isArabic ? 'ختمة القرآن الكريم' : 'Quran Khatmah Plan',
                    style: AppTypography.cardTitle(context),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isArabic
                        ? 'حدد هدفك القرآني وتتبع صفحاتك اليومية'
                        : 'Set a reading target and track your daily pages',
                    style: AppTypography.caption(context),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: () => _showStartKhatmahDialog(context, ref),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent(context),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                elevation: 0,
                minimumSize: const Size(0, 36),
              ),
              child: Text(
                isArabic ? 'بدء ختمة' : 'Start',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ),
          ],
        ),
      );
    }

    final percent = plan.progressPercent;
    final percentInt = (percent * 100).toInt();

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
                    Icons.auto_stories_rounded,
                    size: 20,
                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    isArabic ? 'متابعة الختمة' : 'Khatmah Progress',
                    style: AppTypography.cardTitle(context).copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.more_horiz_rounded, size: 20),
                tooltip: isArabic ? 'خيارات الختمة' : 'Plan Options',
                onPressed: () => _showKhatmahOptionsSheet(context, ref),
              ),
            ],
          ),
          const SizedBox(height: 4),

          // Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: 8,
              backgroundColor: isDark ? Colors.white12 : Colors.black12,
              valueColor: AlwaysStoppedAnimation<Color>(
                isDark ? AppColors.gold : AppColors.tealPrimary,
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Metrics
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isArabic
                    ? 'الصفحة ${plan.currentPage} من 604 ($percentInt%)'
                    : 'Page ${plan.currentPage} of 604 ($percentInt%)',
                style: AppTypography.caption(context).copyWith(
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.gold : AppColors.tealPrimary,
                ),
              ),
              Text(
                isArabic
                    ? 'هدف اليوم: ${plan.dailyTargetPages} صفحة'
                    : 'Today: ${plan.dailyTargetPages} pages',
                style: AppTypography.caption(context).copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Action buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    // Navigate to quran reader at the current khatmah page
                    context.push('/quran/reader?page=${plan.currentPage}');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? AppColors.gold : AppColors.tealPrimary,
                    foregroundColor: isDark ? Colors.black : Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  icon: const Icon(Icons.menu_book_rounded, size: 18),
                  label: Text(
                    isArabic ? 'متابعة القراءة' : 'Continue Reading',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () async {
                  await notifier.incrementTodayPages(plan.dailyTargetPages);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isArabic
                              ? 'بارك الله فيك، تم إتمام ورد اليوم 📖'
                              : 'Well done! Today\'s reading completed 📖',
                        ),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  }
                },
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                ),
                icon: const Icon(Icons.check_circle_outline, size: 18),
                label: Text(
                  isArabic ? 'أتممت الورد' : 'Done Today',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showStartKhatmahDialog(BuildContext context, WidgetRef ref) {
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    int selectedDays = 30;
    const int startPage = 1;

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              title: Text(
                isArabic ? 'بدء ختمة جديدة' : 'Start New Khatmah',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isArabic ? 'اختر مدة الختمة المستهدفة:' : 'Choose target duration:',
                    style: AppTypography.bodySmall(context),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [30, 60, 90, 180, 365].map((days) {
                      final isSelected = selectedDays == days;
                      return ChoiceChip(
                        label: Text(isArabic ? '$days يوماً' : '$days days'),
                        selected: isSelected,
                        onSelected: (_) {
                          setModalState(() {
                            selectedDays = days;
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isArabic
                        ? 'المعدل اليومي المطلوب: ${(604 / selectedDays).ceil()} صفحة يومياً تقريباً.'
                        : 'Daily target: approx ${(604 / selectedDays).ceil()} pages per day.',
                    style: AppTypography.caption(context).copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.tealPrimary,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text(isArabic ? 'إلغاء' : 'Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(dialogContext);
                    await ref.read(khatmahProvider.notifier).startKhatmah(
                          targetDays: selectedDays,
                          startPage: startPage,
                        );
                  },
                  child: Text(isArabic ? 'بدء الختمة' : 'Start Plan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showKhatmahOptionsSheet(BuildContext context, WidgetRef ref) {
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');

    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusLg)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.edit_calendar_rounded),
                  title: Text(isArabic ? 'تعديل مدة الختمة' : 'Adjust Duration'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _showStartKhatmahDialog(context, ref);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.bookmark_border_rounded),
                  title: Text(isArabic ? 'تحديد رقم الصفحة يدوياً' : 'Set Current Page'),
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    final controller = TextEditingController();
                    final result = await showDialog<int>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text(isArabic ? 'رقم الصفحة الحالية' : 'Current Page Number'),
                        content: TextField(
                          controller: controller,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            hintText: isArabic ? 'من 1 إلى 604' : 'From 1 to 604',
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: Text(isArabic ? 'إلغاء' : 'Cancel'),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              final p = int.tryParse(controller.text);
                              Navigator.pop(ctx, p);
                            },
                            child: Text(isArabic ? 'حفظ' : 'Save'),
                          ),
                        ],
                      ),
                    );
                    if (result != null && result >= 1 && result <= 604) {
                      await ref.read(khatmahProvider.notifier).updateCurrentPage(result);
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.restart_alt_rounded, color: Colors.redAccent),
                  title: Text(
                    isArabic ? 'إنهاء أو إعادة ضبط الختمة' : 'Reset / End Khatmah',
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    await ref.read(khatmahProvider.notifier).cancelKhatmah();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
