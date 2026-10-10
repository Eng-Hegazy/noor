import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'notification_service.dart';

/// Concrete implementation of [NotificationService] using flutter_local_notifications.
///
/// Features:
/// 1. Android notification channel configuration with high importance
/// 2. Exact alarm scheduling via [FlutterLocalNotificationsPlugin.zonedSchedule]
/// 3. Notification cancellation per prayer or app-wide
/// 4. Permission requests handled gracefully without intrusive early prompts
/// 5. Dependency injection of [FlutterLocalNotificationsPlugin] for full unit testability
class LocalNotificationService implements NotificationService {
  LocalNotificationService({
    FlutterLocalNotificationsPlugin? plugin,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  static const String channelId = 'noor_prayer_channel';
  static const String channelName = 'Prayer Reminders';
  static const String channelDescription = 'Timely reminders for daily Islamic prayer times';

  static const Map<String, int> _prayerIds = {
    'fajr': 101,
    'sunrise': 102,
    'dhuhr': 103,
    'asr': 104,
    'maghrib': 105,
    'isha': 106,
  };

  @override
  Future<void> initialize() async {
    if (_initialized) return;

    // Initialize time zones for local notifications
    try {
      tz.initializeTimeZones();
    } catch (_) {
      // Timezone might already be initialized in test environment
    }

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
    );

    await _plugin.initialize(initSettings);

    // Create notification channel on Android
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      const channel = AndroidNotificationChannel(
        channelId,
        channelName,
        description: channelDescription,
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
      );
      await androidPlugin.createNotificationChannel(channel);
    }

    _initialized = true;
  }

  @override
  Future<bool> requestPermissions() async {
    await initialize();

    if (kIsWeb) return false;

    if (Platform.isAndroid) {
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (androidPlugin != null) {
        final granted = await androidPlugin.requestNotificationsPermission();
        return granted ?? false;
      }
    } else if (Platform.isIOS || Platform.isMacOS) {
      final darwinPlugin = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      if (darwinPlugin != null) {
        final granted = await darwinPlugin.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return granted ?? false;
      }
    }
    return true;
  }

  @override
  Future<void> schedulePrayerNotification({
    required String prayerName,
    required DateTime time,
    String? title,
    String? body,
  }) async {
    await initialize();

    final lowerName = prayerName.toLowerCase();
    final id = _prayerIds[lowerName] ?? 100;

    // If time is in the past for today, don't schedule an alarm in the past
    final now = DateTime.now();
    if (time.isBefore(now)) {
      return;
    }

    final scheduledDate = tz.TZDateTime.from(time, tz.local);

    const androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDescription,
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    );

    const darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
    );

    final notificationTitle = title ?? 'Time for ${_capitalize(prayerName)}';
    final notificationBody = body ?? 'It is time for the ${_capitalize(prayerName)} prayer.';

    try {
      await _plugin.zonedSchedule(
        id,
        notificationTitle,
        notificationBody,
        scheduledDate,
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (_) {
      try {
        await _plugin.zonedSchedule(
          id,
          notificationTitle,
          notificationBody,
          scheduledDate,
          details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      } catch (_) {}
    }
  }

  @override
  Future<void> cancelPrayerNotification(String prayerName) async {
    await initialize();
    final lowerName = prayerName.toLowerCase();
    final id = _prayerIds[lowerName] ?? 100;
    await _plugin.cancel(id);
  }

  @override
  Future<void> cancelAll() async {
    await initialize();
    await _plugin.cancelAll();
  }

  String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }
}
