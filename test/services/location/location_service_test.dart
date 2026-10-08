import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/providers/location_provider.dart';
import 'package:noor/services/location/location_service.dart';

void main() {
  group('LocationService & Presets', () {
    test('contains verified cities with authentic coordinates', () {
      expect(LocationService.verifiedCities.length, equals(9));

      final makkah = LocationService.verifiedCities.firstWhere((c) => c.name.contains('Makkah'));
      expect(makkah.latitude, closeTo(21.4225, 0.001));
      expect(makkah.longitude, closeTo(39.8262, 0.001));

      final cairo = LocationService.verifiedCities.firstWhere((c) => c.name.contains('Cairo'));
      expect(cairo.latitude, closeTo(30.0444, 0.001));
      expect(cairo.longitude, closeTo(31.2357, 0.001));

      final jerusalem = LocationService.verifiedCities.firstWhere((c) => c.name.contains('Jerusalem'));
      expect(jerusalem.latitude, closeTo(31.7683, 0.001));
      expect(jerusalem.longitude, closeTo(35.2137, 0.001));
    });

    test('UserLocation.unconfigured() starts as not configured without silent Makkah claim', () {
      final unconfigured = UserLocation.unconfigured();
      expect(unconfigured.isConfigured, isFalse);
      expect(unconfigured.isManual, isTrue);
      expect(unconfigured.cityName, contains('Not Set'));
    });

    test('UserLocationNotifier handles manual city selection', () {
      final notifier = UserLocationNotifier(LocationService());
      expect(notifier.state.isConfigured, isFalse);

      final cairo = LocationService.verifiedCities.firstWhere((c) => c.name.contains('Cairo'));
      notifier.setManualCity(cairo);

      expect(notifier.state.isConfigured, isTrue);
      expect(notifier.state.cityName, equals(cairo.name));
      expect(notifier.state.latitude, equals(cairo.latitude));
      expect(notifier.state.longitude, equals(cairo.longitude));
    });
  });
}
