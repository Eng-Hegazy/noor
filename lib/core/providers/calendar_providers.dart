import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String kCrescentAdjustmentKey = 'hijri_crescent_adjustment_days';

class CrescentAdjustmentNotifier extends StateNotifier<int> {
  CrescentAdjustmentNotifier() : super(0) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getInt(kCrescentAdjustmentKey) ?? 0;
  }

  Future<void> setAdjustment(int days) async {
    final clamped = days.clamp(-2, 2);
    state = clamped;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(kCrescentAdjustmentKey, clamped);
  }
}

final crescentAdjustmentProvider =
    StateNotifierProvider<CrescentAdjustmentNotifier, int>((ref) {
  return CrescentAdjustmentNotifier();
});
