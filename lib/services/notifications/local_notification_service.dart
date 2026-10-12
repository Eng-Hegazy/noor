import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'notification_service.dart';

/// Concrete implementation of [NotificationService] using flutter_local_notifications.
///
/// Features:
/// 1. Android notification channels for general prayers and high-urgency Fajr alarm
/// 2. Exact alarm scheduling via [FlutterLocalNotificationsPlugin.zonedSchedule]
/// 3. Rolling multi-day prayer schedule (7 days ahead)
/// 4. Dedicated Fajr Alarm with custom audio attributes, priority, and test capability
/// 5. Permission requests handled gracefully without intrusive early prompts
/// 6. Dependency injection of [FlutterLocalNotificationsPlugin] for full unit testability
class LocalNotificationService implements NotificationService {
  LocalNotificationService({
    FlutterLocalNotificationsPlugin? plugin,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  // Prayer Reminders Channel
  static const String channelId = 'noor_prayer_channel';
  static const String channelName = 'مواقيت الصلاة / Prayer Reminders';
  static const String channelDescription = 'تنبيهات مواقيت الصلاة اليومية في أوقاتها المحددة';

  // Dedicated High-Priority Fajr Alarm Channel
  static const String fajrChannelId = 'noor_fajr_alarm_channel';
  static const String fajrChannelName = 'منبه الفجر المتقدم / Fajr Alarm';
  static const String fajrChannelDescription = 'منبه عالي الأولوية للاستيقاظ لصلاة الفجر في موعدها';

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

    // Create notification channels on Android
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      // 1. Prayer Channel
      const prayerChannel = AndroidNotificationChannel(
        channelId,
        channelName,
        description: channelDescription,
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
      );
      await androidPlugin.createNotificationChannel(prayerChannel);

      // 2. High-urgency Fajr Alarm Channel
      const fajrChannel = AndroidNotificationChannel(
        fajrChannelId,
        fajrChannelName,
        description: fajrChannelDescription,
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
        audioAttributesUsage: AudioAttributesUsage.alarm,
      );
      await androidPlugin.createNotificationChannel(fajrChannel);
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
    final lowerName = prayerName.toLowerCase();
    final id = _prayerIds[lowerName] ?? 100;
    await schedulePrayerWithId(
      id: id,
      prayerName: prayerName,
      time: time,
      title: title,
      body: body,
    );
  }

  @override
  Future<void> schedulePrayerWithId({
    required int id,
    required String prayerName,
    required DateTime time,
    String? title,
    String? body,
    bool playSound = true,
    bool enableVibration = true,
  }) async {
    await initialize();

    final now = DateTime.now();
    if (time.isBefore(now)) {
      return;
    }

    final scheduledDate = tz.TZDateTime.from(time, tz.local);

    final androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDescription,
      importance: Importance.max,
      priority: Priority.high,
      playSound: playSound,
      enableVibration: enableVibration,
      category: AndroidNotificationCategory.reminder,
    );

    final darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: playSound,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
    );

    final notificationTitle = title ?? 'Time for ${_capitalize(prayerName)}';
    final notificationBody =
        body ?? 'It is time for the ${_capitalize(prayerName)} prayer.';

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
  Future<void> scheduleFajrAlarm({
    required int id,
    required DateTime time,
    required String title,
    required String body,
    bool playSound = true,
    bool enableVibration = true,
  }) async {
    await initialize();

    final now = DateTime.now();
    if (time.isBefore(now)) {
      return;
    }

    final scheduledDate = tz.TZDateTime.from(time, tz.local);

    final androidDetails = AndroidNotificationDetails(
      fajrChannelId,
      fajrChannelName,
      channelDescription: fajrChannelDescription,
      importance: Importance.max,
      priority: Priority.max,
      playSound: playSound,
      enableVibration: enableVibration,
      fullScreenIntent: true,
      category: AndroidNotificationCategory.alarm,
      audioAttributesUsage: AudioAttributesUsage.alarm,
    );

    final darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: playSound,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
    );

    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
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
          title,
          body,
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
  Future<void> cancelById(int id) async {
    await initialize();
    await _plugin.cancel(id);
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

  @override
  Future<void> triggerTestAlarm({
    required String title,
    required String body,
  }) async {
    await initialize();

    const androidDetails = AndroidNotificationDetails(
      fajrChannelId,
      fajrChannelName,
      channelDescription: fajrChannelDescription,
      importance: Importance.max,
      priority: Priority.max,
      playSound: true,
      enableVibration: true,
      fullScreenIntent: true,
      category: AndroidNotificationCategory.alarm,
      audioAttributesUsage: AudioAttributesUsage.alarm,
    );

    const details = NotificationDetails(android: androidDetails);
    await _plugin.show(2999, title, body, details);
  }

  @override
  Future<void> triggerTestPrayerNotification({
    required String title,
    required String body,
  }) async {
    await initialize();

    const androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDescription,
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    );

    const details = NotificationDetails(android: androidDetails);
    await _plugin.show(2998, title, body, details);
  }

  String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }
}
