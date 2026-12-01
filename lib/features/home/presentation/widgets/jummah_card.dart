import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';

/// Interactive card on Home displaying Friday (Jumu'ah) blessings & Sunnahs.
class JummahCard extends StatefulWidget {
  const JummahCard({super.key});

  @override
  State<JummahCard> createState() => _JummahCardState();
}

class _JummahCardState extends State<JummahCard> {
  int _salawatCount = 0;

  void _incrementSalawat() {
    HapticFeedback.lightImpact();
    setState(() => _salawatCount++);
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isFriday = DateTime.now().weekday == DateTime.friday;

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
                    Icons.mosque_outlined,
                    size: 20,
                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    isArabic ? 'سنن وآداب يوم الجمعة' : 'Friday (Jumu\'ah) Sunnahs',
                    style: AppTypography.cardTitle(context).copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              if (isFriday)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: (isDark ? AppColors.gold : AppColors.tealPrimary)
                        .withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    isArabic ? 'اليوم الجمعة 🌿' : 'Today is Friday 🌿',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            isArabic
                ? '«إِنَّ مِنْ أَفْضَلِ أَيَّامِكُمْ يَوْمَ الْجُمُعَةِ فَأَكْثِرُوا عَلَيَّ مِنَ الصَّلَاةِ فِيهِ» — سنن أبي داود'
                : '"Among the best of your days is Friday, so send much blessings upon me." — Sunan Abi Dawud',
            style: AppTypography.caption(context).copyWith(
              fontStyle: FontStyle.italic,
              color: isDark ? AppColors.gold : AppColors.goldMuted,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              // 1. Read Surah Al-Kahf button
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    context.push('/quran/reader?surah=18&ayah=1');
                  },
                  icon: const Icon(Icons.menu_book_rounded, size: 16),
                  label: Text(
                    isArabic ? 'سورة الكهف' : 'Surah Al-Kahf',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // 2. Salawat Counter Tap target
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _incrementSalawat,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? AppColors.gold : AppColors.tealPrimary,
                    foregroundColor: isDark ? Colors.black : Colors.white,
                  ),
                  icon: const Icon(Icons.favorite_rounded, size: 16),
                  label: Text(
                    isArabic ? 'الصلاة على النبي ($_salawatCount)' : 'Salawat ($_salawatCount)',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
