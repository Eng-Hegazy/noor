/// Wraps flutter_local_notifications for prayer-time, advanced Fajr alarm,
/// and Islamic reminders.
abstract class NotificationService {
  Future<void> initialize();
  Future<bool> requestPermissions();
  Future<void> schedulePrayerNotification({
    required String prayerName,
    required DateTime time,
    String? title,
    String? body,
  });
  Future<void> cancelPrayerNotification(String prayerName);
  Future<void> cancelAll();

  /// Schedules a prayer notification with an explicit unique integer ID.
  Future<void> schedulePrayerWithId({
    required int id,
    required String prayerName,
    required DateTime time,
    String? title,
    String? body,
    bool playSound = true,
    bool enableVibration = true,
  }) async {}

  /// Schedules an urgent, high-priority Fajr alarm.
  Future<void> scheduleFajrAlarm({
    required int id,
    required DateTime time,
    required String title,
    required String body,
    bool playSound = true,
    bool enableVibration = true,
  }) async {}

  /// Cancels a specific notification by its unique ID.
  Future<void> cancelById(int id) async {}

  /// Triggers an immediate preview of the Fajr alarm.
  Future<void> triggerTestAlarm({
    required String title,
    required String body,
  }) async {}

  /// Triggers an immediate preview of standard prayer notification.
  Future<void> triggerTestPrayerNotification({
    required String title,
    required String body,
  }) async {}
}
