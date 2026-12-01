import 'package:flutter/services.dart';

/// Android bridge for full-length Adhan playback and persistent, stoppable alarms.
/// On platforms without the native bridge, the app retains its local notification fallback.
class RealAlarmBridge {
  RealAlarmBridge._();

  static const MethodChannel _channel =
      MethodChannel('org.noor.noor/real_alarms');

  static Future<String?> schedule({
    required int id,
    required DateTime time,
    required String title,
    required String body,
    required String mode,
    required bool soundEnabled,
    required bool vibrationEnabled,
    int? snoozeMinutes,
    String? language,
  }) async {
    try {
      return await _channel.invokeMethod<String>('scheduleAlarm', {
        'id': id,
        'atMillis': time.millisecondsSinceEpoch,
        'title': title,
        'body': body,
        'mode': mode,
        'soundEnabled': soundEnabled,
        'vibrationEnabled': vibrationEnabled,
        if (snoozeMinutes != null) 'snoozeMinutes': snoozeMinutes,
        if (language != null) 'language': language,
      });
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  static Future<void> stop() async {
    try {
      await _channel.invokeMethod<void>('stopAlarm');
    } on MissingPluginException {
      // Non-Android platform.
    } on PlatformException {
      // Keep Flutter fallback.
    }
  }

  static Future<void> setSnoozeMinutes(int minutes) async {
    try {
      await _channel
          .invokeMethod<void>('setSnoozeMinutes', {'minutes': minutes});
    } on MissingPluginException {
      // Non-Android platform.
    } on PlatformException {
      // Keep Flutter fallback.
    }
  }

  static Future<int?> getSnoozeMinutes() async {
    try {
      return await _channel.invokeMethod<int>('getSnoozeMinutes');
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  static Future<void> cancel(int id) async {
    try {
      await _channel.invokeMethod<void>('cancelAlarm', {'id': id});
    } on MissingPluginException {
      // Non-Android platform.
    } on PlatformException {
      // Keep Flutter's local notification fallback intact.
    }
  }

  /// Cancels an original alarm without canceling a snooze already scheduled for it.
  static Future<void> cancelBase(int id) async {
    try {
      await _channel.invokeMethod<void>('cancelAlarmBase', {'id': id});
    } on MissingPluginException {
      // Non-Android platform.
    } on PlatformException {
      // Keep the pending snooze intact if the native bridge is unavailable.
    }
  }

  static Future<void> cancelAll() async {
    try {
      await _channel.invokeMethod<void>('cancelAllAlarms');
    } on MissingPluginException {
      // Non-Android platform.
    } on PlatformException {
      // Keep Flutter's local notification fallback intact.
    }
  }

  static Future<bool> triggerNow({
    required String mode,
    required String title,
    required String body,
  }) async {
    try {
      await _channel.invokeMethod<void>('triggerAlarmNow', {
        'mode': mode,
        'title': title,
        'body': body,
      });
      return true;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  static Future<Map<String, String?>?> getSoundChoice() async {
    try {
      final result = await _channel
          .invokeMapMethod<String, dynamic>('getAlarmSoundChoice');
      if (result == null) return null;
      return {
        'choice': result['choice'] as String?,
        'uri': result['uri'] as String?,
      };
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  static Future<void> setSoundChoice(String choice) async {
    try {
      await _channel
          .invokeMethod<void>('setAlarmSoundChoice', {'choice': choice});
    } on MissingPluginException {
      // Non-Android platform.
    } on PlatformException {
      // Selection can still fall back to the platform notification sound.
    }
  }

  static Future<String?> pickSystemAlarmSound() async {
    try {
      return await _channel.invokeMethod<String>('pickSystemAlarmSound');
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  static Future<Map<String, dynamic>?> pickUserAdhanAudio() async {
    try {
      final res = await _channel
          .invokeMapMethod<String, dynamic>('pickUserAdhanAudio');
      return res;
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  static Future<Map<String, dynamic>?> getUserAdhanAudioInfo() async {
    try {
      final res = await _channel
          .invokeMapMethod<String, dynamic>('getUserAdhanAudioInfo');
      return res;
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  static Future<bool> setAdhanVoice(String voice) async {
    try {
      await _channel.invokeMethod<void>('setAdhanVoice', {'voice': voice});
      return true;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  static Future<String?> getAdhanVoice() async {
    try {
      return await _channel.invokeMethod<String>('getAdhanVoice');
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  static Future<void> clearUserAdhanAudio() async {
    try {
      await _channel.invokeMethod<void>('clearUserAdhanAudio');
    } on MissingPluginException {
      // Non-Android platform.
    } on PlatformException {
      // Keep Flutter fallback.
    }
  }

  static Future<bool> triggerAdhanTest({String? title, String? body, String? language}) async {
    try {
      await _channel.invokeMethod<void>('testAdhanPlayback', {
        if (title != null) 'title': title,
        if (body != null) 'body': body,
        if (language != null) 'language': language,
      });
      return true;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}
