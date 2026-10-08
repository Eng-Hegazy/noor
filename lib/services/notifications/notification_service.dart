/// Wraps flutter_local_notifications for prayer-time and adhkar
/// reminders. Scaffolding only in this milestone — implementation lands
/// alongside the Prayer feature (adhan_dart integration), since
/// notification scheduling needs real prayer-time data to schedule
/// against, not placeholder times.
abstract interface class NotificationService {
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
}
