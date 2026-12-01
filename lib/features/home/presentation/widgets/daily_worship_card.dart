import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../data/repositories/worship_tracking_repository.dart';

/// Respectful, local-first daily worship habit tracking & reflection card.
class DailyWorshipCard extends ConsumerWidget {
  const DailyWorshipCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final record = ref.watch(worshipTrackingProvider);
    final notifier = ref.read(worshipTrackingProvider.notifier);

    final prayers = [
      ('fajr', isArabic ? 'الفجر' : 'Fajr', record.fajr),
      ('dhuhr', isArabic ? 'الظهر' : 'Dhuhr', record.dhuhr),
      ('asr', isArabic ? 'العصر' : 'Asr', record.asr),
      ('maghrib', isArabic ? 'المغرب' : 'Maghrib', record.maghrib),
      ('isha', isArabic ? 'العشاء' : 'Isha', record.isha),
    ];

    return AppCard(
      padding: AppSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.checklist_rounded,
                    size: 20,
                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    isArabic ? 'ورد العبادة اليومي' : 'Daily Worship Tracking',
                    style: AppTypography.cardTitle(context).copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton.icon(
                    onPressed: () => notifier.toggleExcusedMode(),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      minimumSize: const Size(0, 32),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: Icon(
                      record.isExcused ? Icons.spa : Icons.spa_outlined,
                      size: 15,
                      color: record.isExcused
                          ? AppColors.accent(context)
                          : AppColors.textSecondary(context),
                    ),
                    label: Text(
                      isArabic ? 'إيقاف مؤقت' : 'Pause Tracking',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: record.isExcused
                            ? AppColors.accent(context)
                            : AppColors.textSecondary(context),
                        fontWeight: record.isExcused ? FontWeight.bold : FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  TextButton.icon(
                    onPressed: () => _showStatsSheet(context, ref),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      minimumSize: const Size(0, 32),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: Icon(Icons.insights_rounded, size: 15, color: AppColors.accent(context)),
                    label: Text(
                      isArabic ? 'الإحصائيات' : 'Stats',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppColors.accent(context),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),

          if (record.isExcused) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                border: Border.all(
                  color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.spa,
                    size: 16,
                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isArabic
                          ? 'تم إيقاف متابعة الصلاة مؤقتاً في السجل اليومي (مفكرة شخصية)'
                          : 'Daily prayer habit tracking temporarily paused in notebook',
                      style: AppTypography.caption(context).copyWith(
                        fontSize: 11,
                        color: isDark ? AppColors.gold : AppColors.tealPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // 5 Prayers Checklist Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: prayers.map((p) {
              final key = p.$1;
              final name = p.$2;
              final completed = p.$3;

              return InkWell(
                onTap: () => notifier.togglePrayer(key),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                  child: Column(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: completed
                              ? AppColors.accent(context)
                              : (isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: completed
                                ? AppColors.accent(context)
                                : AppColors.cardBorder(context),
                            width: 1.5,
                          ),
                        ),
                        child: Center(
                          child: Icon(
                            completed ? Icons.check_rounded : Icons.add_rounded,
                            size: 20,
                            color: completed
                                ? Colors.white
                                : AppColors.textSecondary(context),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        name,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: completed ? FontWeight.bold : FontWeight.w500,
                          color: completed
                              ? AppColors.accent(context)
                              : AppColors.textPrimary(context),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 12),
          const Divider(),

          // Adhkar chips
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Text(
                isArabic ? 'الأذكار:' : 'Adhkar:',
                style: AppTypography.caption(context).copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary(context),
                ),
              ),
              FilterChip(
                label: Text(
                  isArabic ? 'أذكار الصباح' : 'Morning Adhkar',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: record.morningAdhkar
                        ? (isDark ? Colors.black : Colors.white)
                        : AppColors.textPrimary(context),
                  ),
                ),
                selected: record.morningAdhkar,
                onSelected: (_) => notifier.toggleAdhkar('morning'),
                selectedColor: isDark ? AppColors.gold : AppColors.indigoPrimary,
                checkmarkColor: isDark ? Colors.black : Colors.white,
              ),
              FilterChip(
                label: Text(
                  isArabic ? 'أذكار المساء' : 'Evening Adhkar',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: record.eveningAdhkar
                        ? (isDark ? Colors.black : Colors.white)
                        : AppColors.textPrimary(context),
                  ),
                ),
                selected: record.eveningAdhkar,
                onSelected: (_) => notifier.toggleAdhkar('evening'),
                selectedColor: isDark ? AppColors.gold : AppColors.indigoPrimary,
                checkmarkColor: isDark ? Colors.black : Colors.white,
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 8),
          InkWell(
            onTap: () => context.push('/good-deeds'),
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
              child: Row(
                children: [
                  Icon(
                    Icons.volunteer_activism_outlined,
                    size: 16,
                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isArabic ? 'المبرات والأعمال الصالحة اليومية' : 'Daily Good Deeds & Personal Habits',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppColors.gold : AppColors.tealPrimary,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    size: 16,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showStatsSheet(BuildContext context, WidgetRef ref) {
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusLg)),
      ),
      builder: (sheetContext) {
        return FutureBuilder(
          future: Future.wait([
            ref.read(worshipTrackingRepositoryProvider).getStats(days: 7),
            ref.read(worshipTrackingRepositoryProvider).getStats(days: 30),
          ]),
          builder: (context, AsyncSnapshot<List<WorshipStats>> snapshot) {
            if (!snapshot.hasData) {
              return const SizedBox(
                height: 250,
                child: Center(child: CircularProgressIndicator()),
              );
            }

            final weekly = snapshot.data![0];
            final monthly = snapshot.data![1];
            final weeklyRatePercent = (weekly.prayerCompletionRate * 100).toInt();
            final monthlyRatePercent = (monthly.prayerCompletionRate * 100).toInt();

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkDivider : AppColors.lightDivider,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    Text(
                      isArabic ? 'إحصائيات العبادة والتأمل' : 'Worship Reflection & Stats',
                      style: AppTypography.cardTitle(context).copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isArabic
                          ? '«أَحَبُّ الأَعْمَالِ إِلَى اللَّهِ أَدْوَمُهَا وَإِنْ قَلَّ» — صحيح البخاري'
                          : '"The most beloved deed to Allah is the most regular and constant even if it were little." — Sahih al-Bukhari',
                      style: AppTypography.caption(context).copyWith(
                        fontStyle: FontStyle.italic,
                        color: isDark ? AppColors.gold : AppColors.goldMuted,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),

                    // Weekly stats card
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                        border: Border.all(
                          color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isArabic ? 'الأسبوع الحالي (آخر 7 أيام)' : 'This Week (Past 7 Days)',
                            style: AppTypography.titleMedium(context).copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(isArabic ? 'نسبة إتمام الصلوات:' : 'Prayer Completion:'),
                              Text(
                                '$weeklyRatePercent% (${weekly.totalPrayersCompleted}/${weekly.maxPrayersPossible})',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? AppColors.gold : AppColors.tealPrimary,
                                ),
                              ),
                            ],
                          ),
                          if (weekly.excusedDaysCount > 0) ...[
                            const SizedBox(height: 4),
                            Text(
                              isArabic
                                  ? '🌸 ${weekly.excusedDaysCount} يوم تم إيقاف المتابعة فيها (مستبعدة من حساب النسبة)'
                                  : '🌸 ${weekly.excusedDaysCount} day(s) tracking paused (excluded from rate calculation)',
                              style: AppTypography.caption(context).copyWith(
                                fontSize: 11,
                                color: isDark ? AppColors.gold : AppColors.goldMuted,
                              ),
                            ),
                          ],
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: weekly.prayerCompletionRate,
                              minHeight: 6,
                              backgroundColor: isDark ? Colors.white12 : Colors.black12,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                isDark ? AppColors.gold : AppColors.tealPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(isArabic ? 'جلسات الأذكار المنجزة:' : 'Adhkar Sessions:'),
                              Text(
                                '${weekly.totalAdhkarCompleted}',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Monthly stats card
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                        border: Border.all(
                          color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isArabic ? 'معدل الشهر (30 يوماً)' : 'Monthly Average (30 Days)',
                                style: AppTypography.bodySmall(context).copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                isArabic
                                    ? '${monthly.totalPrayersCompleted} صلاة مسجلة'
                                    : '${monthly.totalPrayersCompleted} prayers logged',
                                style: AppTypography.caption(context),
                              ),
                            ],
                          ),
                          Text(
                            '$monthlyRatePercent%',
                            style: AppTypography.headlineMedium(context).copyWith(
                              fontWeight: FontWeight.bold,
                              color: isDark ? AppColors.gold : AppColors.tealPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),
                    Text(
                      isArabic
                          ? 'تنبيه: سجل المتابعة هو أداة شخصية للتنظيم الذاتي والمحاسبة، ولا يمثل حكماً فقهياً أو تقييماً لصحة الصلاة وقبولها.\n🔒 جميع بيانات العبادة مخزنة محلياً على هاتفك فقط لحفظ الخصوصية التامة.'
                          : 'Disclaimer: This habit log is a personal self-reflection aid and does not constitute a fiqh ruling on prayer validity.\n🔒 All worship tracking data is stored 100% locally on your device for absolute privacy.',
                      style: AppTypography.caption(context).copyWith(fontSize: 10),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
