import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/notification_providers.dart';
import '../../../../core/providers/settings_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';

/// Modal bottom sheet providing deep transparency into astronomical calculation angles,
/// jurisprudence madhhab ratios (1x vs 2x shadow), and per-prayer manual minute adjustments.
class CalculationSettingsSheet extends ConsumerWidget {
  const CalculationSettingsSheet({super.key});

  static const List<(String id, String nameAr, String nameEn, String descAr, String descEn)> methods = [
    (
      'egyptian',
      'الهيئة المصرية العامة للمساحة',
      'Egyptian General Authority',
      'الفجر: 19.5° • العشاء: 17.5° (مصر، إفريقيا، الشام)',
      'Fajr: 19.5° • Isha: 17.5° (Egypt, Africa, Levant)',
    ),
    (
      'umm_al_qura',
      'جامعة أم القرى - مكة المكرمة',
      'Umm Al-Qura University, Makkah',
      'الفجر: 18.5° • العشاء: 90 دقيقة بعد المغرب (المملكة والخليج)',
      'Fajr: 18.5° • Isha: 90 min after Maghrib (KSA & Gulf)',
    ),
    (
      'muslim_world_league',
      'رابطة العالم الإسلامي',
      'Muslim World League',
      'الفجر: 18° • العشاء: 17° (أوروبا، الشرق الأقصى، المقياس العالمي)',
      'Fajr: 18° • Isha: 17° (Europe, Far East, Global default)',
    ),
    (
      'north_america',
      'الجمعية الإسلامية لأمريكا الشمالية (ISNA)',
      'Islamic Society of North America (ISNA)',
      'الفجر: 15° • العشاء: 15° (الولايات المتحدة وكندا)',
      'Fajr: 15° • Isha: 15° (USA & Canada)',
    ),
    (
      'karachi',
      'جامعة العلوم الإسلامية بكراتشي',
      'Univ. of Islamic Sciences, Karachi',
      'الفجر: 18° • العشاء: 18° (باكستان، الهند، بنغلاديش)',
      'Fajr: 18° • Isha: 18° (Pakistan, India, Bangladesh)',
    ),
    (
      'dubai',
      'دائرة الشؤون الإسلامية بدبي',
      'Dubai Islamic Affairs',
      'الفجر: 18.2° • العشاء: 18.2° (الإمارات العربية المتحدة)',
      'Fajr: 18.2° • Isha: 18.2° (UAE)',
    ),
    (
      'kuwait',
      'وزارة الأوقاف والشؤون الإسلامية بالكويت',
      'Kuwait Ministry of Awqaf',
      'الفجر: 18° • العشاء: 17.5° (الكويت)',
      'Fajr: 18° • Isha: 17.5° (Kuwait)',
    ),
    (
      'qatar',
      'وزارة الأوقاف القطرية',
      'Qatar Ministry of Awqaf',
      'الفجر: 18° • العشاء: 90 دقيقة بعد المغرب (قطر)',
      'Fajr: 18° • Isha: 90 min after Maghrib (Qatar)',
    ),
    (
      'turkey',
      'رئاسة الشؤون الدينية بتركيا (ديانت)',
      'Diyanet İşleri Başkanlığı (Turkey)',
      'الفجر: 18° • العشاء: 17° (تركيا وشرق أوروبا)',
      'Fajr: 18° • Isha: 17° (Turkey & Eastern Europe)',
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settings = ref.watch(appSettingsProvider);

    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return SafeArea(
          child: Column(
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.only(top: 8, bottom: 4),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkDivider : AppColors.lightDivider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Title
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isArabic ? 'طرق الحساب والمعايير الفلكية' : 'Calculation & Astronomical Rules',
                      style: AppTypography.cardTitle(context).copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  children: [
                    // Theological / Transparency Note
                    AppCard(
                      backgroundColor: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.08),
                      borderColor: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.3),
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 20,
                            color: isDark ? AppColors.gold : AppColors.tealPrimary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              isArabic
                                  ? 'تعتمد مواقيت الصلاة في تطبيق نور الرحمن على الحسابات الفلكية المحلية الدقيقة المعتمدة لدى دور الإفتاء والهيئات الرسمية. يمكنك اختيار الطريقة المعتمدة في بلدك أو ضبط الدقائق يدوياً ليتطابق مع أذان مسجدك.'
                                  : 'Noor Al-Rahman (NOOR) calculates prayer times using offline astronomical algorithms compliant with global religious authorities. Select your local standard or adjust minutes manually to match your neighborhood mosque.',
                              style: AppTypography.caption(context).copyWith(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // Madhhab Section
                    Text(
                      isArabic ? 'مذهب صلاة العصر (طول ظل المثل)' : 'Asr Juristic Madhhab',
                      style: AppTypography.titleMedium(context).copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isArabic
                          ? 'الجمهور (الشافعي والمالكي والحنبلي): يدخل وقت العصر عندما يصير ظل الشيء مثله (1x). الحنفي: عندما يصير ظل الشيء مثليه (2x).'
                          : 'Majority (Shafi, Maliki, Hanbali): Asr begins when shadow equals object length (1x). Hanafi: when shadow is twice the length (2x).',
                      style: AppTypography.caption(context),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: Text(isArabic ? 'الجمهور (شافعي/مالكي/حنبلي)' : 'Standard (Shafi/Maliki/Hanbali)'),
                            selected: settings.madhhab != 'hanafi',
                            onSelected: (val) async {
                              if (val) {
                                await ref.read(appSettingsProvider.notifier).setMadhhab('shafi');
                                await ref.read(notificationPreferencesProvider.notifier).syncSchedule();
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ChoiceChip(
                            label: Text(isArabic ? 'الحنفي (ظل المثلين)' : 'Hanafi (Double Shadow)'),
                            selected: settings.madhhab == 'hanafi',
                            onSelected: (val) async {
                              if (val) {
                                await ref.read(appSettingsProvider.notifier).setMadhhab('hanafi');
                                await ref.read(notificationPreferencesProvider.notifier).syncSchedule();
                              }
                            },
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // Manual Adjustment
                    Text(
                      isArabic ? 'التعديل اليدوي للمواقيت (بالدقائق)' : 'Manual Adjustment (Minutes)',
                      style: AppTypography.titleMedium(context).copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isArabic
                          ? 'تقديم أو تأخير جميع المواقيت بعدد محدد من الدقائق'
                          : 'Offset all calculated timings by fixed minutes (+/-)',
                      style: AppTypography.caption(context),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton.filledTonal(
                          icon: const Icon(Icons.remove),
                          onPressed: () async {
                            final newAdj = settings.manualAdjustmentMinutes - 1;
                            await ref.read(appSettingsProvider.notifier).setManualAdjustment(newAdj);
                            await ref.read(notificationPreferencesProvider.notifier).syncSchedule();
                          },
                        ),
                        const SizedBox(width: 16),
                        Text(
                          '${settings.manualAdjustmentMinutes >= 0 ? "+" : ""}${settings.manualAdjustmentMinutes.round()} ${isArabic ? "دقيقة" : "min"}',
                          style: AppTypography.headlineMedium(context).copyWith(
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppColors.gold : AppColors.tealPrimary,
                          ),
                        ),
                        const SizedBox(width: 16),
                        IconButton.filledTonal(
                          icon: const Icon(Icons.add),
                          onPressed: () async {
                            final newAdj = settings.manualAdjustmentMinutes + 1;
                            await ref.read(appSettingsProvider.notifier).setManualAdjustment(newAdj);
                            await ref.read(notificationPreferencesProvider.notifier).syncSchedule();
                          },
                        ),
                        const SizedBox(width: 12),
                        if (settings.manualAdjustmentMinutes != 0)
                          TextButton(
                            onPressed: () async {
                              await ref.read(appSettingsProvider.notifier).setManualAdjustment(0.0);
                              await ref.read(notificationPreferencesProvider.notifier).syncSchedule();
                            },
                            child: Text(isArabic ? 'إعادة ضبط' : 'Reset'),
                          ),
                      ],
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // Methods List
                    Text(
                      isArabic ? 'طريقة الحساب المعتمدة' : 'Calculation Method',
                      style: AppTypography.titleMedium(context).copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    ...methods.map((m) {
                      final isSelected = settings.calculationMethod.toLowerCase() == m.$1.toLowerCase();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: AppCard(
                          onTap: () async {
                            await ref.read(appSettingsProvider.notifier).setCalculationMethod(m.$1);
                            await ref.read(notificationPreferencesProvider.notifier).syncSchedule();
                          },
                          borderColor: isSelected ? (isDark ? AppColors.gold : AppColors.tealPrimary) : null,
                          backgroundColor: isSelected
                              ? (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.1)
                              : null,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isArabic ? m.$2 : m.$3,
                                      style: TextStyle(
                                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                        color: isSelected
                                            ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                                            : null,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      isArabic ? m.$4 : m.$5,
                                      style: AppTypography.caption(context).copyWith(fontSize: 11),
                                    ),
                                  ],
                                ),
                              ),
                              if (isSelected)
                                Icon(
                                  Icons.check_circle,
                                  color: isDark ? AppColors.gold : AppColors.tealPrimary,
                                ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
