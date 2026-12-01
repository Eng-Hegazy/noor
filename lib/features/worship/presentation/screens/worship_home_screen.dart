import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/navigation/app_shell.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_section_header.dart';
import '../../../home/presentation/widgets/daily_worship_card.dart';
import '../../../home/presentation/widgets/personal_habits_home_card.dart';

/// Worship Hub Screen (عبادتي)
///
/// Top-level hub for daily devotion, habit tracking, and personal worship tools:
/// 1. Today's 5 prayer tracking checkmarks (Fajr..Isha) with local-first persistence.
/// 2. Daily devotional tools: Adhkar, Tasbeeh, Fasting/Qada, Mosque & Qibla.
/// 3. Personal habits and sunnah tracking.
class WorshipHomeScreen extends ConsumerWidget {
  const WorshipHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final tools = [
      (
        icon: Icons.spa_rounded,
        iconBg: AppColors.mintSubtle,
        iconColor: AppColors.mintPrimary,
        titleAr: 'الأذكار',
        titleEn: 'Adhkar & Remembrance',
        descAr: 'صباح · مساء · بعد الصلاة · أذكار النوم',
        descEn: 'Morning · Evening · After Prayer · Sleep',
        route: '/adhkar',
      ),
      (
        icon: Icons.fingerprint_rounded,
        iconBg: AppColors.goldSubtle,
        iconColor: const Color(0xFFB58014),
        titleAr: 'التسبيح والمسبحة',
        titleEn: 'Tasbeeh & Counter',
        descAr: 'عدّاد وأهداف تختارها بدون تشتيت',
        descEn: 'Distraction-free counter & personal targets',
        route: '/tasbeeh',
      ),
      (
        icon: Icons.nights_stay_rounded,
        iconBg: AppColors.indigoSubtle,
        iconColor: AppColors.indigoPrimary,
        titleAr: 'الصيام وقضاء الأيام',
        titleEn: 'Fasting & Qada Tracker',
        descAr: 'متابعة اختيارية للأيام والسنن المستحبة',
        descEn: 'Optional tracking for obligatory & voluntary fasts',
        route: '/qada',
      ),
      (
        icon: Icons.explore_rounded,
        iconBg: AppColors.lavenderSubtle,
        iconColor: const Color(0xFF7655B5),
        titleAr: 'المسجد واتجاه القبلة',
        titleEn: 'Mosque & Qibla Direction',
        descAr: 'بوصلة دقيقة ومواقيت صلاة المسجد',
        descEn: 'Accurate compass & mosque prayer schedule',
        route: '/qibla',
      ),
    ];

    return Scaffold(
      appBar: NoorAppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/noor_emblem.png',
              height: 28,
              width: 28,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => Image.asset(
                'assets/images/noor_emblem_trans.png',
                height: 28,
                width: 28,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              l10n.navWorship,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
              ),
            ),
          ],
        ),
        showSettings: true,
      ),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          // Screen Header
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md, top: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isArabic ? 'عبادتي' : 'My Worship',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.4,
                    color: AppColors.textPrimary(context),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isArabic
                      ? 'متابعة خاصة وبسيطة، على طريقتك · بياناتك على جهازك'
                      : 'Private, gentle habit tracking · stored securely on device',
                  style: AppTypography.bodySmall(context).copyWith(
                    color: AppColors.textSecondary(context),
                  ),
                ),
              ],
            ),
          ),

          // Section 1: Today's Prayers & Worship Tracking Card
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isArabic ? 'صلوات اليوم والورد' : 'Today\'s Prayers & Ward',
                style: AppTypography.cardTitle(context).copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: () => context.push('/prayer-timetable'),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: const Size(0, 32),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isArabic ? 'سجل الشهر' : 'Monthly View',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.accent(context),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      isArabic ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                      size: 16,
                      color: AppColors.accent(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          const DailyWorshipCard(),

          const SizedBox(height: AppSpacing.lg),

          // Section 2: Daily Devotional Tools
          AppSectionHeader(
            title: isArabic ? 'أدواتك اليومية' : 'Daily Devotional Tools',
            subtitle: isArabic
                ? 'أدوات مخصصة للذكر والتسبيح والقبلة'
                : 'Essential companions for remembrance and qibla',
            icon: Icons.auto_awesome_rounded,
          ),
          const SizedBox(height: AppSpacing.xs),
          ...tools.map((item) {
            final title = isArabic ? item.titleAr : item.titleEn;
            final desc = isArabic ? item.descAr : item.descEn;

            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: AppCard(
                onTap: () => context.push(item.route),
                padding: const EdgeInsets.all(AppSpacing.sm + 2),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkSurfaceSubtle : item.iconBg,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        item.icon,
                        color: isDark ? AppColors.accent(context) : item.iconColor,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm + 2),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: AppTypography.cardTitle(context).copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            desc,
                            style: AppTypography.caption(context).copyWith(
                              color: AppColors.textSecondary(context),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      isArabic ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                      color: AppColors.textSecondary(context),
                      size: 20,
                    ),
                  ],
                ),
              ),
            );
          }),

          const SizedBox(height: AppSpacing.md),

          // Section 3: Personal Habits
          const PersonalHabitsHomeCard(),

          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}
