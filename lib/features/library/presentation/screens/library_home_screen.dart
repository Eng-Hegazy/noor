import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/navigation/app_shell.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_search_field.dart';
import '../../../../core/widgets/app_section_header.dart';
import '../../../../core/utils/perf_tracker.dart';
import '../../../../data/repositories/hadeethenc_repository.dart';

/// Library Hub Screen (المكتبة)
///
/// Central repository of authentic Islamic references, guides, tools, and app settings:
/// 1. Content grid: Hadith, 99 Names of Allah, Wudu/Prayer Guide, Hajj/Umrah, Calendar, Share Cards, Reciters.
/// 2. Settings & Verification: Appearance & Fonts, Prayer Calculations, Content Provenance, Local Backup.
class LibraryHomeScreen extends ConsumerStatefulWidget {
  const LibraryHomeScreen({super.key});

  @override
  ConsumerState<LibraryHomeScreen> createState() => _LibraryHomeScreenState();
}

class _LibraryHomeScreenState extends ConsumerState<LibraryHomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _filter = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _filter = _searchController.text.trim().toLowerCase();
      });
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(hadeethEncRepositoryProvider).initialize();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final contentItems = [
      (
        icon: Icons.auto_stories_rounded,
        iconBg: AppColors.indigoSubtle,
        iconColor: AppColors.indigoPrimary,
        titleAr: 'الأحاديث النبوية',
        titleEn: 'Prophetic Hadith',
        descAr: 'الأربعون النووية · المتن والتخريج',
        descEn: 'Forty Hadith of An-Nawawi with citations',
        route: '/hadith',
      ),
      (
        icon: Icons.stars_rounded,
        iconBg: AppColors.goldSubtle,
        iconColor: const Color(0xFFB58014),
        titleAr: 'أسماء الله الحسنى',
        titleEn: '99 Names of Allah',
        descAr: 'المعاني والأدلة القرآنية والنبوية',
        descEn: 'Divine attributes, meanings & scriptural proofs',
        route: '/names-of-allah',
      ),
      (
        icon: Icons.health_and_safety_rounded,
        iconBg: AppColors.goldSubtle,
        iconColor: const Color(0xFFB58014),
        titleAr: 'الرقية الشرعية',
        titleEn: 'Authentic Ruqyah',
        descAr: 'آيات وأدعية الشفاء المأثورة موثقة المصادر',
        descEn: 'Verified Quranic & Prophetic healing supplications',
        route: '/ruqyah',
      ),
      (
        icon: Icons.clean_hands_rounded,
        iconBg: AppColors.mintSubtle,
        iconColor: AppColors.mintPrimary,
        titleAr: 'دليل الوضوء والصلاة',
        titleEn: 'Prayer & Wudu Guide',
        descAr: 'خطوات عملية وأحكام الطهارة',
        descEn: 'Step-by-step purification and prayer guide',
        route: '/prayer-guide',
      ),
      (
        icon: Icons.mosque_rounded,
        iconBg: AppColors.lavenderSubtle,
        iconColor: const Color(0xFF7655B5),
        titleAr: 'دليل الحج والعمرة',
        titleEn: 'Hajj & Umrah Guide',
        descAr: 'دليل المناسك والأدعية دون إنترنت',
        descEn: 'Offline rituals, maps & supplications',
        route: '/hajj-umrah',
      ),
      (
        icon: Icons.calendar_month_rounded,
        iconBg: AppColors.indigoSubtle,
        iconColor: AppColors.indigoPrimary,
        titleAr: 'التقويم الهجري',
        titleEn: 'Hijri Calendar',
        descAr: 'المناسبات الدينية ومطابقة الهلال',
        descEn: 'Islamic months, occasions & moon sighting',
        route: '/calendar',
      ),
      (
        icon: Icons.style_rounded,
        iconBg: AppColors.goldSubtle,
        iconColor: const Color(0xFFB58014),
        titleAr: 'صانع بطاقات النشر',
        titleEn: 'Share Card Studio',
        descAr: 'مشاركة الآيات والأحاديث بصرياً',
        descEn: 'Generate elegant Quran & Hadith cards',
        route: '/sharing',
      ),
      (
        icon: Icons.record_voice_over_rounded,
        iconBg: AppColors.mintSubtle,
        iconColor: AppColors.mintPrimary,
        titleAr: 'القراء والتلاوات',
        titleEn: 'Reciters & Audio',
        descAr: 'إدارة وتنزيل التلاوات المعتمدة',
        descEn: 'Offline recitation audio manager',
        route: '/reciters',
      ),
      (
        icon: Icons.translate_rounded,
        iconBg: AppColors.lavenderSubtle,
        iconColor: const Color(0xFF7655B5),
        titleAr: 'الحروف والتجويد',
        titleEn: 'Alphabet & Tajweed',
        descAr: 'مخارج الحروف وقواعد الترتيل',
        descEn: 'Arabic phonetics & pronunciation primer',
        route: '/alphabet',
      ),
    ];

    final settingsItems = [
      (
        icon: Icons.tune_rounded,
        titleAr: 'التفضيلات العامة',
        titleEn: 'Preferences',
        descAr: 'المظهر الداكن/الفاتح · اللغة · الخط العربي',
        descEn: 'Theme, language, and reading font',
        route: '/settings',
      ),
      (
        icon: Icons.location_on_outlined,
        titleAr: 'الموقع وحساب المواقيت',
        titleEn: 'Location & Calculation',
        descAr: 'طرق الحساب الفقهية وتنبيهات الأذان',
        descEn: 'Calculation methods and adhan notifications',
        route: '/prayer',
      ),
      (
        icon: Icons.verified_outlined,
        titleAr: 'مصادر المحتوى والتراخيص',
        titleEn: 'Content Provenance & Licenses',
        descAr: 'سند وتوثيق كل مادة قرآنية وحديثية وتراخيصها',
        descEn: 'Authentic source citations and open licenses',
        route: '/provenance',
      ),
    ];

    final filteredContent = _filter.isEmpty
        ? contentItems
        : contentItems.where((item) {
            final t = isArabic ? item.titleAr : item.titleEn;
            final d = isArabic ? item.descAr : item.descEn;
            return t.toLowerCase().contains(_filter) || d.toLowerCase().contains(_filter);
          }).toList();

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
              l10n.navLibrary,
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
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
        children: [
          // Screen Header
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm, top: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isArabic ? 'المكتبة' : 'Library',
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
                      ? 'مراجع وأدوات منظمة، بمصادر ظاهرة وموثوقة'
                      : 'Structured references and tools with transparent sources',
                  style: AppTypography.bodySmall(context).copyWith(
                    color: AppColors.textSecondary(context),
                  ),
                ),
              ],
            ),
          ),

          // Search Bar
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: AppSearchField(
              controller: _searchController,
              hintText: isArabic ? 'ابحث في محتوى نور...' : 'Search Noor content...',
              onClear: () {
                _searchController.clear();
              },
            ),
          ),

          // Section 1: Content Grid
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isArabic ? 'المحتوى والمعرفة' : 'Content & Knowledge',
                style: AppTypography.cardTitle(context).copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),

          // 2-Column Responsive Grid with Unified Card Heights
          LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = constraints.maxWidth > 500 ? 3 : 2;

              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filteredContent.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  mainAxisExtent: 142,
                ),
                itemBuilder: (context, index) {
                  final item = filteredContent[index];
                  final title = isArabic ? item.titleAr : item.titleEn;
                  final desc = isArabic ? item.descAr : item.descEn;

                  return AppCard(
                    onTap: () {
                      if (item.route == '/hadith') {
                        PerfTracker.start('OpenHadithScreen');
                      }
                      context.push(item.route);
                    },
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkSurfaceSubtle : item.iconBg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            item.icon,
                            color: isDark ? AppColors.accent(context) : item.iconColor,
                            size: 20,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          title,
                          style: AppTypography.cardTitle(context).copyWith(
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          desc,
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary(context),
                            height: 1.25,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),

          const SizedBox(height: AppSpacing.lg),

          // Section 2: Noor Settings & Verification
          AppSectionHeader(
            title: isArabic ? 'إعدادات نور والتوثيق' : 'Settings & Verification',
            subtitle: isArabic
                ? 'تخصيص التطبيق، شفافية المصادر، والنسخ الاحتياطي'
                : 'App personalization, provenance, and local backup',
            icon: Icons.shield_outlined,
          ),
          const SizedBox(height: AppSpacing.xs),
          ...settingsItems.map((item) {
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
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkSurfaceSubtle
                            : AppColors.lightSurfaceSubtle,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        item.icon,
                        color: AppColors.accent(context),
                        size: 20,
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

          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}
