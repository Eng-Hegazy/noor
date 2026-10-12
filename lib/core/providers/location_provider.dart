import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/location/city_database.dart';
import '../../services/location/location_service.dart';

final locationServiceProvider = Provider<LocationService>((ref) {
  return LocationService();
});

class UserLocationNotifier extends StateNotifier<UserLocation> {
  UserLocationNotifier(this._service) : super(UserLocation.unconfigured()) {
    _loadFromPreferences();
  }

  final LocationService _service;

  Future<void> _loadFromPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lat = prefs.getDouble('loc_latitude');
      final lng = prefs.getDouble('loc_longitude');
      final city = prefs.getString('loc_city_name');
      final cityAr = prefs.getString('loc_city_name_ar');
      final country = prefs.getString('loc_country_name');
      final countryAr = prefs.getString('loc_country_name_ar');
      final tz = prefs.getString('loc_timezone_id');
      final source = prefs.getString('loc_source_type');

      if (lat != null && lng != null && city != null && tz != null) {
        state = UserLocation(
          latitude: lat,
          longitude: lng,
          cityName: city,
          cityNameArabic: cityAr ?? city,
          countryName: country ?? '',
          countryNameArabic: countryAr ?? '',
          timezoneId: tz,
          sourceType: source == 'gps' ? LocationSourceType.gps : LocationSourceType.manual,
        );
      }
    } catch (_) {}
  }

  Future<void> _saveToPreferences(UserLocation location) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!location.isConfigured) {
        await prefs.remove('loc_latitude');
        await prefs.remove('loc_longitude');
        await prefs.remove('loc_city_name');
        await prefs.remove('loc_city_name_ar');
        await prefs.remove('loc_country_name');
        await prefs.remove('loc_country_name_ar');
        await prefs.remove('loc_timezone_id');
        await prefs.remove('loc_source_type');
        return;
      }
      if (location.latitude != null) {
        await prefs.setDouble('loc_latitude', location.latitude!);
      }
      if (location.longitude != null) {
        await prefs.setDouble('loc_longitude', location.longitude!);
      }
      await prefs.setString('loc_city_name', location.cityName);
      await prefs.setString('loc_city_name_ar', location.cityNameArabic);
      await prefs.setString('loc_country_name', location.countryName);
      await prefs.setString('loc_country_name_ar', location.countryNameArabic);
      await prefs.setString('loc_timezone_id', location.timezoneId);
      await prefs.setString(
        'loc_source_type',
        location.sourceType == LocationSourceType.gps ? 'gps' : 'manual',
      );
    } catch (_) {}
  }

  /// Attempts to fetch live device GPS coordinates.
  /// Returns a [GpsResult] with clear diagnostic failure status if unsuccessful.
  Future<GpsResult> detectGpsLocation() async {
    final result = await _service.fetchCurrentGpsLocation();
    if (result.isSuccess && result.location != null) {
      state = result.location!;
      await _saveToPreferences(state);
    }
    return result;
  }

  /// Sets the active location from the verified global city database.
  void setManualCity(CityItem city) {
    state = UserLocation.fromCity(city);
    _saveToPreferences(state);
  }

  /// Sets custom manual coordinates.
  void setCustomCoordinates({
    required double latitude,
    required double longitude,
    required String cityName,
    required String cityNameArabic,
    required String countryName,
    required String countryNameArabic,
    required String timezoneId,
  }) {
    state = UserLocation(
      latitude: latitude,
      longitude: longitude,
      cityName: cityName,
      cityNameArabic: cityNameArabic,
      countryName: countryName,
      countryNameArabic: countryNameArabic,
      timezoneId: timezoneId,
      sourceType: LocationSourceType.manual,
    );
    _saveToPreferences(state);
  }

  /// Explicitly unconfigures location.
  void clearLocation() {
    state = UserLocation.unconfigured();
    _saveToPreferences(state);
  }
}

final userLocationProvider =
    StateNotifierProvider<UserLocationNotifier, UserLocation>((ref) {
  final service = ref.watch(locationServiceProvider);
  return UserLocationNotifier(service);
});
