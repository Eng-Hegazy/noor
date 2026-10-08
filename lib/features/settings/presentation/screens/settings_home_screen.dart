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
/// 3. Prayer calculation method & jurisprudence selection - persisted to SQLite
/// 4. Explicit Content & Typography Licensing (Tanzil CC BY 3.0, Amiri OFL 1.1)
/// 5. Privacy & Sadaqah Jariyah pledge
class SettingsHomeScreen extends ConsumerWidget {
  const SettingsHomeScreen({super.key});

  void _showMethodDialog(BuildContext context, WidgetRef ref, String currentMethod) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final methods = [
      ('muslim_world_league', 'Muslim World League'),
      ('egyptian', 'Egyptian General Authority of Survey'),
      ('umm_al_qura', 'Umm al-Qura University, Makkah'),
      ('karachi', 'University of Islamic Sciences, Karachi'),
      ('north_america', 'North America (ISNA)'),
      ('dubai', 'Dubai'),
      ('turkiye', 'Turkiye (Diyanet)'),
    ];

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          title: const Text('Calculation Method'),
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

  void _showMadhhabDialog(BuildContext context, WidgetRef ref, String currentMadhhab) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          title: const Text('Asr Madhhab'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('Shafi`i / Maliki / Hanbali (Standard)'),
                subtitle: const Text('Shadow length factor 1x'),
                trailing: currentMadhhab == 'shafi'
                    ? Icon(Icons.check, color: isDark ? AppColors.gold : AppColors.tealPrimary)
                    : null,
                onTap: () {
                  ref.read(appSettingsProvider.notifier).setMadhhab('shafi');
                  Navigator.pop(dialogContext);
                },
              ),
              ListTile(
                title: const Text('Hanafi'),
                subtitle: const Text('Shadow length factor 2x'),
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
    final settings = ref.watch(appSettingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settingsTitle),
      ),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          // Section: Language
          _buildSectionHeader('Language / اللغة', context),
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
          _buildSectionHeader('Appearance', context),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Theme',
                  style: AppTypography.titleMedium(context),
                ),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'system', icon: Icon(Icons.brightness_auto, size: 16)),
                    ButtonSegment(value: 'light', icon: Icon(Icons.light_mode, size: 16)),
                    ButtonSegment(value: 'dark', icon: Icon(Icons.dark_mode, size: 16)),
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
          _buildSectionHeader('Prayer Calculation & Jurisprudence', context),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  title: Text(l10n.prayerCalculationMethod),
                  subtitle: Text(settings.calculationMethod.replaceAll('_', ' ').toUpperCase()),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showMethodDialog(context, ref, settings.calculationMethod),
                ),
                const Divider(height: 1),
                ListTile(
                  title: Text(l10n.prayerMadhhab),
                  subtitle: Text(settings.madhhab == 'hanafi' ? 'Hanafi' : 'Shafi / Hanbali / Maliki'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showMadhhabDialog(context, ref, settings.madhhab),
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
                  l10n.tanzilAttributionNotice,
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
                  l10n.amiriFontAttributionNotice,
                  style: AppTypography.bodySmall(context),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Section: About & Sadaqah Jariyah Pledge
          _buildSectionHeader('About NOOR (نور)', context),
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
                      'Sadaqah Jariyah (صدقة جارية)',
                      style: AppTypography.titleMedium(context).copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'NOOR is completely free, 100% offline-first, built with zero ads, zero tracking, zero telemetries, and zero AI-generated religious content. All religious texts are strictly preserved from verified traditional sources.',
                  style: AppTypography.bodySmall(context).copyWith(
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Version 0.1.0 (Build 1) • Production Foundation',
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
