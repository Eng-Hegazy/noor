import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../data/repositories/personal_habits_repository.dart';

/// Card on Home screen displaying summary of daily personal habits.
class PersonalHabitsHomeCard extends ConsumerWidget {
  const PersonalHabitsHomeCard({super.key});

  String _todayDateString() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final habits = ref.watch(personalHabitsProvider);
    final dateStr = _todayDateString();
    final completed = ref.watch(dailyHabitCompletionsProvider(dateStr));

    final total = habits.length;
    final done = habits.where((h) => completed.contains(h.id)).length;
    final progress = total > 0 ? (done / total) : 0.0;

    return AppCard(
      onTap: () => context.push('/good-deeds'),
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
                    Icons.check_box_outlined,
                    size: 20,
                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    isArabic ? 'العادات والمبرات الشخصية' : 'Personal Habits & Deeds',
                    style: AppTypography.cardTitle(context).copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Text(
                    '$done / $total',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: isDark ? Colors.white12 : Colors.black12,
              valueColor: AlwaysStoppedAnimation<Color>(
                isDark ? AppColors.gold : AppColors.tealPrimary,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isArabic
                ? 'مفكرة شخصية خاصة بك لتنظيم الأعمال الصالحة اليومية'
                : 'Private personal notebook for tracking daily positive habits',
            style: AppTypography.caption(context).copyWith(fontSize: 11),
          ),
        ],
      ),
    );
  }
}
