import 'package:adhan_dart/adhan_dart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/accessibility/accessible_tap_target.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/navigation/app_shell.dart';
import '../../../../core/providers/database_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../services/prayer/prayer_time_service.dart';
import '../../../qibla/presentation/widgets/qibla_compass.dart';

/// The production Prayer & Qibla screen for NOOR.
///
/// Features:
/// 1. Full daily prayer timetable (Fajr, Sunrise, Dhuhr, Asr, Maghrib, Isha)
/// 2. Next prayer countdown banner
/// 3. Tabbed toggle between Prayer Schedule and Qibla Compass
/// 4. Calculation method selector & manual location fallback
/// 5. Restrained notification toggles
class PrayerHomeScreen extends ConsumerStatefulWidget {
  const PrayerHomeScreen({this.initialTab = 0, super.key});

  final int initialTab;

  @override
  ConsumerState<PrayerHomeScreen> createState() => _PrayerHomeScreenState();
}

class _PrayerHomeScreenState extends ConsumerState<PrayerHomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Selected parameters (defaults to Makkah if GPS unavailable)
  double _latitude = 21.4225;
  double _longitude = 39.8262;
  String _cityName = 'Makkah al-Mukarramah';
  String _calculationMethod = 'umm_al_qura';
  final String _madhhab = 'shafi';
  final Map<Prayer, bool> _notifications = {
    Prayer.fajr: true,
    Prayer.dhuhr: true,
    Prayer.asr: true,
    Prayer.maghrib: true,
    Prayer.isha: true,
  };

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

  PrayerSchedule _getSchedule() {
    final service = ref.read(prayerTimeServiceProvider);
    return service.calculateSchedule(
      latitude: _latitude,
      longitude: _longitude,
      date: DateTime.now(),
      calculationMethod: _calculationMethod,
      madhhab: _madhhab,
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

  void _showMethodSelector(BuildContext context) {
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
                  trailing: _calculationMethod == id
                      ? const Icon(Icons.check, color: AppColors.tealPrimary)
                      : null,
                  onTap: () {
                    setState(() => _calculationMethod = id);
                    Navigator.pop(sheetContext);
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  void _showCitySelector(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cities = [
      ('Makkah al-Mukarramah', 21.4225, 39.8262),
      ('Madinah al-Munawwarah', 24.4672, 39.6111),
      ('Cairo, Egypt', 30.0444, 31.2357),
      ('Jerusalem (Al-Quds)', 31.7683, 35.2137),
      ('Istanbul, Turkey', 41.0082, 28.9784),
      ('London, UK', 51.5074, -0.1278),
      ('New York, USA', 40.7128, -74.0060),
      ('Jakarta, Indonesia', -6.2088, 106.8456),
      ('Kuala Lumpur, Malaysia', 3.1390, 101.6869),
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
                'Select City Manually',
                style: AppTypography.cardTitle(context),
              ),
              const SizedBox(height: AppSpacing.sm),
              for (final (name, lat, lng) in cities)
                ListTile(
                  title: Text(name),
                  trailing: _cityName == name
                      ? const Icon(Icons.check, color: AppColors.tealPrimary)
                      : null,
                  onTap: () {
                    setState(() {
                      _cityName = name;
                      _latitude = lat;
                      _longitude = lng;
                    });
                    Navigator.pop(sheetContext);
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
                _buildPrayerTimesTab(context),
                _buildQiblaTab(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrayerTimesTab(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final timeFormatter = DateFormat.jm(Localizations.localeOf(context).languageCode);

    final sched = _getSchedule();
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
        // Location & Method selector card
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                onTap: () => _showCitySelector(context),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                child: Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 18,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _cityName,
                      style: AppTypography.caption(context).copyWith(
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: () => _showMethodSelector(context),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                child: Text(
                  _getMethodDisplayName(_calculationMethod),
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
                        setState(() {
                          _notifications[prayer] = !(_notifications[prayer] ?? true);
                        });
                      },
                      child: Icon(
                        (_notifications[prayer] ?? true)
                            ? Icons.notifications_active_outlined
                            : Icons.notifications_off_outlined,
                        size: 20,
                        color: (_notifications[prayer] ?? true)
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

  Widget _buildQiblaTab(BuildContext context) {
    return SingleChildScrollView(
      padding: AppSpacing.screenPadding,
      child: QiblaCompass(
        latitude: _latitude,
        longitude: _longitude,
      ),
    );
  }
}
