import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

class CityPreset {
  const CityPreset({
    required this.name,
    required this.nameArabic,
    required this.latitude,
    required this.longitude,
  });

  final String name;
  final String nameArabic;
  final double latitude;
  final double longitude;
}

class UserLocation {
  const UserLocation({
    required this.latitude,
    required this.longitude,
    required this.cityName,
    required this.isManual,
    this.isConfigured = true,
  });

  final double latitude;
  final double longitude;
  final String cityName;
  final bool isManual;
  final bool isConfigured;

  /// Default unconfigured fallback location (clearly flagged as unconfigured)
  factory UserLocation.unconfigured() {
    return const UserLocation(
      latitude: 21.4225,
      longitude: 39.8262,
      cityName: 'Location Not Set (Tap to Configure)',
      isManual: true,
      isConfigured: false,
    );
  }

  UserLocation copyWith({
    double? latitude,
    double? longitude,
    String? cityName,
    bool? isManual,
    bool? isConfigured,
  }) {
    return UserLocation(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      cityName: cityName ?? this.cityName,
      isManual: isManual ?? this.isManual,
      isConfigured: isConfigured ?? this.isConfigured,
    );
  }
}

/// On-device location service handling GPS detection and verified manual fallbacks.
class LocationService {
  LocationService();

  static const List<CityPreset> verifiedCities = [
    CityPreset(
      name: 'Makkah al-Mukarramah',
      nameArabic: 'مكة المكرمة',
      latitude: 21.4225,
      longitude: 39.8262,
    ),
    CityPreset(
      name: 'Madinah al-Munawwarah',
      nameArabic: 'المدينة المنورة',
      latitude: 24.4672,
      longitude: 39.6111,
    ),
    CityPreset(
      name: 'Cairo, Egypt',
      nameArabic: 'القاهرة، مصر',
      latitude: 30.0444,
      longitude: 31.2357,
    ),
    CityPreset(
      name: 'Jerusalem (Al-Quds)',
      nameArabic: 'القدس الشريف',
      latitude: 31.7683,
      longitude: 35.2137,
    ),
    CityPreset(
      name: 'Istanbul, Turkey',
      nameArabic: 'إسطنبول، تركيا',
      latitude: 41.0082,
      longitude: 28.9784,
    ),
    CityPreset(
      name: 'London, UK',
      nameArabic: 'لندن، المملكة المتحدة',
      latitude: 51.5074,
      longitude: -0.1278,
    ),
    CityPreset(
      name: 'New York, USA',
      nameArabic: 'نيويورك، أمريكا',
      latitude: 40.7128,
      longitude: -74.0060,
    ),
    CityPreset(
      name: 'Jakarta, Indonesia',
      nameArabic: 'جاكرتا، إندونيسيا',
      latitude: -6.2088,
      longitude: 106.8456,
    ),
    CityPreset(
      name: 'Kuala Lumpur, Malaysia',
      nameArabic: 'كوالالمبور، ماليزيا',
      latitude: 3.1390,
      longitude: 101.6869,
    ),
  ];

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

  /// Attempts to fetch device coordinates via GPS.
  /// Returns null if GPS is disabled or permission denied.
  Future<UserLocation?> fetchCurrentGpsLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return null;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return null;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
        ),
      );

      return UserLocation(
        latitude: position.latitude,
        longitude: position.longitude,
        cityName: 'Current GPS Location',
        isManual: false,
        isConfigured: true,
      );
    } catch (e) {
      debugPrint('Error obtaining GPS coordinates: $e');
      return null;
    }
  }
}
