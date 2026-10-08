import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import 'city_database.dart';

enum LocationSourceType {
  gps,
  manual,
  unconfigured,
}

enum GpsError {
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  timeout,
  unknown,
}

class GpsResult {
  const GpsResult.success(this.location) : error = null;
  const GpsResult.failure(this.error) : location = null;

  final UserLocation? location;
  final GpsError? error;

  bool get isSuccess => location != null;
}

class UserLocation {
  const UserLocation({
    required this.latitude,
    required this.longitude,
    required this.cityName,
    required this.cityNameArabic,
    required this.countryName,
    required this.countryNameArabic,
    required this.timezoneId,
    required this.sourceType,
  });

  final double? latitude;
  final double? longitude;
  final String cityName;
  final String cityNameArabic;
  final String countryName;
  final String countryNameArabic;
  final String timezoneId;
  final LocationSourceType sourceType;

  bool get isConfigured =>
      sourceType != LocationSourceType.unconfigured &&
      latitude != null &&
      longitude != null;

  bool get isManual => sourceType == LocationSourceType.manual;

  String localizedCity(bool isArabic) {
    if (!isConfigured) {
      return isArabic ? 'الموقع غير محدد' : 'Location Not Set';
    }
    return isArabic ? cityNameArabic : cityName;
  }

  factory UserLocation.unconfigured() {
    return const UserLocation(
      latitude: null,
      longitude: null,
      cityName: 'Location Not Set',
      cityNameArabic: 'الموقع غير محدد',
      countryName: '',
      countryNameArabic: '',
      timezoneId: 'UTC',
      sourceType: LocationSourceType.unconfigured,
    );
  }

  factory UserLocation.fromCity(CityItem city) {
    return UserLocation(
      latitude: city.latitude,
      longitude: city.longitude,
      cityName: city.nameEn,
      cityNameArabic: city.nameAr,
      countryName: city.countryEn,
      countryNameArabic: city.countryAr,
      timezoneId: city.timezoneId,
      sourceType: LocationSourceType.manual,
    );
  }

  factory UserLocation.fromGps({
    required double latitude,
    required double longitude,
  }) {
    final nearest = CityDatabase.findNearest(latitude, longitude);
    return UserLocation(
      latitude: latitude,
      longitude: longitude,
      cityName: '${nearest.nameEn} (GPS)',
      cityNameArabic: '${nearest.nameAr} (موقعي)',
      countryName: nearest.countryEn,
      countryNameArabic: nearest.countryAr,
      timezoneId: nearest.timezoneId,
      sourceType: LocationSourceType.gps,
    );
  }

  UserLocation copyWith({
    double? latitude,
    double? longitude,
    String? cityName,
    String? cityNameArabic,
    String? countryName,
    String? countryNameArabic,
    String? timezoneId,
    LocationSourceType? sourceType,
  }) {
    return UserLocation(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      cityName: cityName ?? this.cityName,
      cityNameArabic: cityNameArabic ?? this.cityNameArabic,
      countryName: countryName ?? this.countryName,
      countryNameArabic: countryNameArabic ?? this.countryNameArabic,
      timezoneId: timezoneId ?? this.timezoneId,
      sourceType: sourceType ?? this.sourceType,
    );
  }
}

/// On-device location service handling GPS detection and verified manual fallbacks.
class LocationService {
  LocationService();

  /// Checks if location services are enabled on device.
  Future<bool> isServiceEnabled() async {
    return Geolocator.isLocationServiceEnabled();
  }

  /// Checks current permission status.
  Future<LocationPermission> checkPermission() async {
    return Geolocator.checkPermission();
  }

  /// Requests permission from the user.
  Future<LocationPermission> requestPermission() async {
    return Geolocator.requestPermission();
  }

  /// Attempts to fetch device coordinates via GPS with structured error reporting.
  Future<GpsResult> fetchCurrentGpsLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const GpsResult.failure(GpsError.serviceDisabled);
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return const GpsResult.failure(GpsError.permissionDenied);
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return const GpsResult.failure(GpsError.permissionDeniedForever);
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 12),
        ),
      );

      final location = UserLocation.fromGps(
        latitude: position.latitude,
        longitude: position.longitude,
      );

      return GpsResult.success(location);
    } catch (e) {
      debugPrint('Error obtaining GPS coordinates: $e');
      return const GpsResult.failure(GpsError.unknown);
    }
  }
}
