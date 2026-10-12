import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/navigation/app_shell.dart';
import '../../../../core/providers/database_providers.dart';
import '../../../../core/providers/location_provider.dart';
import '../../../../core/providers/settings_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../services/calendar/hijri_date.dart';
import '../widgets/continue_reading_card.dart';
import '../widgets/daily_sunnah_card.dart';
import '../widgets/daily_worship_card.dart';
import '../widgets/khatmah_card.dart';
import '../widgets/prayer_timeline_card.dart';

/// The production Home screen for NOOR.
///
/// Vertical card hierarchy per the approved design:
/// 1. Calm Header: Greeting + Offline Hijri Date + Settings icon (via [NoorAppBar])
/// 2. Minimal Prayer Timeline Card: 5-point linear timeline with countdown wired to active settings
/// 3. Continue Reading Card: Last read Surah/Ayah with geometric rosette & direct resume
/// 4. Daily Sunnah Reflection Card: Verified Hadith snippet with non-gamified contemplation
/// 5. Quick access to Remembrance (Adhkar)
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final localeCode = Localizations.localeOf(context).languageCode;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hijriDateString = HijriDate.fromGregorian(DateTime.now()).format(localeCode);

    final location = ref.watch(userLocationProvider);
    final settings = ref.watch(appSettingsProvider);
    final prayerService = ref.watch(prayerTimeServiceProvider);
    final lastReadAsync = ref.watch(lastReadAyahProvider);

    final schedule = prayerService.calculateSchedule(
      latitude: location.latitude,
      longitude: location.longitude,
      timezoneId: location.timezoneId,
      date: DateTime.now(),
      calculationMethod: settings.calculationMethod,
      madhhab: settings.madhhab,
      manualAdjustmentMinutes: settings.manualAdjustmentMinutes,
    );

    return Scaffold(
      appBar: NoorAppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/noor_emblem_trans.png',
              height: 28,
              width: 28,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 8),
            Text(
              l10n.appName,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                letterSpacing: 1.5,
                color: isDark ? AppColors.gold : AppColors.tealPrimary,
              ),
            ),
          ],
        ),
        showSettings: true,
      ),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          // 1. Calm Greeting & Hijri Date Header
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.homeGreeting,
                  style: AppTypography.cardTitle(context).copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  hijriDateString,
                  style: AppTypography.bodySmall(context).copyWith(
                    color: isDark ? AppColors.gold : AppColors.goldMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          // 2. Minimal Prayer Timeline Card (synchronized with user location & settings)
          PrayerTimelineCard(
            schedule: schedule,
            onTap: () => context.go('/prayer'),
          ),
          const SizedBox(height: AppSpacing.md),

          // 3. Continue Reading Card (wired to last read position)
          lastReadAsync.when(
            data: (info) => ContinueReadingCard(
              surahName: info.surahNameEnglish,
              surahNameArabic: info.surahNameArabic,
              surahNumber: info.surahNumber,
              ayahNumber: info.ayahNumber,
              juzNumber: info.juzNumber,
              pageNumber: info.pageNumber,
              onResume: () {
                context.push('/quran/reader?surah=${info.surahNumber}&ayah=${info.ayahNumber}');
              },
            ),
            loading: () => const ContinueReadingCard(),
            error: (_, __) => const ContinueReadingCard(),
          ),
          const SizedBox(height: AppSpacing.md),

          // 4. Khatmah Progress & Goal
          const KhatmahCard(),
          const SizedBox(height: AppSpacing.md),

          // 5. Daily Sunnah Reflection Card
          const DailySunnahCard(),
          const SizedBox(height: AppSpacing.md),

          // 6. Daily Worship & Habit Tracker
          const DailyWorshipCard(),
          const SizedBox(height: AppSpacing.md),

          // 7. Remembrance Card
          AppCard(
            onTap: () => context.go('/adhkar'),
            padding: AppSpacing.cardPadding,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  ),
                  child: Icon(
                    Icons.spa_outlined,
                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.navRemembrance,
                        style: AppTypography.cardTitle(context),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.navAdhkar,
                        style: AppTypography.bodySmall(context),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}
