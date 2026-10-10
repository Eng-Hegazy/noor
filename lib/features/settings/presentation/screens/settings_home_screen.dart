import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/providers/settings_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';

/// The production Settings screen for NOOR.
///
/// Features:
/// 1. Appearance / Theme selection (Light, Dark, System) - persisted to SQLite & live app update
/// 2. Language switching (English, Arabic) - persisted to SQLite & live app update
/// 3. Prayer calculation method & jurisprudence selection - persisted to SQLite with localized titles
/// 4. Explicit Content & Typography Licensing (Tanzil CC BY 3.0, bundled Amiri OFL 1.1)
/// 5. Privacy & Sadaqah Jariyah pledge
class SettingsHomeScreen extends ConsumerWidget {
  const SettingsHomeScreen({super.key});

  static String _methodDisplayName(String key, bool isArabic) {
    switch (key) {
      case 'egyptian':
        return isArabic ? 'الهيئة المصرية العامة للمساحة' : 'Egyptian General Authority of Survey';
      case 'umm_al_qura':
        return isArabic ? 'جامعة أم القرى بمكة المكرمة' : 'Umm al-Qura University, Makkah';
      case 'karachi':
        return isArabic ? 'جامعة العلوم الإسلامية بكراتشي' : 'University of Islamic Sciences, Karachi';
      case 'north_america':
        return isArabic ? 'أمريكا الشمالية (ISNA)' : 'North America (ISNA)';
      case 'dubai':
        return isArabic ? 'دبي' : 'Dubai';
      case 'turkiye':
        return isArabic ? 'الشؤون الدينية التركية (Diyanet)' : 'Turkiye (Diyanet)';
      case 'muslim_world_league':
      default:
        return isArabic ? 'رابطة العالم الإسلامي' : 'Muslim World League';
    }
  }

  void _showMethodDialog(BuildContext context, WidgetRef ref, String currentMethod, bool isArabic) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final methods = [
      ('muslim_world_league', isArabic ? 'رابطة العالم الإسلامي' : 'Muslim World League'),
      ('egyptian', isArabic ? 'الهيئة المصرية العامة للمساحة' : 'Egyptian General Authority of Survey'),
      ('umm_al_qura', isArabic ? 'جامعة أم القرى بمكة المكرمة' : 'Umm al-Qura University, Makkah'),
      ('karachi', isArabic ? 'جامعة العلوم الإسلامية بكراتشي' : 'University of Islamic Sciences, Karachi'),
      ('north_america', isArabic ? 'أمريكا الشمالية (ISNA)' : 'North America (ISNA)'),
      ('dubai', isArabic ? 'دبي' : 'Dubai'),
      ('turkiye', isArabic ? 'الشؤون الدينية التركية (Diyanet)' : 'Turkiye (Diyanet)'),
    ];

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          title: Text(isArabic ? 'طريقة الحساب' : 'Calculation Method'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: methods.map((m) {
                final isSelected = currentMethod == m.$1;
                return ListTile(
                  title: Text(m.$2),
                  trailing: isSelected
                      ? Icon(Icons.check, color: isDark ? AppColors.gold : AppColors.tealPrimary)
                      : null,
                  onTap: () {
                    ref.read(appSettingsProvider.notifier).setCalculationMethod(m.$1);
                    Navigator.pop(dialogContext);
                  },
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }

  void _showMadhhabDialog(BuildContext context, WidgetRef ref, String currentMadhhab, bool isArabic) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          title: Text(isArabic ? 'مذهب صلاة العصر' : 'Asr Madhhab'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(
                  isArabic
                      ? 'الجمهور (الشافعي / المالكي / الحنبلي)'
                      : 'Shafi`i / Maliki / Hanbali (Standard)',
                ),
                subtitle: Text(
                  isArabic ? 'طول ظل الشيء مثله (1x)' : 'Shadow length factor 1x',
                ),
                trailing: currentMadhhab == 'shafi'
                    ? Icon(Icons.check, color: isDark ? AppColors.gold : AppColors.tealPrimary)
                    : null,
                onTap: () {
                  ref.read(appSettingsProvider.notifier).setMadhhab('shafi');
                  Navigator.pop(dialogContext);
                },
              ),
              ListTile(
                title: Text(isArabic ? 'الحنفي' : 'Hanafi'),
                subtitle: Text(
                  isArabic ? 'طول ظل الشيء مثليه (2x)' : 'Shadow length factor 2x',
                ),
                trailing: currentMadhhab == 'hanafi'
                    ? Icon(Icons.check, color: isDark ? AppColors.gold : AppColors.tealPrimary)
                    : null,
                onTap: () {
                  ref.read(appSettingsProvider.notifier).setMadhhab('hanafi');
                  Navigator.pop(dialogContext);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final settings = ref.watch(appSettingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settingsTitle),
      ),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          // Section: Language
          _buildSectionHeader(isArabic ? 'اللغة' : 'Language / اللغة', context),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  settings.languageCode == 'ar' ? 'العربية' : 'English',
                  style: AppTypography.titleMedium(context),
                ),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'en', label: Text('English')),
                    ButtonSegment(value: 'ar', label: Text('العربية')),
                  ],
                  selected: {settings.languageCode},
                  onSelectionChanged: (val) {
                    ref.read(appSettingsProvider.notifier).setLanguage(val.first);
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Section: Appearance
          _buildSectionHeader(isArabic ? 'المظهر' : 'Appearance', context),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isArabic ? 'النمط' : 'Theme',
                  style: AppTypography.titleMedium(context),
                ),
                SegmentedButton<String>(
                  segments: [
                    ButtonSegment(
                      value: 'system',
                      icon: const Icon(Icons.brightness_auto, size: 16),
                      label: Text(isArabic ? 'تلقائي' : 'System'),
                    ),
                    ButtonSegment(
                      value: 'light',
                      icon: const Icon(Icons.light_mode, size: 16),
                      label: Text(isArabic ? 'فاتح' : 'Light'),
                    ),
                    ButtonSegment(
                      value: 'dark',
                      icon: const Icon(Icons.dark_mode, size: 16),
                      label: Text(isArabic ? 'داكن' : 'Dark'),
                    ),
                  ],
                  selected: {settings.themeMode},
                  onSelectionChanged: (val) {
                    ref.read(appSettingsProvider.notifier).setThemeMode(val.first);
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Section: Prayer & Jurisprudence
          _buildSectionHeader(
            isArabic ? 'مواقيت الصلاة والفقه' : 'Prayer Calculation & Jurisprudence',
            context,
          ),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  title: Text(l10n.prayerCalculationMethod),
                  subtitle: Text(
                    isArabic
                        ? _methodDisplayName(settings.calculationMethod, true)
                        : settings.calculationMethod.replaceAll('_', ' ').toUpperCase(),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showMethodDialog(context, ref, settings.calculationMethod, isArabic),
                ),
                const Divider(height: 1),
                ListTile(
                  title: Text(l10n.prayerMadhhab),
                  subtitle: Text(
                    settings.madhhab == 'hanafi'
                        ? (isArabic ? 'الحنفي (2x)' : 'Hanafi (2x)')
                        : (isArabic ? 'الجمهور: الشافعي والمالكي والحنبلي (1x)' : 'Shafi / Hanbali / Maliki (1x)'),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showMadhhabDialog(context, ref, settings.madhhab, isArabic),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Section: Content Integrity & Legal Licensing
          _buildSectionHeader(l10n.contentAndLicensing, context),
          AppCard(
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.verified_outlined,
                      size: 20,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      'Tanzil Project (CC BY 3.0)',
                      style: AppTypography.titleMedium(context),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  isArabic
                      ? 'النص القرآني برواية حفص عن عاصم محفوظ حرفياً من مشروع تنزيل (https://tanzil.net) بموجب رخصة المشاع الإبداعي 3.0 (CC BY 3.0). حقوق النشر © 2007-2024 مشروع تنزيل. النص القرآني غير قابل للتعديل.'
                      : 'Holy Quran Arabic text in Hafs recitation sourced from Tanzil Project (https://tanzil.net) under Creative Commons Attribution 3.0 (CC BY 3.0). Copyright © 2007-2024 Tanzil Project. Preserved verbatim without modification.',
                  style: AppTypography.bodySmall(context),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Icon(
                      Icons.translate,
                      size: 20,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      'English Translation (Public Domain)',
                      style: AppTypography.titleMedium(context),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  isArabic
                      ? 'ترجمة معاني القرآن الكريم بقلم محمد مارمادوك بيكثول (1930) المعتمدة من الأزهر الشريف، واقعة في الملك العام في الدول ذات مدة حماية 70 عاماً بعد وفاة المؤلف أو أقل (تشمل أمريكا وبريطانيا والاتحاد الأوروبي ومصر والسعودية). منقولة عن موقع تنزيل (en.pickthall).'
                      : 'The Meaning of the Glorious Koran (1930) translated by Mohammed Marmaduke Pickthall, approved by Al-Azhar; public domain in jurisdictions with copyright terms of Life+70 or less (including US, UK, EU, MENA). Sourced from Tanzil.net (en.pickthall).',
                  style: AppTypography.bodySmall(context),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Icon(
                      Icons.font_download_outlined,
                      size: 20,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      'Amiri Quran Typeface (SIL OFL 1.1)',
                      style: AppTypography.titleMedium(context),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  isArabic
                      ? 'ملفات الخطوط (AmiriQuran-Regular و Amiri-Regular و Amiri-Bold) مدمجة بالكامل دون اتصال تحت رخصة الخط المفتوح SIL Open Font License 1.1.'
                      : 'Font files (AmiriQuran-Regular, Amiri-Regular, and Amiri-Bold) are bundled offline under the SIL Open Font License 1.1.',
                  style: AppTypography.bodySmall(context),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Icon(
                      Icons.security_outlined,
                      size: 20,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      'Commercial Rights Clearance',
                      style: AppTypography.titleMedium(context),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  isArabic
                      ? 'تم تدقيق كافة محتويات التطبيق وحزم البيانات والخطوط والمكتبات للتأكد من خلوها من أي قيود تمنع التوزيع التجاري، واستبعاد أي نصوص مشروطة بالمشاركة بالمثل (CC BY-SA).'
                      : 'All bundled datasets, typefaces, and dependencies have been verified for unencumbered commercial distribution. Copyleft (CC BY-SA) transliteration assets are excluded.',
                  style: AppTypography.bodySmall(context),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Section: About & Sadaqah Jariyah Pledge
          _buildSectionHeader(isArabic ? 'عن نور' : 'About NOOR (نور)', context),
          AppCard(
            backgroundColor: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.volunteer_activism_outlined,
                      size: 22,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      isArabic ? 'صدقة جارية' : 'Sadaqah Jariyah (صدقة جارية)',
                      style: AppTypography.titleMedium(context).copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  isArabic
                      ? 'تطبيق نور إسلامي مجاني بالكامل، مصمم ليعمل بدون إنترنت بنسبة ١٠٠٪، خالٍ تماماً من الإعلانات والتتبع وجمع البيانات، وبدون أي محتوى ديني مُولّد آلياً. جميع النصوص مستمدة ومحققة من المصادر الإسلامية المعتمدة.'
                      : 'NOOR is completely free, 100% offline-first, built with zero ads, zero tracking, zero telemetries, and zero AI-generated religious content. All religious texts are strictly preserved from verified traditional sources.',
                  style: AppTypography.bodySmall(context).copyWith(
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  isArabic
                      ? 'الإصدار 1.0.0 • نسخة الإنتاج المعتمدة'
                      : 'Version 1.0.0 • Production Release',
                  style: AppTypography.caption(context).copyWith(
                    color: isDark ? AppColors.gold : AppColors.goldMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm, left: 4, right: 4),
      child: Text(
        title,
        style: AppTypography.cardTitle(context).copyWith(
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
