import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/location/city_database.dart';
import '../../services/location/location_service.dart';

final locationServiceProvider = Provider<LocationService>((ref) {
  return LocationService();
});

class UserLocationNotifier extends StateNotifier<UserLocation> {
  UserLocationNotifier(this._service) : super(UserLocation.unconfigured());

  final LocationService _service;

  /// Attempts to fetch live device GPS coordinates.
  /// Returns a [GpsResult] with clear diagnostic failure status if unsuccessful.
  Future<GpsResult> detectGpsLocation() async {
    final result = await _service.fetchCurrentGpsLocation();
    if (result.isSuccess && result.location != null) {
      state = result.location!;
    }
    return result;
  }

  /// Sets the active location from the verified global city database.
  void setManualCity(CityItem city) {
    state = UserLocation.fromCity(city);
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
  }

  /// Explicitly unconfigures location.
  void clearLocation() {
    state = UserLocation.unconfigured();
  }
}

final userLocationProvider =
    StateNotifierProvider<UserLocationNotifier, UserLocation>((ref) {
  final service = ref.watch(locationServiceProvider);
  return UserLocationNotifier(service);
});
