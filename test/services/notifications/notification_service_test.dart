import 'package:adhan_dart/adhan_dart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/providers/notification_providers.dart';
import 'package:noor/services/notifications/notification_service.dart';

class MockNotificationService implements NotificationService {
  final List<String> scheduled = [];
  final List<String> cancelled = [];
  bool permissionsRequested = false;
  bool isInitialized = false;

  @override
  Future<void> initialize() async {
    isInitialized = true;
  }

  @override
  Future<void> schedulePrayerNotification({
    required String prayerName,
    required DateTime time,
    String? title,
    String? body,
  }) async {
    scheduled.add(prayerName);
  }

  @override
  Future<void> cancelPrayerNotification(String prayerName) async {
    cancelled.add(prayerName);
  }

  @override
  Future<void> cancelAll() async {
    cancelled.clear();
    scheduled.clear();
  }

  @override
  Future<bool> requestPermissions() async {
    permissionsRequested = true;
    return true;
  }
}

void main() {
  group('NotificationService & NotificationPreferencesState', () {
    test('NotificationPreferencesState correctly maps prayer keys', () {
      const state = NotificationPreferencesState(
        preferences: {
          'fajr': true,
          'dhuhr': false,
          'asr': true,
          'maghrib': true,
          'isha': false,
        },
      );

      expect(state.isEnabled(Prayer.fajr), isTrue);
      expect(state.isEnabled(Prayer.dhuhr), isFalse);
      expect(state.isEnabled(Prayer.asr), isTrue);
      expect(state.isEnabled(Prayer.maghrib), isTrue);
      expect(state.isEnabled(Prayer.isha), isFalse);
      expect(state.isEnabled(Prayer.sunrise), isFalse);
    });

    test('MockNotificationService records schedule, cancel, and permissions', () async {
      final service = MockNotificationService();

      await service.initialize();
      expect(service.isInitialized, isTrue);

      await service.requestPermissions();
      expect(service.permissionsRequested, isTrue);

      await service.schedulePrayerNotification(
        prayerName: 'fajr',
        time: DateTime.now().add(const Duration(hours: 1)),
        title: 'Fajr',
        body: 'Time for Fajr',
      );
      expect(service.scheduled, contains('fajr'));

      await service.cancelPrayerNotification('fajr');
      expect(service.cancelled, contains('fajr'));

      await service.cancelAll();
      expect(service.scheduled, isEmpty);
      expect(service.cancelled, isEmpty);
    });
  });
}
