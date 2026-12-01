/// Diagnostic model providing insight into notification permissions, exact alarm capability,
/// scheduled alarms, and timezone state.
class AlarmDiagnosticStatus {
  const AlarmDiagnosticStatus({
    required this.notificationsPermissionGranted,
    required this.canScheduleExactAlarms,
    required this.activeScheduledCount,
    required this.timezoneId,
    this.lastRescheduledAt,
    this.hasInexactFallback = false,
  });

  final bool notificationsPermissionGranted;
  final bool canScheduleExactAlarms;
  final int activeScheduledCount;
  final String timezoneId;
  final DateTime? lastRescheduledAt;
  final bool hasInexactFallback;
}

/// Result of an alarm scheduling operation, clearly distinguishing between
/// exact alarms, inexact fallbacks (e.g. when battery optimization or permissions
/// prevent exact timing), and failures.
enum AlarmSchedulingResult {
  exact,
  inexactFallback,
  failed,
}

/// Wraps flutter_local_notifications for prayer-time, advanced Fajr alarm,
/// and Islamic reminders.
abstract class NotificationService {
  Future<void> initialize();
  Future<bool> requestPermissions();

  /// Checks whether exact alarms can be scheduled on the current device platform.
  /// On Android 12+ (API 31+), checks whether SCHEDULE_EXACT_ALARM is granted.
  /// On iOS/macOS or platforms without exact alarm restrictions, returns true.
  Future<bool> canScheduleExactAlarms();

  /// Requests the system permission to schedule exact alarms (Android 12+).
  /// Typically directs the user to the system "Alarms & Reminders" settings screen.
  /// Returns true if granted or not required, false if denied.
  Future<bool> requestExactAlarmsPermission();

  /// Retrieves diagnostic information about the notification subsystem,
  /// permission states, exact alarm scheduling eligibility, and scheduled alarms count.
  Future<AlarmDiagnosticStatus> getAlarmDiagnostics() async =>
      const AlarmDiagnosticStatus(
        notificationsPermissionGranted: true,
        canScheduleExactAlarms: true,
        activeScheduledCount: 0,
        timezoneId: 'UTC',
      );

  /// Reschedules all prayer notifications and alarms for the rolling 7-day window.
  /// Typically called upon device boot, timezone changes, or manual user refresh.
  Future<void> rescheduleAllAlarms({Future<void> Function()? onReschedule}) async {
    if (onReschedule != null) {
      await onReschedule();
    }
  }

  Future<AlarmSchedulingResult> schedulePrayerNotification({
    required String prayerName,
    required DateTime time,
    String? title,
    String? body,
  });

  Future<void> cancelPrayerNotification(String prayerName);
  Future<void> cancelAll();

  /// Schedules a prayer notification with an explicit unique integer ID.
  Future<AlarmSchedulingResult> schedulePrayerWithId({
    required int id,
    required String prayerName,
    required DateTime time,
    String? title,
    String? body,
    bool playSound = true,
    bool enableVibration = true,
  }) async => AlarmSchedulingResult.failed;

  /// Schedules an urgent, high-priority Fajr alarm.
  Future<AlarmSchedulingResult> scheduleFajrAlarm({
    required int id,
    required DateTime time,
    required String title,
    required String body,
    bool playSound = true,
    bool enableVibration = true,
  }) async => AlarmSchedulingResult.failed;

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
