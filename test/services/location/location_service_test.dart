import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/providers/location_provider.dart';
import 'package:noor/services/location/city_database.dart';
import 'package:noor/services/location/location_service.dart';

void main() {
  group('CityDatabase & Location Presets', () {
    test('contains verified cities with authentic coordinates and timezone mapping', () {
      expect(CityDatabase.cities.length, greaterThanOrEqualTo(90));

      final makkah = CityDatabase.cities.firstWhere((c) => c.nameEn.contains('Makkah'));
      expect(makkah.latitude, closeTo(21.4225, 0.001));
      expect(makkah.longitude, closeTo(39.8262, 0.001));
      expect(makkah.timezoneId, equals('Asia/Riyadh'));

      final cairo = CityDatabase.cities.firstWhere((c) => c.nameEn.contains('Cairo'));
      expect(cairo.latitude, closeTo(30.0444, 0.001));
      expect(cairo.longitude, closeTo(31.2357, 0.001));
      expect(cairo.timezoneId, equals('Africa/Cairo'));

      final jerusalem = CityDatabase.cities.firstWhere((c) => c.nameEn.contains('Jerusalem'));
      expect(jerusalem.latitude, closeTo(31.7683, 0.001));
      expect(jerusalem.longitude, closeTo(35.2137, 0.001));
      expect(jerusalem.timezoneId, equals('Asia/Jerusalem'));
    });

    test('UserLocation.unconfigured() starts as not configured without silent Makkah claim', () {
      final unconfigured = UserLocation.unconfigured();
      expect(unconfigured.isConfigured, isFalse);
      expect(unconfigured.isManual, isFalse);
      expect(unconfigured.cityName, contains('Not Set'));
    });

    test('UserLocationNotifier handles manual city selection', () {
      final notifier = UserLocationNotifier(LocationService());
      expect(notifier.state.isConfigured, isFalse);

      final cairo = CityDatabase.cities.firstWhere((c) => c.nameEn.contains('Cairo'));
      notifier.setManualCity(cairo);

      expect(notifier.state.isConfigured, isTrue);
      expect(notifier.state.cityName, equals(cairo.nameEn));
      expect(notifier.state.latitude, equals(cairo.latitude));
      expect(notifier.state.longitude, equals(cairo.longitude));
      expect(notifier.state.timezoneId, equals('Africa/Cairo'));
    });
  });
}
