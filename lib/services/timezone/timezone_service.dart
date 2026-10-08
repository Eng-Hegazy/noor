import 'package:intl/intl.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// Robust timezone conversion and location management service.
/// Ensures all astronomical calculations (prayer times, fasting countdowns)
/// are mapped to the exact local civil time of the user's location.
class TimezoneService {
  static bool _initialized = false;

  /// Initializes the timezone database if not yet loaded.
  static void ensureInitialized() {
    if (!_initialized) {
      tz.initializeTimeZones();
      _initialized = true;
    }
  }

  /// Resolves an IANA timezone identifier into a [tz.Location].
  /// Falls back to local device timezone if the identifier is unknown or empty.
  static tz.Location getLocation(String? timezoneId) {
    ensureInitialized();
    if (timezoneId == null || timezoneId.isEmpty || timezoneId == 'UTC') {
      try {
        return tz.getLocation('UTC');
      } catch (_) {
        return tz.local;
      }
    }

    try {
      return tz.getLocation(timezoneId);
    } catch (_) {
      return tz.local;
    }
  }

  /// Converts a [DateTime] into a [tz.TZDateTime] for the specified timezone.
  static tz.TZDateTime toLocationTime(DateTime dateTime, String? timezoneId) {
    ensureInitialized();
    final location = getLocation(timezoneId);

    if (dateTime is tz.TZDateTime && dateTime.location == location) {
      return dateTime;
    }

    // Convert instant in time (in UTC) into the target location's wall-clock time
    final utc = dateTime.isUtc ? dateTime : dateTime.toUtc();
    return tz.TZDateTime.from(utc, location);
  }

  /// Returns current wall-clock date and time in the specified timezone.
  static tz.TZDateTime nowInLocation(String? timezoneId) {
    ensureInitialized();
    final location = getLocation(timezoneId);
    return tz.TZDateTime.now(location);
  }

  /// Formats a time in the given timezone using the given locale ('ar' or 'en').
  static String format(DateTime dateTime, String? timezoneId, {String locale = 'ar'}) {
    final localTime = toLocationTime(dateTime, timezoneId);
    final formatter = DateFormat.jm(locale);
    return formatter.format(localTime);
  }
}
