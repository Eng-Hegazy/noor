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
import '../../../../services/location/city_database.dart';
import '../../../../services/location/location_service.dart';
import '../../../../services/prayer/prayer_time_service.dart';
import '../../../qibla/presentation/widgets/qibla_compass.dart';
import '../widgets/fajr_alarm_card.dart';
import '../widgets/adhan_audio_card.dart';

/// The production Prayer & Qibla screen for NOOR.
///
/// Features:
/// 1. Synchronized prayer time schedule using the exact location wall-clock timezone
/// 2. Explicit 3-state location engine (GPS, Manual, Unconfigured)
/// 3. Searchable global city picker covering 100+ major cities
/// 4. Next prayer card with countdown badge and audio/alarm toggles
/// 5. Qibla compass with geomagnetic declination correction and upright Kaaba indicator
class PrayerHomeScreen extends ConsumerStatefulWidget {
  const PrayerHomeScreen({super.key});

  @override
  ConsumerState<PrayerHomeScreen> createState() => _PrayerHomeScreenState();
}

class _PrayerHomeScreenState extends ConsumerState<PrayerHomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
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
      timezoneId: location.timezoneId,
      date: DateTime.now(),
      calculationMethod: settings.calculationMethod,
      madhhab: settings.madhhab,
      manualAdjustmentMinutes: settings.manualAdjustmentMinutes,
    );
  }

  String _formatPrayerName(Prayer? prayer, bool isArabic) {
    if (prayer == null) {
      return isArabic ? 'الصلاة القادمة' : 'Next Prayer';
    }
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

  Future<void> _handleGpsDetection(BuildContext context) async {
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final result = await ref.read(userLocationProvider.notifier).detectGpsLocation();

    if (!context.mounted) return;

    if (result.isSuccess) {
      final isCached = result.location?.isCachedGps ?? false;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isCached
                ? (isArabic
                    ? 'تم استخدام آخر موقع معروف (موقع محفوظ)'
                    : 'Using last known location (cached fix)')
                : (isArabic
                    ? 'تم تحديث الموقع بنجاح عبر GPS'
                    : 'Location updated successfully via GPS'),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
      await ref.read(notificationPreferencesProvider.notifier).syncSchedule();
    } else {
      String message;
      switch (result.error) {
        case GpsError.serviceDisabled:
          message = isArabic
              ? 'خدمة الموقع (GPS) غير مفعلة في هاتفك. يرجى تفعيلها من الإعدادات.'
              : 'Location services (GPS) are disabled on your phone. Please enable them.';
          break;
        case GpsError.permissionDenied:
          message = isArabic
              ? 'تم رفض إذن الوصول إلى الموقع الجغرافي.'
              : 'Location permission was denied.';
          break;
        case GpsError.permissionDeniedForever:
          message = isArabic
              ? 'تم رفض إذن الموقع بشكل دائم. يرجى منحه من إعدادات التطبيق.'
              : 'Location permission is permanently denied. Please grant it in system settings.';
          break;
        case GpsError.staleLocation:
          message = isArabic
              ? 'الموقع المحفوظ في الجهاز قديم جداً. يرجى تفعيل GPS أو اختيار المدينة يدوياً.'
              : 'Cached platform fix is too old. Please ensure GPS signal or select your city manually.';
          break;
        case GpsError.inaccurateLocation:
          message = isArabic
              ? 'دقة الموقع المحفوظ غير كافية لحساب المواقيت بدقة. يرجى اختيار المدينة يدوياً.'
              : 'Cached location uncertainty is too high. Please select your city manually.';
          break;
        case GpsError.timeout:
          message = isArabic
              ? 'تعذر التقاط إشارة GPS. يمكنك اختيار مدينتك يدوياً.'
              : 'GPS acquisition timed out. You can select your city manually.';
          break;
        case GpsError.unknown:
        default:
          message = isArabic
              ? 'تعذر تحديد الموقع عبر GPS. يرجى اختيار المدينة يدوياً.'
              : 'Could not acquire GPS location. Please choose city manually.';
          break;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.redAccent.shade700,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  void _showCitySelector(BuildContext context, UserLocation currentLocation) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusLg)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            List<CityItem> filteredCities = CityDatabase.cities;

            return DraggableScrollableSheet(
              initialChildSize: 0.85,
              minChildSize: 0.5,
              maxChildSize: 0.95,
              expand: false,
              builder: (context, scrollController) {
                return SafeArea(
                  child: Column(
                    children: [
                      // Drag handle
                      Container(
                        margin: const EdgeInsets.only(top: 8, bottom: 4),
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkDivider : AppColors.lightDivider,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),

                      // Header
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              isArabic ? 'اختر المدينة' : 'Choose City',
                              style: AppTypography.cardTitle(context).copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () => Navigator.pop(sheetContext),
                            ),
                          ],
                        ),
                      ),

                      // GPS Button
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: AppCard(
                          onTap: () async {
                            Navigator.pop(sheetContext);
                            await _handleGpsDetection(context);
                          },
                          backgroundColor: (isDark ? AppColors.tealPrimary : AppColors.tealPrimary).withValues(alpha: 0.12),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          child: Row(
                            children: [
                              const Icon(Icons.my_location, color: AppColors.tealPrimary),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isArabic ? 'استخدام الموقع الحالي (GPS)' : 'Use Current Location (GPS)',
                                      style: AppTypography.bodyMedium(context).copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: isDark ? AppColors.gold : AppColors.tealPrimary,
                                      ),
                                    ),
                                    Text(
                                      isArabic
                                          ? 'تحديد تلقائي دقيق للمدينة والمنطقة الزمنية'
                                          : 'Automatic local coordinates & timezone detection',
                                      style: AppTypography.caption(context),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Search Field
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: TextField(
                          decoration: InputDecoration(
                            hintText: isArabic ? 'ابحث عن المدينة أو الدولة...' : 'Search city or country...',
                            prefixIcon: const Icon(Icons.search),
                            filled: true,
                            fillColor: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
                            contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          onChanged: (val) {
                            setModalState(() {
                              filteredCities = CityDatabase.search(val);
                            });
                          },
                        ),
                      ),

                      // Filtered City List
                      Expanded(
                        child: ListView.separated(
                          controller: scrollController,
                          itemCount: filteredCities.length,
                          separatorBuilder: (_, __) => Divider(
                            height: 1,
                            color: isDark ? AppColors.darkDivider : AppColors.lightDivider,
                          ),
                          itemBuilder: (context, index) {
                            final city = filteredCities[index];
                            final isSelected = currentLocation.isManual &&
                                currentLocation.cityName == city.nameEn;

                            return ListTile(
                              title: Text(
                                city.displayName(isArabic),
                                style: TextStyle(
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  color: isSelected
                                      ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                                      : null,
                                ),
                              ),
                              subtitle: Text(
                                '${city.timezoneId} • ${city.latitude.toStringAsFixed(2)}°, ${city.longitude.toStringAsFixed(2)}°',
                                style: AppTypography.caption(context).copyWith(
                                  fontSize: 11,
                                ),
                              ),
                              trailing: isSelected
                                  ? const Icon(Icons.check, color: AppColors.tealPrimary)
                                  : null,
                              onTap: () async {
                                ref.read(userLocationProvider.notifier).setManualCity(city);
                                // Set recommended calculation method for this city/country
                                await ref
                                    .read(appSettingsProvider.notifier)
                                    .setCalculationMethod(city.defaultCalculationMethod);
                                try {
                                  await ref
                                      .read(notificationPreferencesProvider.notifier)
                                      .syncSchedule();
                                } catch (_) {}
                                if (sheetContext.mounted) {
                                  Navigator.pop(sheetContext);
                                }
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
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
    final locale = Localizations.localeOf(context).languageCode;
    final timeFormatter = DateFormat.jm(locale);

    final settings = ref.watch(appSettingsProvider);
    final notifPrefs = ref.watch(notificationPreferencesProvider);

    // Unconfigured state: show dedicated, prominent location setup screen
    if (!location.isConfigured) {
      return Center(
        child: Padding(
          padding: AppSpacing.screenPadding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.location_on_outlined,
                  size: 48,
                  color: isDark ? AppColors.gold : AppColors.tealPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                isArabic ? 'تحديد الموقع الجغرافي' : 'Set Your Location',
                style: AppTypography.cardTitle(context).copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                isArabic
                    ? 'لحساب مواقيت الصلاة واتجاه القبلة بدقة، يحتاج تطبيق نور إلى معرفة موقعك الجغرافي لمنطقتك الزمنية.'
                    : 'To calculate accurate prayer times and Qibla direction, NOOR needs your geographic location and local timezone.',
                style: AppTypography.bodySmall(context),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _handleGpsDetection(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.tealPrimary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                  ),
                  icon: const Icon(Icons.my_location),
                  label: Text(
                    isArabic ? 'تحديد الموقع عبر GPS' : 'Use Current Location (GPS)',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _showCitySelector(context, location),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                  ),
                  icon: const Icon(Icons.location_city),
                  label: Text(
                    isArabic ? 'اختيار المدينة من القائمة' : 'Choose City from List',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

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
        // Location & Method selector card
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => _showCitySelector(context, location),
                  child: Row(
                    children: [
                      const Icon(Icons.location_on, color: AppColors.tealPrimary, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              location.localizedCity(isArabic),
                              style: AppTypography.cardTitle(context).copyWith(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '${location.timezoneId} • ${location.isManual ? (isArabic ? "تحديد يدوي" : "Manual") : (location.isCachedGps ? (isArabic ? "موقع محفوظ${location.cachedAgeDescription(isArabic) != null ? ' (${location.cachedAgeDescription(isArabic)})' : ''}" : "Cached GPS${location.cachedAgeDescription(false) != null ? ' (${location.cachedAgeDescription(false)})' : ''}") : "GPS")}',
                              style: AppTypography.caption(context).copyWith(
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              OutlinedButton(
                onPressed: () => _showCitySelector(context, location),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  minimumSize: Size.zero,
                ),
                child: Text(
                  isArabic ? 'تغيير' : 'Change',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.md),

        // Hero Card: Next Prayer
        AppCard(
          backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderColor: isDark ? AppColors.gold : AppColors.tealPrimary,
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.access_time_filled,
                    size: 18,
                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    isArabic ? 'الصلاة القادمة: $nextName' : 'Next: $nextName',
                    style: AppTypography.titleMedium(context).copyWith(
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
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

        // Advanced Fajr Alarm Card
        const FajrAlarmCard(),

        const SizedBox(height: AppSpacing.md),

        // Full recorded call to prayer audio
        const AdhanAudioCard(),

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
                            isArabic ? 'القادمة' : 'Upcoming',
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
                      semanticLabel: isNotifEnabled
                          ? (isArabic
                              ? 'تعطيل تنبيه ${_formatPrayerName(prayer, isArabic)}'
                              : 'Disable notification for ${_formatPrayerName(prayer, isArabic)}')
                          : (isArabic
                              ? 'تفعيل تنبيه ${_formatPrayerName(prayer, isArabic)}'
                              : 'Enable notification for ${_formatPrayerName(prayer, isArabic)}'),
                      onTap: () {
                        ref
                            .read(notificationPreferencesProvider.notifier)
                            .togglePrayer(prayer);
                      },
                      child: Icon(
                        isNotifEnabled ? Icons.notifications_active_outlined : Icons.notifications_off_outlined,
                        size: 20,
                        color: isNotifEnabled
                            ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                            : (isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: AppSpacing.sm),
      ],
    );
  }

  Widget _buildQiblaTab(BuildContext context, UserLocation location) {
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');

    if (!location.isConfigured || location.latitude == null || location.longitude == null) {
      return Center(
        child: Padding(
          padding: AppSpacing.screenPadding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.explore_off_outlined, size: 48, color: AppColors.gold),
              const SizedBox(height: AppSpacing.md),
              Text(
                isArabic ? 'حدد موقعك أولاً لمعرفة اتجاه القبلة' : 'Set location to determine Qibla',
                style: AppTypography.cardTitle(context),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.lg),
              ElevatedButton.icon(
                onPressed: () => _showCitySelector(context, location),
                icon: const Icon(Icons.location_city),
                label: Text(isArabic ? 'اختيار المدينة' : 'Choose City'),
              ),
            ],
          ),
        ),
      );
    }

    return QiblaCompass(
      latitude: location.latitude!,
      longitude: location.longitude!,
      locationAccuracyMeters: location.accuracyMeters,
      locationTimestamp: location.fixTimestamp,
    );
  }
}
