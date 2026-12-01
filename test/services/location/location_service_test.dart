import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:noor/core/providers/location_provider.dart';
import 'package:noor/services/location/city_database.dart';
import 'package:noor/services/location/location_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('CityDatabase & Location Presets', () {
    test(
        'contains verified cities with authentic coordinates and timezone mapping',
        () {
      expect(CityDatabase.cities.length, greaterThanOrEqualTo(90));

      final makkah =
          CityDatabase.cities.firstWhere((c) => c.nameEn.contains('Makkah'));
      expect(makkah.latitude, closeTo(21.4225, 0.001));
      expect(makkah.longitude, closeTo(39.8262, 0.001));
      expect(makkah.timezoneId, equals('Asia/Riyadh'));

      final cairo =
          CityDatabase.cities.firstWhere((c) => c.nameEn.contains('Cairo'));
      expect(cairo.latitude, closeTo(30.0444, 0.001));
      expect(cairo.longitude, closeTo(31.2357, 0.001));
      expect(cairo.timezoneId, equals('Africa/Cairo'));

      final jerusalem =
          CityDatabase.cities.firstWhere((c) => c.nameEn.contains('Jerusalem'));
      expect(jerusalem.latitude, closeTo(31.7683, 0.001));
      expect(jerusalem.longitude, closeTo(35.2137, 0.001));
      expect(jerusalem.timezoneId, equals('Asia/Jerusalem'));
    });

    test(
        'UserLocation.unconfigured() starts as not configured without silent Makkah claim',
        () {
      final unconfigured = UserLocation.unconfigured();
      expect(unconfigured.isConfigured, isFalse);
      expect(unconfigured.isManual, isFalse);
      expect(unconfigured.isGps, isFalse);
      expect(unconfigured.isCachedGps, isFalse);
      expect(unconfigured.cityName, contains('Not Set'));
      expect(unconfigured.localizedCity(true), 'الموقع غير محدد');
      expect(unconfigured.localizedCity(false), 'Location Not Set');
    });

    test('UserLocationNotifier handles manual city selection', () {
      final notifier = UserLocationNotifier(LocationService());
      expect(notifier.state.isConfigured, isFalse);

      final cairo =
          CityDatabase.cities.firstWhere((c) => c.nameEn.contains('Cairo'));
      notifier.setManualCity(cairo);

      expect(notifier.state.isConfigured, isTrue);
      expect(notifier.state.cityName, equals(cairo.nameEn));
      expect(notifier.state.latitude, equals(cairo.latitude));
      expect(notifier.state.longitude, equals(cairo.longitude));
      expect(notifier.state.timezoneId, equals('Africa/Cairo'));
      expect(notifier.state.isManual, isTrue);
      expect(notifier.state.isGps, isFalse);
      expect(notifier.state.isCachedGps, isFalse);
    });

    test('cachedAgeDescription formats fix age truthfully in Arabic and English',
        () {
      final fixedNow = DateTime.utc(2026, 10, 30, 12, 0, 0);

      // 30 seconds ago (< 1 minute)
      final locJustNow = UserLocation.fromCachedGps(
        latitude: 30.0444,
        longitude: 31.2357,
        fixTimestamp: fixedNow.subtract(const Duration(seconds: 30)),
        accuracyMeters: 15.0,
      );
      expect(locJustNow.cachedAgeDescription(false, fixedNow), equals('Just now'));
      expect(locJustNow.cachedAgeDescription(true, fixedNow), equals('الآن'));

      // 25 minutes ago
      final loc25Min = UserLocation.fromCachedGps(
        latitude: 30.0444,
        longitude: 31.2357,
        fixTimestamp: fixedNow.subtract(const Duration(minutes: 25)),
        accuracyMeters: 20.0,
      );
      expect(loc25Min.cachedAgeDescription(false, fixedNow), equals('25 min ago'));
      expect(loc25Min.cachedAgeDescription(true, fixedNow), equals('منذ 25 دقيقة'));

      // 2 hours ago
      final loc2Hours = UserLocation.fromCachedGps(
        latitude: 30.0444,
        longitude: 31.2357,
        fixTimestamp: fixedNow.subtract(const Duration(hours: 2)),
        accuracyMeters: 50.0,
      );
      expect(loc2Hours.cachedAgeDescription(false, fixedNow), equals('2 hr ago'));
      expect(loc2Hours.cachedAgeDescription(true, fixedNow), equals('منذ 2 ساعة'));

      // Missing timestamp returns null
      final locNoTs = UserLocation.fromCachedGps(
        latitude: 30.0444,
        longitude: 31.2357,
        fixTimestamp: null,
        accuracyMeters: 50.0,
      );
      expect(locNoTs.cachedAgeDescription(false, fixedNow), isNull);
    });
  });

  group('LocationService Permission Gating & Denial Paths', () {
    test('returns GpsError.serviceDisabled when device GPS is disabled',
        () async {
      final service = LocationService(
        isServiceEnabledFn: () async => false,
      );

      final result = await service.fetchCurrentGpsLocation();
      expect(result.isSuccess, isFalse);
      expect(result.error, equals(GpsError.serviceDisabled));
      expect(result.location, isNull);
    });

    test('returns GpsError.permissionDenied when user denies permission prompt',
        () async {
      final service = LocationService(
        isServiceEnabledFn: () async => true,
        checkPermissionFn: () async => LocationPermission.denied,
        requestPermissionFn: () async => LocationPermission.denied,
      );

      final result = await service.fetchCurrentGpsLocation();
      expect(result.isSuccess, isFalse);
      expect(result.error, equals(GpsError.permissionDenied));
      expect(result.location, isNull);
    });

    test(
        'returns GpsError.permissionDeniedForever when permission is permanently denied',
        () async {
      final service = LocationService(
        isServiceEnabledFn: () async => true,
        checkPermissionFn: () async => LocationPermission.deniedForever,
      );

      final result = await service.fetchCurrentGpsLocation();
      expect(result.isSuccess, isFalse);
      expect(result.error, equals(GpsError.permissionDeniedForever));
      expect(result.location, isNull);
    });

    test(
        'handles LocationPermission.unableToDetermine by requesting permission',
        () async {
      var requestCalled = false;
      final service = LocationService(
        isServiceEnabledFn: () async => true,
        checkPermissionFn: () async => LocationPermission.unableToDetermine,
        requestPermissionFn: () async {
          requestCalled = true;
          return LocationPermission.whileInUse;
        },
        getCurrentPositionFn: ({LocationSettings? locationSettings}) async =>
            Position(
          latitude: 30.0444,
          longitude: 31.2357,
          timestamp: DateTime.now(),
          accuracy: 10.0,
          altitude: 0.0,
          altitudeAccuracy: 0.0,
          heading: 0.0,
          headingAccuracy: 0.0,
          speed: 0.0,
          speedAccuracy: 0.0,
        ),
      );

      final result = await service.fetchCurrentGpsLocation();
      expect(requestCalled, isTrue);
      expect(result.isSuccess, isTrue);
    });
  });

  group('LocationService Fresh vs Cached GPS Freshness & Accuracy Policy', () {
    final fixedNow = DateTime.utc(2026, 10, 30, 14, 0, 0);

    test('fresh GPS fix is accepted and truthfully classified as LocationSourceType.gps',
        () async {
      final freshTime = fixedNow.subtract(const Duration(seconds: 5));
      final service = LocationService(
        isServiceEnabledFn: () async => true,
        checkPermissionFn: () async => LocationPermission.whileInUse,
        nowFn: () => fixedNow,
        getCurrentPositionFn: ({LocationSettings? locationSettings}) async {
          return Position(
            latitude: 30.0444,
            longitude: 31.2357,
            timestamp: freshTime,
            accuracy: 12.0,
            altitude: 0.0,
            altitudeAccuracy: 0.0,
            heading: 0.0,
            headingAccuracy: 0.0,
            speed: 0.0,
            speedAccuracy: 0.0,
          );
        },
      );

      final result = await service.fetchCurrentGpsLocation();
      expect(result.isSuccess, isTrue);
      expect(result.error, isNull);
      expect(result.location, isNotNull);
      expect(result.location!.sourceType, equals(LocationSourceType.gps));
      expect(result.location!.isGps, isTrue);
      expect(result.location!.isCachedGps, isFalse);
      expect(result.location!.cityName, contains('(GPS)'));
      expect(result.location!.cityNameArabic, contains('(موقعي - GPS)'));
      expect(result.location!.fixTimestamp, equals(freshTime));
      expect(result.location!.accuracyMeters, equals(12.0));
    });

    test(
        'valid cached fix within freshness and accuracy policy is accepted as LocationSourceType.cachedGps',
        () async {
      // 30 minutes old, 45m accuracy (well within 4-hour and 3000m threshold)
      final cachedTime = fixedNow.subtract(const Duration(minutes: 30));
      final service = LocationService(
        isServiceEnabledFn: () async => true,
        checkPermissionFn: () async => LocationPermission.whileInUse,
        nowFn: () => fixedNow,
        getCurrentPositionFn: ({LocationSettings? locationSettings}) async {
          throw TimeoutException('GNSS acquisition timed out');
        },
        getLastKnownPositionFn: () async => Position(
          latitude: 31.0409,
          longitude: 31.3785, // El Mansoura
          timestamp: cachedTime,
          accuracy: 45.0,
          altitude: 0.0,
          altitudeAccuracy: 0.0,
          heading: 0.0,
          headingAccuracy: 0.0,
          speed: 0.0,
          speedAccuracy: 0.0,
        ),
      );

      final result = await service.fetchCurrentGpsLocation();
      expect(result.isSuccess, isTrue);
      expect(result.error, isNull);
      expect(result.location, isNotNull);
      expect(result.location!.sourceType, equals(LocationSourceType.cachedGps));
      expect(result.location!.isCachedGps, isTrue);
      expect(result.location!.isGps, isFalse);
      expect(result.location!.cityName, contains('(Cached GPS)'));
      expect(result.location!.cityNameArabic, contains('(موقع محفوظ)'));
      expect(result.location!.fixTimestamp, equals(cachedTime));
      expect(result.location!.accuracyMeters, equals(45.0));
    });

    test('stale cached fix older than policy threshold (4 hours) is rejected with GpsError.staleLocation',
        () async {
      // 5 hours old (> 4 hours max age policy)
      final staleTime = fixedNow.subtract(const Duration(hours: 5));
      final service = LocationService(
        isServiceEnabledFn: () async => true,
        checkPermissionFn: () async => LocationPermission.whileInUse,
        nowFn: () => fixedNow,
        getCurrentPositionFn: ({LocationSettings? locationSettings}) async {
          throw TimeoutException('GPS timed out');
        },
        getLastKnownPositionFn: () async => Position(
          latitude: 30.0444,
          longitude: 31.2357,
          timestamp: staleTime,
          accuracy: 15.0,
          altitude: 0.0,
          altitudeAccuracy: 0.0,
          heading: 0.0,
          headingAccuracy: 0.0,
          speed: 0.0,
          speedAccuracy: 0.0,
        ),
      );

      final result = await service.fetchCurrentGpsLocation();
      expect(result.isSuccess, isFalse);
      expect(result.error, equals(GpsError.staleLocation));
      expect(result.location, isNull);
    });

    test('cached fix with clock-skew timestamp in distant future is rejected with GpsError.staleLocation',
        () async {
      // 1 hour in the future (> 5 min future skew policy)
      final futureTime = fixedNow.add(const Duration(hours: 1));
      final service = LocationService(
        isServiceEnabledFn: () async => true,
        checkPermissionFn: () async => LocationPermission.whileInUse,
        nowFn: () => fixedNow,
        getCurrentPositionFn: ({LocationSettings? locationSettings}) async {
          throw TimeoutException('GPS timed out');
        },
        getLastKnownPositionFn: () async => Position(
          latitude: 30.0444,
          longitude: 31.2357,
          timestamp: futureTime,
          accuracy: 20.0,
          altitude: 0.0,
          altitudeAccuracy: 0.0,
          heading: 0.0,
          headingAccuracy: 0.0,
          speed: 0.0,
          speedAccuracy: 0.0,
        ),
      );

      final result = await service.fetchCurrentGpsLocation();
      expect(result.isSuccess, isFalse);
      expect(result.error, equals(GpsError.staleLocation));
    });

    test('inaccurate cached fix with uncertainty > 3000m is rejected with GpsError.inaccurateLocation',
        () async {
      // 5000m accuracy radius (> 3000m policy threshold)
      final recentTime = fixedNow.subtract(const Duration(minutes: 10));
      final service = LocationService(
        isServiceEnabledFn: () async => true,
        checkPermissionFn: () async => LocationPermission.whileInUse,
        nowFn: () => fixedNow,
        getCurrentPositionFn: ({LocationSettings? locationSettings}) async {
          throw TimeoutException('GPS timed out');
        },
        getLastKnownPositionFn: () async => Position(
          latitude: 30.0444,
          longitude: 31.2357,
          timestamp: recentTime,
          accuracy: 5000.0,
          altitude: 0.0,
          altitudeAccuracy: 0.0,
          heading: 0.0,
          headingAccuracy: 0.0,
          speed: 0.0,
          speedAccuracy: 0.0,
        ),
      );

      final result = await service.fetchCurrentGpsLocation();
      expect(result.isSuccess, isFalse);
      expect(result.error, equals(GpsError.inaccurateLocation));
    });

    test('cached fix with non-positive (<=0) accuracy is rejected with GpsError.inaccurateLocation',
        () async {
      final recentTime = fixedNow.subtract(const Duration(minutes: 10));
      final service = LocationService(
        isServiceEnabledFn: () async => true,
        checkPermissionFn: () async => LocationPermission.whileInUse,
        nowFn: () => fixedNow,
        getCurrentPositionFn: ({LocationSettings? locationSettings}) async {
          throw TimeoutException('GPS timed out');
        },
        getLastKnownPositionFn: () async => Position(
          latitude: 30.0444,
          longitude: 31.2357,
          timestamp: recentTime,
          accuracy: 0.0,
          altitude: 0.0,
          altitudeAccuracy: 0.0,
          heading: 0.0,
          headingAccuracy: 0.0,
          speed: 0.0,
          speedAccuracy: 0.0,
        ),
      );

      final result = await service.fetchCurrentGpsLocation();
      expect(result.isSuccess, isFalse);
      expect(result.error, equals(GpsError.inaccurateLocation));
    });

    test('cached fix with NaN accuracy is rejected with GpsError.inaccurateLocation',
        () async {
      final recentTime = fixedNow.subtract(const Duration(minutes: 10));
      final service = LocationService(
        isServiceEnabledFn: () async => true,
        checkPermissionFn: () async => LocationPermission.whileInUse,
        nowFn: () => fixedNow,
        getCurrentPositionFn: ({LocationSettings? locationSettings}) async {
          throw TimeoutException('GPS timed out');
        },
        getLastKnownPositionFn: () async => Position(
          latitude: 30.0444,
          longitude: 31.2357,
          timestamp: recentTime,
          accuracy: double.nan,
          altitude: 0.0,
          altitudeAccuracy: 0.0,
          heading: 0.0,
          headingAccuracy: 0.0,
          speed: 0.0,
          speedAccuracy: 0.0,
        ),
      );

      final result = await service.fetchCurrentGpsLocation();
      expect(result.isSuccess, isFalse);
      expect(result.error, equals(GpsError.inaccurateLocation));
    });

    test('returns GpsError.timeout when fresh fix times out and cached fix is unavailable',
        () async {
      final service = LocationService(
        isServiceEnabledFn: () async => true,
        checkPermissionFn: () async => LocationPermission.whileInUse,
        getCurrentPositionFn: ({LocationSettings? locationSettings}) async {
          throw TimeoutException('GPS signal timed out');
        },
        getLastKnownPositionFn: () async => null,
      );

      final result = await service.fetchCurrentGpsLocation();
      expect(result.isSuccess, isFalse);
      expect(result.error, equals(GpsError.timeout));
    });
  });

  group('UserLocationNotifier State Management & Persistence', () {
    test(
        'UserLocationNotifier preserves previous manual location when GPS detection fails',
        () async {
      final cairo =
          CityDatabase.cities.firstWhere((c) => c.nameEn.contains('Cairo'));

      final failingService = LocationService(
        isServiceEnabledFn: () async => true,
        checkPermissionFn: () async => LocationPermission.denied,
        requestPermissionFn: () async => LocationPermission.denied,
      );

      final notifier = UserLocationNotifier(failingService);
      // User previously selected manual city
      notifier.setManualCity(cairo);
      expect(notifier.state.cityName, equals(cairo.nameEn));

      // Attempt GPS detection which fails due to denied permission
      final result = await notifier.detectGpsLocation();
      expect(result.isSuccess, isFalse);
      expect(result.error, equals(GpsError.permissionDenied));

      // Existing manual selection is preserved, not overwritten or wiped
      expect(notifier.state.cityName, equals(cairo.nameEn));
      expect(notifier.state.isConfigured, isTrue);
      expect(notifier.state.isManual, isTrue);
    });

    test(
        'UserLocationNotifier preserves location when cached position is stale',
        () async {
      final alexandria =
          CityDatabase.cities.firstWhere((c) => c.nameEn.contains('Alexandria'));

      final staleService = LocationService(
        isServiceEnabledFn: () async => true,
        checkPermissionFn: () async => LocationPermission.whileInUse,
        getCurrentPositionFn: ({LocationSettings? locationSettings}) async {
          throw TimeoutException('GPS timed out');
        },
        getLastKnownPositionFn: () async => Position(
          latitude: 30.0444,
          longitude: 31.2357,
          timestamp: DateTime.now().subtract(const Duration(hours: 10)),
          accuracy: 20.0,
          altitude: 0.0,
          altitudeAccuracy: 0.0,
          heading: 0.0,
          headingAccuracy: 0.0,
          speed: 0.0,
          speedAccuracy: 0.0,
        ),
      );

      final notifier = UserLocationNotifier(staleService);
      notifier.setManualCity(alexandria);

      final result = await notifier.detectGpsLocation();
      expect(result.isSuccess, isFalse);
      expect(result.error, equals(GpsError.staleLocation));

      // Original manual city preserved
      expect(notifier.state.cityName, equals(alexandria.nameEn));
      expect(notifier.state.isManual, isTrue);
    });

    test('UserLocationNotifier updates state when fresh GPS detection succeeds',
        () async {
      final successService = LocationService(
        isServiceEnabledFn: () async => true,
        checkPermissionFn: () async => LocationPermission.whileInUse,
        getCurrentPositionFn: ({LocationSettings? locationSettings}) async {
          return Position(
            latitude: 21.4225,
            longitude: 39.8262,
            timestamp: DateTime.now(),
            accuracy: 5.0,
            altitude: 0.0,
            altitudeAccuracy: 0.0,
            heading: 0.0,
            headingAccuracy: 0.0,
            speed: 0.0,
            speedAccuracy: 0.0,
          );
        },
      );

      final notifier = UserLocationNotifier(successService);
      final result = await notifier.detectGpsLocation();

      expect(result.isSuccess, isTrue);
      expect(notifier.state.isConfigured, isTrue);
      expect(notifier.state.sourceType, equals(LocationSourceType.gps));
      expect(notifier.state.latitude, closeTo(21.4225, 0.001));
    });

    test('UserLocationNotifier updates state and persists when cached GPS succeeds',
        () async {
      final fixTime = DateTime.utc(2026, 10, 30, 10, 0, 0);
      final successCachedService = LocationService(
        isServiceEnabledFn: () async => true,
        checkPermissionFn: () async => LocationPermission.whileInUse,
        nowFn: () => fixTime.add(const Duration(minutes: 15)),
        getCurrentPositionFn: ({LocationSettings? locationSettings}) async {
          throw TimeoutException('GPS signal timed out');
        },
        getLastKnownPositionFn: () async => Position(
          latitude: 30.0444,
          longitude: 31.2357,
          timestamp: fixTime,
          accuracy: 25.0,
          altitude: 0.0,
          altitudeAccuracy: 0.0,
          heading: 0.0,
          headingAccuracy: 0.0,
          speed: 0.0,
          speedAccuracy: 0.0,
        ),
      );

      final notifier = UserLocationNotifier(successCachedService);
      final result = await notifier.detectGpsLocation();

      expect(result.isSuccess, isTrue);
      expect(notifier.state.isConfigured, isTrue);
      expect(notifier.state.sourceType, equals(LocationSourceType.cachedGps));
      expect(notifier.state.isCachedGps, isTrue);
      expect(notifier.state.latitude, closeTo(30.0444, 0.001));
      expect(notifier.state.fixTimestamp, equals(fixTime));
      expect(notifier.state.accuracyMeters, equals(25.0));

      // Test reloading from SharedPreferences
      final reloadedNotifier = UserLocationNotifier(successCachedService);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(reloadedNotifier.state.sourceType, equals(LocationSourceType.cachedGps));
      expect(reloadedNotifier.state.fixTimestamp, equals(fixTime));
      expect(reloadedNotifier.state.accuracyMeters, equals(25.0));
    });
  });
}
