import 'package:shared_preferences/shared_preferences.dart';

/// Manages persistence of onboarding completion state across app lifecycles.
/// Designed for deterministic, synchronous route evaluation without router race conditions.
class OnboardingPreferences {
  static const String keyOnboardingCompleted = 'onboarding_completed';
  static bool _isCompleted = false;

  /// Synchronously returns whether onboarding has been completed.
  static bool get isCompleted => _isCompleted;

  /// Pre-warms the preference from SharedPreferences at application startup.
  /// Safely falls back to false if preferences are missing, unreadable, or reset.
  static Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _isCompleted = prefs.getBool(keyOnboardingCompleted) ?? false;
    } catch (_) {
      _isCompleted = false;
    }
  }

  /// Sets the onboarding completion flag in memory and persists to SharedPreferences.
  static Future<void> setOnboardingCompleted(bool value) async {
    _isCompleted = value;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(keyOnboardingCompleted, value);
    } catch (_) {}
  }

  /// Explicitly sets the state for testing purposes.
  static void setForTesting(bool value) {
    _isCompleted = value;
  }
}
