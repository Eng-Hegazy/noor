import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/navigation/app_shell.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../data/repositories/qada_repository.dart';

/// Screen for tracking missed obligatory prayers (Qada) with intuitive decrementers.
class QadaTrackerScreen extends ConsumerWidget {
  const QadaTrackerScreen({super.key});

  void _showSetCountDialog(BuildContext context, WidgetRef ref, String prayerKey, String prayerName, int currentVal, bool isArabic) {
    final ctrl = TextEditingController(text: currentVal.toString());
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          title: Text(isArabic ? 'تعديل عدد قضاء $prayerName' : 'Set $prayerName Qada Count'),
          content: TextField(
            controller: ctrl,
            keyboardType: TextInputType.number,
            autofocus: true,
            decoration: InputDecoration(
              labelText: isArabic ? 'العدد المتبقي' : 'Remaining count',
              border: const OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: Text(isArabic ? 'إلغاء' : 'Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final val = int.tryParse(ctrl.text.trim());
                if (val != null && val >= 0) {
                  await ref.read(qadaCounterProvider.notifier).setCount(prayerKey, val);
                }
                if (dialogCtx.mounted) {
                  Navigator.pop(dialogCtx);
                }
              },
              child: Text(isArabic ? 'تأكيد' : 'Confirm'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final qada = ref.watch(qadaCounterProvider);

    final prayers = [
      ('fajr', isArabic ? 'الفجر' : 'Fajr', qada.fajr),
      ('dhuhr', isArabic ? 'الظهر' : 'Dhuhr', qada.dhuhr),
      ('asr', isArabic ? 'العصر' : 'Asr', qada.asr),
      ('maghrib', isArabic ? 'المغرب' : 'Maghrib', qada.maghrib),
      ('isha', isArabic ? 'العشاء' : 'Isha', qada.isha),
    ];

    final totalMissed = qada.totalPrayers;

    return Scaffold(
      appBar: NoorAppBar(
        title: Text(isArabic ? 'سجل قضاء الصلوات' : 'Qada Prayer Tracker'),
        showSettings: false,
      ),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          // Total Hero Card
          AppCard(
            backgroundColor: AppColors.accentSubtle(context),
            borderColor: AppColors.accentBorder(context),
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: [
                Text(
                  isArabic ? 'إجمالي الصلوات الفائتة المتبقية' : 'Total Missed Prayers Remaining',
                  style: AppTypography.titleMedium(context).copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  totalMissed.toString(),
                  style: AppTypography.headlineLarge(context).copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.accent(context),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isArabic
                      ? 'ما يقارب ${(totalMissed / 5).toStringAsFixed(1)} يوماً من الصلوات'
                      : 'Approximately ${(totalMissed / 5).toStringAsFixed(1)} days of prayers',
                  style: AppTypography.caption(context),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Fiqh & Repentance Card
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.menu_book_outlined,
                  size: 20,
                  color: AppColors.accent(context),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    isArabic
                        ? 'ملاحظة فقهية: قضاء الصلوات الفائتة واجب عند جمهور الفقهاء مع التوبة النصوح والاستغفار. اجعل لك ورداً يومياً مع كل فريضة حاضرة لقضاء ما فاتك بيسر وسهولة.'
                        : 'Fiqh Note: Fulfilling missed prayers (Qada) with sincere repentance is obligatory according to scholarly consensus. A practical method is to perform one missed prayer alongside each obligatory prayer.',
                    style: AppTypography.caption(context).copyWith(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Prayer Cards
          ...prayers.map((item) {
            final key = item.$1;
            final name = item.$2;
            final count = item.$3;

            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: AppTypography.titleMedium(context).copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _showSetCountDialog(context, ref, key, name, count, isArabic),
                            child: Text(
                              isArabic ? 'انقر لتعديل الرقم يدوياً' : 'Tap to edit manually',
                              style: AppTypography.caption(context).copyWith(fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      count.toString(),
                      style: AppTypography.headlineMedium(context).copyWith(
                        fontWeight: FontWeight.bold,
                        color: count > 0
                            ? AppColors.accent(context)
                            : (isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Decrement Button (-1)
                    IconButton.filledTonal(
                      icon: const Icon(Icons.remove, size: 20),
                      tooltip: isArabic ? 'قضيت صلاة واحدة (-1)' : 'Prayed one (-1)',
                      onPressed: count > 0
                          ? () async {
                              // ignore: unawaited_futures
                              HapticFeedback.lightImpact();
                              await ref.read(qadaCounterProvider.notifier).decrement(key);
                            }
                          : null,
                    ),
                    const SizedBox(width: 6),
                    // Increment Button (+1)
                    IconButton.filledTonal(
                      icon: const Icon(Icons.add, size: 20),
                      tooltip: isArabic ? 'إضافة صلاة (+1)' : 'Add one (+1)',
                      onPressed: () async {
                        // ignore: unawaited_futures
                        HapticFeedback.lightImpact();
                        await ref.read(qadaCounterProvider.notifier).increment(key);
                      },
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
