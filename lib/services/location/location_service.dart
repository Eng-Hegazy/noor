import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import 'city_database.dart';

enum LocationSourceType {
  gps,
  cachedGps,
  manual,
  unconfigured,
}

enum GpsError {
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  timeout,
  staleLocation,
  inaccurateLocation,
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
    this.fixTimestamp,
    this.accuracyMeters,
  });

  final double? latitude;
  final double? longitude;
  final String cityName;
  final String cityNameArabic;
  final String countryName;
  final String countryNameArabic;
  final String timezoneId;
  final LocationSourceType sourceType;
  final DateTime? fixTimestamp;
  final double? accuracyMeters;

  bool get isConfigured =>
      sourceType != LocationSourceType.unconfigured &&
      latitude != null &&
      longitude != null;

  bool get isManual => sourceType == LocationSourceType.manual;
  bool get isGps => sourceType == LocationSourceType.gps;
  bool get isCachedGps => sourceType == LocationSourceType.cachedGps;

  String localizedCity(bool isArabic) {
    if (!isConfigured) {
      return isArabic ? 'الموقع غير محدد' : 'Location Not Set';
    }
    return isArabic ? cityNameArabic : cityName;
  }

  /// Returns a truthful human-readable age of the fix if available,
  /// or null if timestamp is missing or after the current time.
  String? cachedAgeDescription(bool isArabic, [DateTime? now]) {
    if (fixTimestamp == null) return null;
    final currentTime = now ?? DateTime.now();
    final diff = currentTime.difference(fixTimestamp!);
    if (diff.isNegative) return null;
    final minutes = diff.inMinutes;
    if (minutes < 1) {
      return isArabic ? 'الآن' : 'Just now';
    } else if (minutes < 60) {
      return isArabic ? 'منذ $minutes دقيقة' : '$minutes min ago';
    } else {
      final hours = diff.inHours;
      return isArabic ? 'منذ $hours ساعة' : '$hours hr ago';
    }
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
    DateTime? fixTimestamp,
    double? accuracyMeters,
  }) {
    final nearest = CityDatabase.findNearest(latitude, longitude);
    return UserLocation(
      latitude: latitude,
      longitude: longitude,
      cityName: '${nearest.nameEn} (GPS)',
      cityNameArabic: '${nearest.nameAr} (موقعي - GPS)',
      countryName: nearest.countryEn,
      countryNameArabic: nearest.countryAr,
      timezoneId: nearest.timezoneId,
      sourceType: LocationSourceType.gps,
      fixTimestamp: fixTimestamp,
      accuracyMeters: accuracyMeters,
    );
  }

  factory UserLocation.fromCachedGps({
    required double latitude,
    required double longitude,
    DateTime? fixTimestamp,
    double? accuracyMeters,
  }) {
    final nearest = CityDatabase.findNearest(latitude, longitude);
    return UserLocation(
      latitude: latitude,
      longitude: longitude,
      cityName: '${nearest.nameEn} (Cached GPS)',
      cityNameArabic: '${nearest.nameAr} (موقع محفوظ)',
      countryName: nearest.countryEn,
      countryNameArabic: nearest.countryAr,
      timezoneId: nearest.timezoneId,
      sourceType: LocationSourceType.cachedGps,
      fixTimestamp: fixTimestamp,
      accuracyMeters: accuracyMeters,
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
    DateTime? fixTimestamp,
    double? accuracyMeters,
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
      fixTimestamp: fixTimestamp ?? this.fixTimestamp,
      accuracyMeters: accuracyMeters ?? this.accuracyMeters,
    );
  }
}

/// On-device location service handling live GPS detection and validated cached fallbacks.
/// Strictly validates freshness and accuracy of any cached fix against explicit policy thresholds.
class LocationService {
  LocationService({
    Future<bool> Function()? isServiceEnabledFn,
    Future<LocationPermission> Function()? checkPermissionFn,
    Future<LocationPermission> Function()? requestPermissionFn,
    Future<Position> Function({LocationSettings? locationSettings})?
        getCurrentPositionFn,
    Future<Position?> Function()? getLastKnownPositionFn,
    DateTime Function()? nowFn,
    Duration cachedFixMaxAge = const Duration(hours: 4),
    Duration cachedFixMaxFutureSkew = const Duration(minutes: 5),
    double cachedFixMaxAccuracyMeters = 3000.0,
  })  : _isServiceEnabledFn =
            isServiceEnabledFn ?? Geolocator.isLocationServiceEnabled,
        _checkPermissionFn = checkPermissionFn ?? Geolocator.checkPermission,
        _requestPermissionFn =
            requestPermissionFn ?? Geolocator.requestPermission,
        _getCurrentPositionFn =
            getCurrentPositionFn ?? Geolocator.getCurrentPosition,
        _getLastKnownPositionFn =
            getLastKnownPositionFn ?? Geolocator.getLastKnownPosition,
        _nowFn = nowFn ?? DateTime.now,
        _cachedFixMaxAge = cachedFixMaxAge,
        _cachedFixMaxFutureSkew = cachedFixMaxFutureSkew,
        _cachedFixMaxAccuracyMeters = cachedFixMaxAccuracyMeters;

  final Future<bool> Function() _isServiceEnabledFn;
  final Future<LocationPermission> Function() _checkPermissionFn;
  final Future<LocationPermission> Function() _requestPermissionFn;
  final Future<Position> Function({LocationSettings? locationSettings})
      _getCurrentPositionFn;
  final Future<Position?> Function() _getLastKnownPositionFn;
  final DateTime Function() _nowFn;
  final Duration _cachedFixMaxAge;
  final Duration _cachedFixMaxFutureSkew;
  final double _cachedFixMaxAccuracyMeters;

  /// Maximum allowed age for a cached platform position before it is deemed stale.
  Duration get cachedFixMaxAge => _cachedFixMaxAge;

  /// Maximum allowed uncertainty radius (meters) for a cached fix.
  double get cachedFixMaxAccuracyMeters => _cachedFixMaxAccuracyMeters;

  /// Checks if location services are enabled on device.
  Future<bool> isServiceEnabled() async {
    return _isServiceEnabledFn();
  }

  /// Checks current permission status.
  Future<LocationPermission> checkPermission() async {
    return _checkPermissionFn();
  }

  /// Requests permission from the user.
  Future<LocationPermission> requestPermission() async {
    return _requestPermissionFn();
  }

  /// Checks the last known location reported by the device OS/platform.
  Future<Position?> getLastKnownPosition() async {
    return _getLastKnownPositionFn();
  }

  /// Attempts to fetch device coordinates via GPS with structured error reporting.
  ///
  /// Flow:
  /// 1. Verifies location services and permissions.
  /// 2. Requests fresh high-accuracy GPS fix via [getCurrentPosition].
  /// 3. If fresh acquisition fails or times out, queries [getLastKnownPosition].
  /// 4. Validates cached fix against freshness ([cachedFixMaxAge]) and accuracy ([cachedFixMaxAccuracyMeters]) policies.
  /// 5. Rejects stale or inaccurate cached fixes with distinct error codes; never silently treats cached as fresh GPS.
  Future<GpsResult> fetchCurrentGpsLocation() async {
    try {
      final serviceEnabled = await _isServiceEnabledFn();
      if (!serviceEnabled) {
        return const GpsResult.failure(GpsError.serviceDisabled);
      }

      var permission = await _checkPermissionFn();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.unableToDetermine) {
        permission = await _requestPermissionFn();
        if (permission == LocationPermission.denied ||
            permission == LocationPermission.unableToDetermine) {
          return const GpsResult.failure(GpsError.permissionDenied);
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return const GpsResult.failure(GpsError.permissionDeniedForever);
      }

      Position? position;
      bool isFreshFix = false;
      Object? freshAcquisitionError;

      try {
        position = await _getCurrentPositionFn(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 15),
          ),
        );
        isFreshFix = true;
      } catch (freshErr) {
        freshAcquisitionError = freshErr;
        // Do not log sensitive details or coordinates
        debugPrint(
          'Fresh GPS acquisition unfulfilled. Evaluating cached platform position policy...',
        );
      }

      if (isFreshFix && position != null) {
        final location = UserLocation.fromGps(
          latitude: position.latitude,
          longitude: position.longitude,
          fixTimestamp: position.timestamp,
          accuracyMeters: position.accuracy,
        );
        return GpsResult.success(location);
      }

      // Fresh fix failed or timed out: query cached position
      Position? cachedPosition;
      try {
        cachedPosition = await _getLastKnownPositionFn();
      } catch (_) {}

      if (cachedPosition == null) {
        if (freshAcquisitionError is TimeoutException) {
          return const GpsResult.failure(GpsError.timeout);
        }
        return const GpsResult.failure(GpsError.unknown);
      }

      // 1. Freshness check: timestamp must be present and within policy thresholds
      final now = _nowFn();
      final fixTime = cachedPosition.timestamp;
      final age = now.difference(fixTime);
      final futureSkew = fixTime.difference(now);

      if (age > _cachedFixMaxAge || futureSkew > _cachedFixMaxFutureSkew) {
        debugPrint('Cached platform location rejected: fix age exceeds freshness policy.');
        return const GpsResult.failure(GpsError.staleLocation);
      }

      // 2. Accuracy check: accuracy must be strictly positive and within threshold
      final accuracy = cachedPosition.accuracy;
      if (accuracy <= 0.0 || accuracy > _cachedFixMaxAccuracyMeters || accuracy.isNaN) {
        debugPrint('Cached platform location rejected: uncertainty radius exceeds accuracy policy.');
        return const GpsResult.failure(GpsError.inaccurateLocation);
      }

      // Cached fix complies with both freshness and accuracy policies
      final location = UserLocation.fromCachedGps(
        latitude: cachedPosition.latitude,
        longitude: cachedPosition.longitude,
        fixTimestamp: cachedPosition.timestamp,
        accuracyMeters: cachedPosition.accuracy,
      );
      return GpsResult.success(location);
    } catch (e) {
      if (e is TimeoutException) {
        return const GpsResult.failure(GpsError.timeout);
      }
      return const GpsResult.failure(GpsError.unknown);
    }
  }
}
