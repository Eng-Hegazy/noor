import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/location/location_service.dart';

final locationServiceProvider = Provider<LocationService>((ref) {
  return LocationService();
});

class UserLocationNotifier extends StateNotifier<UserLocation> {
  UserLocationNotifier(this._service) : super(UserLocation.unconfigured());

  final LocationService _service;

  /// Attempts to fetch live device GPS coordinates.
  /// Returns true if successful, false if permission was denied or GPS disabled.
  Future<bool> detectGpsLocation() async {
    final location = await _service.fetchCurrentGpsLocation();
    if (location != null) {
      state = location;
      return true;
    }
    return false;
  }

  /// Sets the active location from one of the verified city presets.
  void setManualCity(CityPreset city) {
    state = UserLocation(
      latitude: city.latitude,
      longitude: city.longitude,
      cityName: city.name,
      isManual: true,
      isConfigured: true,
    );
  }

  /// Sets custom manual coordinates.
  void setCustomCoordinates({
    required double latitude,
    required double longitude,
    required String cityName,
  }) {
    state = UserLocation(
      latitude: latitude,
      longitude: longitude,
      cityName: cityName,
      isManual: true,
      isConfigured: true,
    );
  }
}

final userLocationProvider = StateNotifierProvider<UserLocationNotifier, UserLocation>((ref) {
  final service = ref.watch(locationServiceProvider);
  return UserLocationNotifier(service);
});
