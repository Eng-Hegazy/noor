import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/accessibility/accessible_tap_target.dart';
import '../../../../core/navigation/app_shell.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_state_widget.dart';
import '../../../../data/models/personal_habit.dart';
import '../../../../data/repositories/personal_habits_repository.dart';

/// Production Personal Habits screen replacing development placeholder.
///
/// Features:
/// 1. Category filtering (Worship, Charity, Character, Family, Reflection).
/// 2. Daily check-off with haptic feedback and persistence.
/// 3. Add custom private habit dialog.
/// 4. Delete / Archive habit.
/// 5. Strict theological neutrality disclaimer (self-organization aid, no religious rulings).
class GoodDeedsHomeScreen extends ConsumerStatefulWidget {
  const GoodDeedsHomeScreen({super.key});

  @override
  ConsumerState<GoodDeedsHomeScreen> createState() => _GoodDeedsHomeScreenState();
}

class _GoodDeedsHomeScreenState extends ConsumerState<GoodDeedsHomeScreen> {
  HabitCategory? _selectedCategory;

  String _todayDateString() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  IconData _iconForName(String name) {
    switch (name) {
      case 'spa_outlined':
        return Icons.spa_outlined;
      case 'wb_sunny_outlined':
        return Icons.wb_sunny_outlined;
      case 'volunteer_activism_outlined':
        return Icons.volunteer_activism_outlined;
      case 'favorite_border_rounded':
        return Icons.favorite_border_rounded;
      case 'menu_book_rounded':
        return Icons.menu_book_rounded;
      case 'sentiment_satisfied_alt_rounded':
        return Icons.sentiment_satisfied_alt_rounded;
      default:
        return Icons.star_outline_rounded;
    }
  }

  void _showAddHabitDialog(BuildContext context, bool isArabic) {
    final titleController = TextEditingController();
    final titleArController = TextEditingController();
    HabitCategory category = HabitCategory.character;

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final isDark = Theme.of(context).brightness == Brightness.dark;
            return AlertDialog(
              backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              title: Text(
                isArabic ? 'إضافة عادة يومية شخصية' : 'Add Personal Habit',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: titleArController,
                      textDirection: TextDirection.rtl,
                      decoration: InputDecoration(
                        labelText: isArabic ? 'اسم العادة (بالعربية)' : 'Habit Title (Arabic)',
                        hintText: isArabic ? 'مثال: تفقد الجيران' : 'e.g., Check on neighbors',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: titleController,
                      decoration: InputDecoration(
                        labelText: isArabic ? 'اسم العادة (بالإنجليزية)' : 'Habit Title (English)',
                        hintText: 'e.g., Daily kindness',
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      isArabic ? 'التصنيف:' : 'Category:',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: HabitCategory.values.map((cat) {
                        final isSel = category == cat;
                        String label;
                        switch (cat) {
                          case HabitCategory.worship:
                            label = isArabic ? 'عبادة' : 'Worship';
                            break;
                          case HabitCategory.charity:
                            label = isArabic ? 'صدقة وإحسان' : 'Charity';
                            break;
                          case HabitCategory.character:
                            label = isArabic ? 'خلق وسلوك' : 'Character';
                            break;
                          case HabitCategory.family:
                            label = isArabic ? 'صلة وبر' : 'Family';
                            break;
                          case HabitCategory.reflection:
                            label = isArabic ? 'تدبر وتفكر' : 'Reflection';
                            break;
                        }
                        return ChoiceChip(
                          label: Text(label),
                          selected: isSel,
                          onSelected: (_) => setDialogState(() => category = cat),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text(isArabic ? 'إلغاء' : 'Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final ar = titleArController.text.trim();
                    final en = titleController.text.trim();
                    if (ar.isEmpty && en.isEmpty) return;

                    final newHabit = PersonalHabit(
                      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
                      title: en.isNotEmpty ? en : ar,
                      titleArabic: ar.isNotEmpty ? ar : en,
                      category: category,
                      createdAt: DateTime.now(),
                    );

                    await ref.read(personalHabitsProvider.notifier).addHabit(newHabit);
                    if (dialogContext.mounted) {
                      Navigator.pop(dialogContext);
                    }
                  },
                  child: Text(isArabic ? 'إضافة' : 'Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final habits = ref.watch(personalHabitsProvider);
    final dateStr = _todayDateString();
    final completedHabits = ref.watch(dailyHabitCompletionsProvider(dateStr));
    final completionsNotifier = ref.read(dailyHabitCompletionsProvider(dateStr).notifier);

    final filteredHabits = _selectedCategory == null
        ? habits
        : habits.where((h) => h.category == _selectedCategory).toList();

    final completedCount = filteredHabits.where((h) => completedHabits.contains(h.id)).length;
    final totalCount = filteredHabits.length;
    final progress = totalCount > 0 ? (completedCount / totalCount) : 0.0;

    return Scaffold(
      appBar: NoorAppBar(
        title: Text(isArabic ? 'العادات اليومية والمبرات' : 'Personal Habits & Deeds'),
        showSettings: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddHabitDialog(context, isArabic),
        backgroundColor: isDark ? AppColors.gold : AppColors.tealPrimary,
        foregroundColor: isDark ? Colors.black : Colors.white,
        icon: const Icon(Icons.add),
        label: Text(
          isArabic ? 'إضافة عادة' : 'Add Habit',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          // Progress Summary Card
          AppCard(
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isArabic ? 'إنجاز اليوم' : "Today's Progress",
                      style: AppTypography.cardTitle(context).copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '$completedCount / $totalCount',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.gold : AppColors.tealPrimary,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: isDark ? Colors.white12 : Colors.black12,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isDark ? AppColors.gold : AppColors.tealPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isArabic
                      ? '«أَحَبُّ الأَعْمَالِ إِلَى اللَّهِ أَدْوَمُهَا وَإِنْ قَلَّ»'
                      : '"The most beloved deed to Allah is the most regular even if little."',
                  style: AppTypography.caption(context).copyWith(
                    fontStyle: FontStyle.italic,
                    color: isDark ? AppColors.gold : AppColors.goldMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Category filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  label: Text(isArabic ? 'الكل' : 'All'),
                  selected: _selectedCategory == null,
                  onSelected: (_) => setState(() => _selectedCategory = null),
                ),
                const SizedBox(width: 8),
                ...HabitCategory.values.map((cat) {
                  final isSel = _selectedCategory == cat;
                  String label;
                  switch (cat) {
                    case HabitCategory.worship:
                      label = isArabic ? 'عبادة' : 'Worship';
                      break;
                    case HabitCategory.charity:
                      label = isArabic ? 'صدقة' : 'Charity';
                      break;
                    case HabitCategory.character:
                      label = isArabic ? 'خلق' : 'Character';
                      break;
                    case HabitCategory.family:
                      label = isArabic ? 'صلة' : 'Family';
                      break;
                    case HabitCategory.reflection:
                      label = isArabic ? 'تدبر' : 'Reflection';
                      break;
                  }
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(label),
                      selected: isSel,
                      onSelected: (_) => setState(() => _selectedCategory = cat),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Habits List
          if (filteredHabits.isEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: AppStateWidget.empty(
                message: isArabic ? 'لا توجد عادات في هذا التصنيف' : 'No habits in this category',
                icon: Icons.checklist_rounded,
              ),
            ),
          ] else ...[
            ...filteredHabits.map((h) {
              final isDone = completedHabits.contains(h.id);
              final title = isArabic ? h.titleArabic : h.title;

              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: AppCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(
                    children: [
                      AccessibleTapTarget(
                        semanticLabel: isDone ? 'Mark uncompleted' : 'Mark completed',
                        onTap: () => completionsNotifier.toggle(h.id),
                        child: Icon(
                          isDone ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
                          color: isDone
                              ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                              : (isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary),
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Icon(
                        _iconForName(h.iconName),
                        size: 20,
                        color: isDark ? AppColors.gold : AppColors.tealPrimary,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          title,
                          style: AppTypography.titleMedium(context).copyWith(
                            decoration: isDone ? TextDecoration.lineThrough : null,
                            color: isDone
                                ? (isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary)
                                : null,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 18),
                        tooltip: isArabic ? 'حذف العادة' : 'Remove Habit',
                        onPressed: () => ref.read(personalHabitsProvider.notifier).removeHabit(h.id),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],

          const SizedBox(height: AppSpacing.lg),

          // Theological Neutrality Disclaimer
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              border: Border.all(
                color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
              ),
            ),
            child: Text(
              isArabic
                  ? '🔒 تنبيه: هذه القائمة هي أداة تنظيمية شخصية للتحفيز الذاتي فقط، ولا تمثل حكماً شرعياً أو فرضاً دينياً.\nجميع البيانات مخزنة محلياً على جهازك بنسبة 100% لحفظ خصوصيتك التامة.'
                  : '🔒 Note: This habit tracker is a personal self-organization aid only and carries no religious ruling or divine obligation.\nAll records are stored 100% locally on your device for complete privacy.',
              style: AppTypography.caption(context).copyWith(fontSize: 11),
              textAlign: TextAlign.center,
            ),
          ),

          const SizedBox(height: 80),
        ],
      ),
    );
  }
}
