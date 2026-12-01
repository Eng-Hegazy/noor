import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/accessibility/accessible_tap_target.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/navigation/app_shell.dart';
import '../../../../core/providers/calendar_providers.dart';
import '../../../../core/providers/database_providers.dart';
import '../../../../core/providers/location_provider.dart';
import '../../../../core/providers/settings_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_section_header.dart';
import '../../../../data/models/home_card_item.dart';
import '../../../../data/repositories/home_config_repository.dart';
import '../../../../services/calendar/hijri_date.dart';
import '../../../../services/widgets/app_widget_sync_service.dart';
import '../../../../core/utils/perf_tracker.dart';
import '../widgets/continue_reading_card.dart';
import '../widgets/daily_sunnah_card.dart';
import '../widgets/daily_worship_card.dart';
import '../widgets/jummah_card.dart';
import '../widgets/khatmah_card.dart';
import '../widgets/personal_habits_home_card.dart';
import '../widgets/prayer_timeline_card.dart';

/// The production Home screen for NOOR with customizable cards and ordering.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static String? _lastSyncedWidgetKey;
  static bool _coldLaunchTracked = false;

  void _showCustomizeCardsSheet(BuildContext context, WidgetRef ref, bool isArabic) {
    PerfTracker.start('OpenCustomizeCardsSheet');
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusLg)),
      ),
      builder: (sheetCtx) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          PerfTracker.finish('OpenCustomizeCardsSheet', 'SheetUsable');
        });
        return Consumer(
          builder: (context, ref, _) {
            final configs = ref.watch(homeCardConfigsProvider);
            final notifier = ref.read(homeCardConfigsProvider.notifier);

            String cardTitle(HomeCardType type) {
              switch (type) {
                case HomeCardType.prayerTimeline:
                  return isArabic ? 'مواقيت الصلاة ومخطط الوقت' : 'Prayer Times Timeline';
                case HomeCardType.continueReading:
                  return isArabic ? 'متابعة قراءة القرآن' : 'Continue Reading Quran';
                case HomeCardType.khatmah:
                  return isArabic ? 'خطة الختمة القرآنية' : 'Quran Khatmah Plan';
                case HomeCardType.dailySunnah:
                  return isArabic ? 'سُـنّة اليوم والتأمل' : 'Daily Sunnah Reflection';
                case HomeCardType.dailyWorship:
                  return isArabic ? 'ورد العبادة اليومي' : 'Daily Worship Tracking';
                case HomeCardType.personalHabits:
                  return isArabic ? 'العادات والمبرات الشخصية' : 'Personal Habits & Deeds';
                case HomeCardType.quickRemembrance:
                  return isArabic ? 'الأذكار والتسبيح' : 'Remembrance & Adhkar';
                case HomeCardType.jummahTools:
                  return isArabic ? 'سنن وآداب الجمعة' : 'Friday (Jumu\'ah) Tools';
                case HomeCardType.ramadanTracker:
                  return isArabic ? 'متابعة الصيام ورمضان' : 'Fasting & Ramadan Tracker';
                default:
                  return type.name;
              }
            }

            final nonGreeting = configs.where((c) => c.type != HomeCardType.greeting).toList();

            return SafeArea(
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.75,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkDivider : AppColors.lightDivider,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            isArabic ? 'تخصيص بطاقات الواجهة' : 'Customize Home Cards',
                            style: AppTypography.cardTitle(context).copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextButton(
                            onPressed: () => notifier.resetToDefaults(),
                            child: Text(isArabic ? 'إعادة ضبط' : 'Reset'),
                          ),
                        ],
                      ),
                      Text(
                        isArabic
                            ? 'اسحب لتغيير ترتيب البطاقات أو استخدم المفتاح لإخفائها'
                            : 'Drag to reorder cards or toggle switches to show/hide',
                        style: AppTypography.caption(context),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: ReorderableListView.builder(
                          itemCount: nonGreeting.length,
                          // ignore: deprecated_member_use
                          onReorder: (oldIdx, newIdx) => notifier.reorderCards(oldIdx + 1, newIdx + 1),
                          itemBuilder: (context, index) {
                            final c = nonGreeting[index];
                            return ListTile(
                              key: ValueKey(c.type),
                              leading: const Icon(Icons.drag_handle_rounded),
                              title: Text(cardTitle(c.type)),
                              trailing: Switch(
                                value: c.isVisible,
                                onChanged: (_) => notifier.toggleCardVisibility(c.type),
                              ),
                            );
                          },
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(sheetCtx),
                        child: Text(isArabic ? 'تم' : 'Done'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final localeCode = Localizations.localeOf(context).languageCode;
    final isArabic = localeCode.startsWith('ar');
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final adjustment = ref.watch(crescentAdjustmentProvider);
    final hijriDateString =
        HijriDate.fromGregorian(DateTime.now(), adjustmentDays: adjustment).format(localeCode);

    final location = ref.watch(userLocationProvider);
    final settings = ref.watch(appSettingsProvider);
    final prayerService = ref.watch(prayerTimeServiceProvider);
    final lastReadAsync = ref.watch(lastReadAyahProvider);
    final cardConfigs = ref.watch(homeCardConfigsProvider);

    final schedule = prayerService.calculateSchedule(
      latitude: location.latitude,
      longitude: location.longitude,
      timezoneId: location.timezoneId,
      date: DateTime.now(),
      calculationMethod: settings.calculationMethod,
      madhhab: settings.madhhab,
      manualAdjustmentMinutes: settings.manualAdjustmentMinutes,
    );

    final now = DateTime.now();
    final syncKey = '${schedule.nextPrayer?.name}_${schedule.timeForNextPrayer.millisecondsSinceEpoch}_$localeCode';
    if (_lastSyncedWidgetKey != syncKey) {
      _lastSyncedWidgetKey = syncKey;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(
          const AppWidgetSyncService().syncPrayerWidgetData(
            schedule: schedule,
            currentTime: now,
            localeCode: localeCode,
            crescentAdjustment: adjustment,
          ),
        );
      });
    }

    if (!_coldLaunchTracked) {
      _coldLaunchTracked = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        PerfTracker.finish('ColdLaunch', 'HomeScreenUsable');
      });
    }

    Widget buildCardWidget(HomeCardType type) {
      switch (type) {
        case HomeCardType.prayerTimeline:
          return PrayerTimelineCard(
            schedule: schedule,
            onTap: () {
              PerfTracker.start('OpenPrayerScreen');
              context.push('/prayer');
            },
          );
        case HomeCardType.continueReading:
          return lastReadAsync.when(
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
          );
        case HomeCardType.khatmah:
          return const KhatmahCard();
        case HomeCardType.dailySunnah:
          return const DailySunnahCard();
        case HomeCardType.dailyWorship:
          return const DailyWorshipCard();
        case HomeCardType.personalHabits:
          return const PersonalHabitsHomeCard();
        case HomeCardType.jummahTools:
          return const JummahCard();
        case HomeCardType.quickRemembrance:
          return AppCard(
            onTap: () => context.push('/adhkar'),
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
          );
        case HomeCardType.ramadanTracker:
          return AppCard(
            onTap: () => context.push('/ramadan'),
            padding: AppSpacing.cardPadding,
            child: Row(
              children: [
                Icon(
                  Icons.nights_stay_outlined,
                  color: isDark ? AppColors.gold : AppColors.tealPrimary,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isArabic ? 'رمضان ومتابعة الصيام' : 'Ramadan & Fasting Hub',
                        style: AppTypography.cardTitle(context),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isArabic
                            ? 'العد التنازلي للإفطار والسحور، تسجيل الصيام، وأدعية الإفطار المأثورة'
                            : 'Iftar countdown, daily fast log, and authentic Duas',
                        style: AppTypography.caption(context),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          );
        default:
          return const SizedBox.shrink();
      }
    }

    final activeConfigs = cardConfigs
        .where((c) => c.isVisible && c.type != HomeCardType.greeting)
        .toList();

    final homeItems = <WidgetBuilder>[
      // 1. Fresh Greeting & Hijri Date Header Card
      (context) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md, top: 4),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.cardBorder(context),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.homeGreeting,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary(context),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    hijriDateString,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary(context),
                    ),
                  ),
                ],
              ),
              InkWell(
                onTap: () => context.push('/prayer'),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.accentSubtle(context),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.accentBorder(context)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.location_on_rounded,
                        size: 14,
                        color: AppColors.accent(context),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        location.isConfigured && location.latitude != null && location.longitude != null
                            ? '${location.latitude!.toStringAsFixed(1)}°, ${location.longitude!.toStringAsFixed(1)}°'
                            : (isArabic ? 'الموقع' : 'Location'),
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.accent(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),

      // Lazy rendered active cards in user-specified order
      ...activeConfigs.map(
        (c) => (BuildContext context) {
          final card = Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: buildCardWidget(c.type),
          );
          if (c.type == HomeCardType.dailySunnah) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                card,
                _buildQuickActionsHub(context, isArabic, isDark),
              ],
            );
          }
          return card;
        },
      ),

      if (!activeConfigs.any((c) => c.type == HomeCardType.dailySunnah))
        (context) => _buildQuickActionsHub(context, isArabic, isDark),

      (context) => Padding(
        padding: const EdgeInsets.only(top: AppSpacing.sm, bottom: AppSpacing.lg),
        child: _buildKnowledgeHub(context, isArabic, isDark),
      ),
    ];

    return Scaffold(
      appBar: NoorAppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/noor_app_icon.png',
                height: 28,
                width: 28,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Image.asset(
                  'assets/images/noor_emblem.png',
                  height: 28,
                  width: 28,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              l10n.appName,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                letterSpacing: 1.5,
                color: isDark ? AppColors.darkTextPrimary : AppColors.navyPrimary,
              ),
            ),
          ],
        ),
        actions: [
          AccessibleTapTarget(
            semanticLabel: isArabic ? 'تخصيص البطاقات' : 'Customize Cards',
            onTap: () => _showCustomizeCardsSheet(context, ref, isArabic),
            child: const Icon(Icons.tune_rounded),
          ),
          const SizedBox(width: 8),
        ],
        showSettings: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 88), // Generous bottom padding
        itemCount: homeItems.length,
        itemBuilder: (context, index) => homeItems[index](context),
      ),
    );
  }

  Widget _buildQuickActionsHub(BuildContext context, bool isArabic, bool isDark) {
    // 4 Primary prototype actions
    final primaryActions = [
      (
        icon: Icons.menu_book_rounded,
        iconBg: AppColors.indigoSubtle,
        iconColor: AppColors.indigoPrimary,
        labelEn: 'Quran',
        labelAr: 'القرآن',
        onTap: () => context.go('/quran'),
      ),
      (
        icon: Icons.spa_rounded,
        iconBg: AppColors.mintSubtle,
        iconColor: AppColors.mintPrimary,
        labelEn: 'Adhkar',
        labelAr: 'الأذكار',
        onTap: () => context.push('/adhkar'),
      ),
      (
        icon: Icons.fingerprint_rounded,
        iconBg: AppColors.goldSubtle,
        iconColor: const Color(0xFFB58014),
        labelEn: 'Tasbeeh',
        labelAr: 'التسبيح',
        onTap: () => context.push('/tasbeeh'),
      ),
      (
        icon: Icons.explore_rounded,
        iconBg: AppColors.lavenderSubtle,
        iconColor: const Color(0xFF7655B5),
        labelEn: 'Qibla',
        labelAr: 'القبلة',
        onTap: () => context.push('/qibla'),
      ),
    ];

    final secondaryActions = [
      (
        icon: Icons.nights_stay_rounded,
        labelEn: 'Ramadan & Fasting',
        labelAr: 'رمضان والصيام',
        onTap: () => context.push('/ramadan'),
      ),
      (
        icon: Icons.health_and_safety_rounded,
        labelEn: 'Ruqyah',
        labelAr: 'الرقية الشرعية',
        onTap: () => context.push('/ruqyah'),
      ),
      (
        icon: Icons.flight_takeoff_rounded,
        labelEn: 'Travel Hub',
        labelAr: 'رفيق السفر',
        onTap: () => context.push('/travel'),
      ),
      (
        icon: Icons.volunteer_activism_rounded,
        labelEn: 'Good Deeds',
        labelAr: 'المبرات والأعمال',
        onTap: () => context.push('/good-deeds'),
      ),
      (
        icon: Icons.style_rounded,
        labelEn: 'Share Cards',
        labelAr: 'بطاقات النشر',
        onTap: () => context.push('/sharing'),
      ),
      (
        icon: Icons.record_voice_over_rounded,
        labelEn: 'Reciters & Audio',
        labelAr: 'القراء والتلاوات',
        onTap: () => context.push('/reciters'),
      ),
      (
        icon: Icons.verified_outlined,
        labelEn: 'Provenance',
        labelAr: 'توثيق المصادر',
        onTap: () => context.push('/provenance'),
      ),
    ];

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Text(
              isArabic ? 'الوصول السريع' : 'Quick Access',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.4,
                color: AppColors.accent(context),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // 4-item grid matching prototype
          Row(
            children: primaryActions.map((act) {
              final label = isArabic ? act.labelAr : act.labelEn;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: AppCard(
                    onTap: act.onTap,
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkSurfaceSubtle : act.iconBg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Icon(
                              act.icon,
                              size: 22,
                              color: isDark ? AppColors.accent(context) : act.iconColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary(context),
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 10),

          // Secondary quick actions row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: secondaryActions.map((act) {
                final label = isArabic ? act.labelAr : act.labelEn;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: AccessibleTapTarget(
                    semanticLabel: label,
                    onTap: act.onTap,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
                        borderRadius: BorderRadius.circular(10), // Unified 10px rounded tag
                        border: Border.all(
                          color: AppColors.cardBorder(context),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            act.icon,
                            size: 16,
                            color: AppColors.accent(context),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            label,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKnowledgeHub(BuildContext context, bool isArabic, bool isDark) {
    final guides = [
      (
        icon: Icons.auto_stories_rounded,
        titleAr: 'الأربعون النووية',
        titleEn: 'Forty Hadith of An-Nawawi',
        subtitleAr: 'الأحاديث النبوية الصحيحة مع التخريج والفوائد',
        subtitleEn: 'Authentic prophetic hadiths with citations',
        route: '/hadith',
      ),
      (
        icon: Icons.stars_rounded,
        titleAr: 'أسماء الله الحسنى ومعانيها',
        titleEn: '99 Names of Allah & Meanings',
        subtitleAr: 'شرح الأسماء الحسنى وأدلتها من القرآن والسنة',
        subtitleEn: 'Divine attributes, meanings, and proofs',
        route: '/names-of-allah',
      ),
      (
        icon: Icons.clean_hands_rounded,
        titleAr: 'دليل صفة الوضوء والصلاة',
        titleEn: 'Wudu & Prayer Step-by-Step Guide',
        subtitleAr: 'دليل مرئي وتطبيقي لأحكام الطهارة والصلاة',
        subtitleEn: 'Illustrated guide to purification and prayer',
        route: '/prayer-guide',
      ),
      (
        icon: Icons.mosque_rounded,
        titleAr: 'دليل الحج والعمرة التفاعلي',
        titleEn: 'Hajj & Umrah Interactive Guide',
        subtitleAr: 'مناسك الحج والعمرة خطوة بخطوة مع الأدعية المأثورة',
        subtitleEn: 'Step-by-step pilgrimage rituals and supplications',
        route: '/hajj-umrah',
      ),
      (
        icon: Icons.translate_rounded,
        titleAr: 'الحروف العربية والتجويد',
        titleEn: 'Arabic Alphabet & Tajweed Primer',
        subtitleAr: 'مخارج الحروف وصفاتها وقواعد التلاوة الأساسية',
        subtitleEn: 'Phonetics, articulation points, and tajweed rules',
        route: '/alphabet',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(
          title: isArabic ? 'المعرفة الإسلامية والأدلة العملية' : 'Islamic Knowledge & Guides',
          subtitle: isArabic ? 'أدلة إرشادية موثوقة ومبسطة للمسلم المعاصر' : 'Authentic practical guides and learning library',
          icon: Icons.menu_book_rounded,
        ),
        const SizedBox(height: AppSpacing.xs),
        ...guides.map((g) {
          final title = isArabic ? g.titleAr : g.titleEn;
          final subtitle = isArabic ? g.subtitleAr : g.subtitleEn;

          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: AppCard(
              onTap: () => context.push(g.route),
              padding: const EdgeInsets.all(AppSpacing.sm + 2),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.accentSubtle(context),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.accentBorder(context)),
                    ),
                    child: Icon(g.icon, size: 22, color: AppColors.accent(context)),
                  ),
                  const SizedBox(width: AppSpacing.sm + 2),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: AppTypography.cardTitle(context).copyWith(
                            fontSize: 14.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: AppTypography.caption(context),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: AppColors.textSecondary(context),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
