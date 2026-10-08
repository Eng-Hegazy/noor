import 'package:adhan_dart/adhan_dart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/accessibility/accessible_tap_target.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/navigation/app_shell.dart';
import '../../../../core/providers/database_providers.dart';
import '../../../../core/providers/location_provider.dart';
import '../../../../core/providers/notification_providers.dart';
import '../../../../core/providers/settings_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../services/location/location_service.dart';
import '../../../../services/prayer/prayer_time_service.dart';
import '../../../qibla/presentation/widgets/qibla_compass.dart';

/// The production Prayer & Qibla screen for NOOR.
///
/// Features:
/// 1. Full daily prayer timetable (Fajr, Sunrise, Dhuhr, Asr, Maghrib, Isha)
/// 2. Next prayer countdown banner
/// 3. Tabbed toggle between Prayer Schedule and Qibla Compass
/// 4. Calculation method selector & manual location fallback
/// 5. Restrained notification toggles persisted via SettingsRepository
/// 6. Explicit GPS detection & city presets (no silent Makkah fallback)
class PrayerHomeScreen extends ConsumerStatefulWidget {
  const PrayerHomeScreen({this.initialTab = 0, super.key});

  final int initialTab;

  @override
  ConsumerState<PrayerHomeScreen> createState() => _PrayerHomeScreenState();
}

class _PrayerHomeScreenState extends ConsumerState<PrayerHomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 1),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  PrayerSchedule _getSchedule(UserLocation location, AppSettingsState settings) {
    final service = ref.read(prayerTimeServiceProvider);
    return service.calculateSchedule(
      latitude: location.latitude,
      longitude: location.longitude,
      date: DateTime.now(),
      calculationMethod: settings.calculationMethod,
      madhhab: settings.madhhab,
      manualAdjustmentMinutes: settings.manualAdjustmentMinutes,
    );
  }

  String _formatPrayerName(Prayer prayer, bool isArabic) {
    switch (prayer) {
      case Prayer.fajr:
      case Prayer.fajrAfter:
        return isArabic ? 'الفجر' : 'Fajr';
      case Prayer.sunrise:
        return isArabic ? 'الشروق' : 'Sunrise';
      case Prayer.dhuhr:
        return isArabic ? 'الظهر' : 'Dhuhr';
      case Prayer.asr:
        return isArabic ? 'العصر' : 'Asr';
      case Prayer.maghrib:
        return isArabic ? 'المغرب' : 'Maghrib';
      case Prayer.isha:
      case Prayer.ishaBefore:
        return isArabic ? 'العشاء' : 'Isha';
    }
  }

  String _getMethodDisplayName(String method) {
    switch (method) {
      case 'egyptian':
        return 'Egyptian General Authority';
      case 'karachi':
        return 'Univ. of Islamic Sciences, Karachi';
      case 'umm_al_qura':
        return 'Umm al-Qura (Makkah)';
      case 'dubai':
        return 'Dubai';
      case 'north_america':
        return 'ISNA (North America)';
      case 'turkiye':
      case 'turkey':
        return 'Diyanet (Turkiye)';
      case 'muslim_world_league':
      default:
        return 'Muslim World League';
    }
  }

  void _showMethodSelector(BuildContext context, String currentMethod) {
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

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusLg)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: AppSpacing.screenPadding,
            children: [
              Text(
                'Calculation Method',
                style: AppTypography.cardTitle(context),
              ),
              const SizedBox(height: AppSpacing.sm),
              for (final (id, name) in methods)
                ListTile(
                  title: Text(name),
                  trailing: currentMethod == id
                      ? const Icon(Icons.check, color: AppColors.tealPrimary)
                      : null,
                  onTap: () async {
                    await ref.read(appSettingsProvider.notifier).setCalculationMethod(id);
                    await ref.read(notificationPreferencesProvider.notifier).syncSchedule();
                    if (sheetContext.mounted) {
                      Navigator.pop(sheetContext);
                    }
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  void _showCitySelector(BuildContext context, UserLocation currentLocation) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusLg)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: AppSpacing.screenPadding,
            children: [
              Text(
                l10n.selectLocationManually,
                style: AppTypography.cardTitle(context),
              ),
              const SizedBox(height: AppSpacing.sm),
              ListTile(
                leading: const Icon(Icons.my_location, color: AppColors.tealPrimary),
                title: const Text('Use Current Location (GPS)'),
                subtitle: const Text('Calculates prayer times on device without tracking'),
                onTap: () async {
                  Navigator.pop(sheetContext);
                  final success = await ref.read(userLocationProvider.notifier).detectGpsLocation();
                  if (context.mounted) {
                    if (success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Location updated successfully')),
                      );
                      await ref.read(notificationPreferencesProvider.notifier).syncSchedule();
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.gpsDeniedMessage)),
                      );
                    }
                  }
                },
              ),
              const Divider(),
              for (final city in LocationService.verifiedCities)
                ListTile(
                  title: Text(city.name),
                  subtitle: Text('${city.latitude.toStringAsFixed(2)}°, ${city.longitude.toStringAsFixed(2)}°'),
                  trailing: (currentLocation.cityName == city.name && currentLocation.isManual)
                      ? const Icon(Icons.check, color: AppColors.tealPrimary)
                      : null,
                  onTap: () async {
                    ref.read(userLocationProvider.notifier).setManualCity(city);
                    await ref.read(notificationPreferencesProvider.notifier).syncSchedule();
                    if (sheetContext.mounted) {
                      Navigator.pop(sheetContext);
                    }
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final location = ref.watch(userLocationProvider);

    return Scaffold(
      appBar: NoorAppBar(
        title: Text(l10n.navPrayerAndQibla),
        showSettings: true,
      ),
      body: Column(
        children: [
          // Tab bar between Prayer Times and Qibla
          TabBar(
            controller: _tabController,
            indicatorColor: isDark ? AppColors.gold : AppColors.tealPrimary,
            labelColor: isDark ? AppColors.gold : AppColors.tealPrimary,
            unselectedLabelColor: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            tabs: [
              Tab(
                icon: const Icon(Icons.access_time),
                text: l10n.navPrayer,
              ),
              Tab(
                icon: const Icon(Icons.explore_outlined),
                text: l10n.navQibla,
              ),
            ],
          ),

          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildPrayerTimesTab(context, location),
                _buildQiblaTab(context, location),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrayerTimesTab(BuildContext context, UserLocation location) {
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);
    final timeFormatter = DateFormat.jm(Localizations.localeOf(context).languageCode);

    final settings = ref.watch(appSettingsProvider);
    final notifPrefs = ref.watch(notificationPreferencesProvider);

    final sched = _getSchedule(location, settings);
    final prayers = [
      (Prayer.fajr, sched.fajr, true),
      (Prayer.sunrise, sched.sunrise, false),
      (Prayer.dhuhr, sched.dhuhr, true),
      (Prayer.asr, sched.asr, true),
      (Prayer.maghrib, sched.maghrib, true),
      (Prayer.isha, sched.isha, true),
    ];

    final nextName = _formatPrayerName(sched.nextPrayer, isArabic);

    return ListView(
      padding: AppSpacing.screenPadding,
      children: [
        // Location Status Notice when not configured
        if (!location.isConfigured) ...[
          AppCard(
            backgroundColor: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
            borderColor: AppColors.gold,
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.info_outline, color: AppColors.gold, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        isArabic
                            ? 'الموقع الافتراضي: مكة المكرمة'
                            : 'Default Location: Makkah al-Mukarramah',
                        style: AppTypography.cardTitle(context).copyWith(
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.gold : AppColors.goldMuted,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  isArabic
                      ? 'للحصول على مواقيت الصلاة الدقيقة لمنطقتك، يرجى تفعيل الموقع أو اختيار مدينتك.'
                      : 'To calculate accurate prayer times for your local area, enable GPS or select your city manually.',
                  style: AppTypography.bodySmall(context),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    TextButton.icon(
                      onPressed: () async {
                        final success = await ref.read(userLocationProvider.notifier).detectGpsLocation();
                        if (context.mounted) {
                          if (success) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Location updated successfully')),
                            );
                            await ref.read(notificationPreferencesProvider.notifier).syncSchedule();
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(l10n.gpsDeniedMessage)),
                            );
                          }
                        }
                      },
                      icon: const Icon(Icons.my_location, size: 16),
                      label: Text(isArabic ? 'تحديد عبر GPS' : 'Use GPS'),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: () => _showCitySelector(context, location),
                      icon: const Icon(Icons.location_city, size: 16),
                      label: Text(isArabic ? 'اختيار مدينة' : 'Select City'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],

        // Location & Method selector card
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                onTap: () => _showCitySelector(context, location),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                child: Row(
                  children: [
                    Icon(
                      location.isManual ? Icons.location_city : Icons.location_on_outlined,
                      size: 18,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      location.cityName,
                      style: AppTypography.caption(context).copyWith(
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: () => _showMethodSelector(context, settings.calculationMethod),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                child: Text(
                  _getMethodDisplayName(settings.calculationMethod),
                  style: AppTypography.caption(context).copyWith(
                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.md),

        // Upcoming Prayer Focus Card
        AppCard(
          padding: AppSpacing.cardPadding,
          child: Column(
            children: [
              Text(
                'Next: $nextName',
                style: AppTypography.cardTitle(context).copyWith(
                  color: isDark ? AppColors.gold : AppColors.tealPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                timeFormatter.format(sched.timeForNextPrayer),
                style: AppTypography.headlineLarge(context).copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.md),

        // Daily Timetable
        ...prayers.map((item) {
          final prayer = item.$1;
          final time = item.$2;
          final isObligatory = item.$3;
          final isNext = sched.nextPrayer == prayer;
          final isNotifEnabled = notifPrefs.isEnabled(prayer);

          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              backgroundColor: isNext
                  ? (isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle)
                  : null,
              borderColor: isNext ? (isDark ? AppColors.gold : AppColors.tealPrimary) : null,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _formatPrayerName(prayer, isArabic),
                          style: AppTypography.titleMedium(context).copyWith(
                            fontWeight: isNext ? FontWeight.bold : FontWeight.w500,
                            color: isNext
                                ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                                : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
                          ),
                        ),
                        if (isNext)
                          Text(
                            'Upcoming',
                            style: AppTypography.caption(context).copyWith(
                              color: isDark ? AppColors.gold : AppColors.tealPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Text(
                    timeFormatter.format(time),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: isNext ? FontWeight.bold : FontWeight.normal,
                      color: isNext
                          ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                          : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
                    ),
                  ),
                  if (isObligatory) ...[
                    const SizedBox(width: AppSpacing.md),
                    AccessibleTapTarget(
                      semanticLabel: 'Toggle reminder for ${_formatPrayerName(prayer, false)}',
                      onTap: () {
                        ref.read(notificationPreferencesProvider.notifier).togglePrayer(prayer);
                      },
                      child: Icon(
                        isNotifEnabled
                            ? Icons.notifications_active_outlined
                            : Icons.notifications_off_outlined,
                        size: 20,
                        color: isNotifEnabled
                            ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                            : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildQiblaTab(BuildContext context, UserLocation location) {
    return SingleChildScrollView(
      padding: AppSpacing.screenPadding,
      child: QiblaCompass(
        latitude: location.latitude,
        longitude: location.longitude,
      ),
    );
  }
}
