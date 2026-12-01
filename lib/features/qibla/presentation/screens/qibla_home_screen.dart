import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/navigation/app_shell.dart';
import '../../../../core/providers/location_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../services/location/city_database.dart';
import '../../../../services/location/location_service.dart';
import '../widgets/qibla_compass.dart';

/// Standalone Qibla screen (accessible via deep-link or direct route).
///
/// Dynamically uses [userLocationProvider] to calculate true bearing to the Kaaba.
/// If location is unconfigured, displays an accessible prompt to select a city
/// or enable GPS, strictly avoiding false bearings or silent Makkah defaults.
class QiblaHomeScreen extends ConsumerWidget {
  const QiblaHomeScreen({
    this.latitude,
    this.longitude,
    super.key,
  });

  final double? latitude;
  final double? longitude;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final location = ref.watch(userLocationProvider);

    final resolvedLat = latitude ?? (location.isConfigured ? location.latitude : null);
    final resolvedLng = longitude ?? (location.isConfigured ? location.longitude : null);

    return Scaffold(
      appBar: NoorAppBar(
        title: Text(l10n.navQibla),
        showSettings: true,
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.screenPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (resolvedLat != null && resolvedLng != null) ...[
              // Configured location banner
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                backgroundColor: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
                child: Row(
                  children: [
                    Icon(
                      location.sourceType == LocationSourceType.gps
                          ? Icons.my_location
                          : (location.sourceType == LocationSourceType.cachedGps
                              ? Icons.history
                              : Icons.location_city),
                      size: 20,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            location.isConfigured
                                ? location.localizedCity(isArabic)
                                : (isArabic ? 'إحداثيات محددة' : 'Configured Location'),
                            style: AppTypography.titleMedium(context).copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            '${resolvedLat.toStringAsFixed(2)}°, ${resolvedLng.toStringAsFixed(2)}°${location.isCachedGps && location.cachedAgeDescription(isArabic) != null ? " • ${location.cachedAgeDescription(isArabic)}" : ""}',
                            style: AppTypography.caption(context),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => _showCityPicker(context, ref, isArabic, isDark),
                      child: Text(
                        isArabic ? 'تغيير' : 'Change',
                        style: TextStyle(
                          color: isDark ? AppColors.gold : AppColors.tealPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              QiblaCompass(
                latitude: resolvedLat,
                longitude: resolvedLng,
                locationAccuracyMeters: location.accuracyMeters,
                locationTimestamp: location.fixTimestamp,
              ),
            ] else ...[
              // Unconfigured Location Prompt
              AppCard(
                padding: AppSpacing.cardPadding,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.explore_off_outlined,
                        size: 44,
                        color: isDark ? AppColors.gold : AppColors.tealPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      isArabic ? 'يلزم تحديد الموقع لحساب القبلة' : 'Location Required for Qibla',
                      style: AppTypography.cardTitle(context).copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      isArabic
                          ? 'لحساب اتجاه الكعبة المشرفة بدقة هندسية ومغناطيسية، يرجى تحديد مدينتك أو تفعيل خدمة الموقع (GPS).'
                          : 'To accurately calculate the direction to the Kaaba, please select your city or enable GPS location.',
                      style: AppTypography.bodySmall(context),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _handleGpsDetection(context, ref, isArabic),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isDark ? AppColors.gold : AppColors.tealPrimary,
                              foregroundColor: isDark ? Colors.black : Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            icon: const Icon(Icons.my_location, size: 18),
                            label: Text(
                              isArabic ? 'تفعيل GPS' : 'Use GPS',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _showCityPicker(context, ref, isArabic, isDark),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            icon: const Icon(Icons.location_city, size: 18),
                            label: Text(
                              isArabic ? 'اختر مدينة' : 'Choose City',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _handleGpsDetection(BuildContext context, WidgetRef ref, bool isArabic) async {
    final result = await ref.read(userLocationProvider.notifier).detectGpsLocation();
    if (!context.mounted) return;

    if (result.isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabic
                ? 'تم تحديث الموقع بنجاح عبر GPS'
                : 'Location updated successfully via GPS',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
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
              ? 'إذن الموقع مرفوض دائماً. يمكنك اختياره يدوياً من قائمة المدن.'
              : 'Location permission denied permanently. Please choose your city manually.';
          break;
        case GpsError.timeout:
          message = isArabic
              ? 'تعذر تحديد الموقع الجغرافي (مهلة الانتظار انتهت).'
              : 'GPS detection timed out. Please choose your city manually.';
          break;
        default:
          message = isArabic
              ? 'تعذر تحديد الموقع الجغرافي حالياً.'
              : 'Could not detect location. Please choose a city manually.';
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.orange.shade800,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  void _showCityPicker(BuildContext context, WidgetRef ref, bool isArabic, bool isDark) {
    List<CityItem> filteredCities = List.of(CityDatabase.cities);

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
            final currentLocation = ref.watch(userLocationProvider);

            return DraggableScrollableSheet(
              initialChildSize: 0.85,
              minChildSize: 0.5,
              maxChildSize: 0.95,
              expand: false,
              builder: (context, scrollController) {
                return SafeArea(
                  child: Column(
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 8, bottom: 4),
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkDivider : AppColors.lightDivider,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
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
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: TextField(
                          decoration: InputDecoration(
                            hintText: isArabic
                                ? 'ابحث عن المدينة أو الدولة...'
                                : 'Search city or country...',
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
                              onTap: () {
                                ref.read(userLocationProvider.notifier).setManualCity(city);
                                Navigator.pop(sheetContext);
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
}
