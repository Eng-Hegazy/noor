import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/location_provider.dart';
import '../../../../core/providers/notification_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../data/models/saved_place.dart';
import '../../../../data/repositories/saved_places_repository.dart';

/// Modal sheet for viewing, switching between, and saving custom locations (Home, Work, Travel).
class SavedPlacesSheet extends ConsumerWidget {
  const SavedPlacesSheet({super.key});

  void _showAddCustomPlaceDialog(BuildContext context, WidgetRef ref, bool isArabic) {
    final nameCtrl = TextEditingController();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentLocation = ref.read(userLocationProvider);

    if (!currentLocation.isConfigured || currentLocation.latitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabic
                ? 'يرجى تحديد موقع فعال أولاً لحفظه'
                : 'Please configure an active location first to save it',
          ),
        ),
      );
      return;
    }

    showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          title: Text(isArabic ? 'حفظ الموقع الحالي' : 'Save Current Location'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isArabic
                    ? 'سيتم حفظ إحداثيات (${currentLocation.localizedCity(isArabic)}) في الأماكن المحفوظة.'
                    : 'Coordinates for (${currentLocation.localizedCity(isArabic)}) will be saved to your quick places.',
                style: AppTypography.caption(context),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameCtrl,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: isArabic ? 'اسم المكان (مثل: المنزل، العمل)' : 'Place label (e.g. Home, Work)',
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: Text(isArabic ? 'إلغاء' : 'Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final label = nameCtrl.text.trim();
                if (label.isEmpty) return;

                final newPlace = SavedPlace(
                  id: 'place_${DateTime.now().millisecondsSinceEpoch}',
                  name: label,
                  nameArabic: label,
                  latitude: currentLocation.latitude!,
                  longitude: currentLocation.longitude!,
                  timezoneId: currentLocation.timezoneId,
                  isDefault: false,
                );

                await ref.read(savedPlacesProvider.notifier).addOrUpdatePlace(newPlace);
                if (dialogCtx.mounted) {
                  Navigator.pop(dialogCtx);
                }
              },
              child: Text(isArabic ? 'حفظ' : 'Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final places = ref.watch(savedPlacesProvider);
    final currentLocation = ref.watch(userLocationProvider);

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return SafeArea(
          child: Column(
            children: [
              // Drag Handle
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
                      isArabic ? 'الأماكن المفضلة والمحفوظة' : 'Saved Places',
                      style: AppTypography.cardTitle(context).copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // Save Current Location Button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: OutlinedButton.icon(
                  onPressed: () => _showAddCustomPlaceDialog(context, ref, isArabic),
                  icon: const Icon(Icons.bookmark_add_outlined),
                  label: Text(
                    isArabic ? 'حفظ الموقع الحالي في المفضلة' : 'Save Current Location to Favorites',
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(44),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // List of Saved Places
              Expanded(
                child: places.isEmpty
                    ? Center(
                        child: Text(
                          isArabic ? 'لا توجد أماكن محفوظة حالياً' : 'No saved places yet',
                          style: AppTypography.caption(context),
                        ),
                      )
                    : ListView.separated(
                        controller: scrollController,
                        itemCount: places.length,
                        separatorBuilder: (_, __) => Divider(
                          height: 1,
                          color: isDark ? AppColors.darkDivider : AppColors.lightDivider,
                        ),
                        itemBuilder: (context, index) {
                          final place = places[index];
                          final isSelected = currentLocation.isConfigured &&
                              (currentLocation.latitude! - place.latitude).abs() < 0.01 &&
                              (currentLocation.longitude! - place.longitude).abs() < 0.01;

                          return ListTile(
                            leading: Icon(
                              isSelected ? Icons.place : Icons.place_outlined,
                              color: isSelected ? (isDark ? AppColors.gold : AppColors.tealPrimary) : null,
                            ),
                            title: Text(
                              place.displayName(isArabic),
                              style: TextStyle(
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                color: isSelected ? (isDark ? AppColors.gold : AppColors.tealPrimary) : null,
                              ),
                            ),
                            subtitle: Text(
                              '${place.timezoneId} • ${place.latitude.toStringAsFixed(2)}°, ${place.longitude.toStringAsFixed(2)}°',
                              style: AppTypography.caption(context).copyWith(fontSize: 11),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (isSelected)
                                  Icon(
                                    Icons.check,
                                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                                  ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, size: 20),
                                  tooltip: isArabic ? 'حذف' : 'Delete',
                                  onPressed: () async {
                                    await ref.read(savedPlacesProvider.notifier).removePlace(place.id);
                                  },
                                ),
                              ],
                            ),
                            onTap: () async {
                              ref.read(userLocationProvider.notifier).setCustomCoordinates(
                                    latitude: place.latitude,
                                    longitude: place.longitude,
                                    cityName: place.name,
                                    cityNameArabic: place.nameArabic,
                                    countryName: '',
                                    countryNameArabic: '',
                                    timezoneId: place.timezoneId,
                                  );
                              try {
                                await ref.read(notificationPreferencesProvider.notifier).syncSchedule();
                              } catch (_) {}

                              if (context.mounted) {
                                Navigator.pop(context);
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
  }
}
