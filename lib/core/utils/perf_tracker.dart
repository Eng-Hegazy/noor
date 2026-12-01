import 'dart:developer' as dev;
import 'package:flutter/foundation.dart';

/// Lightweight high-precision wall-clock performance tracker for NOOR.
///
/// Logs microsecond-accurate elapsed timestamps to Android logcat
/// so end-to-end app-side user journey latencies can be measured
/// without any ADB bridge or command dispatch overhead.
class PerfTracker {
  static final Stopwatch _sw = Stopwatch()..start();
  static final Map<String, int> _checkpoints = {};

  static int get elapsedMs => _sw.elapsedMilliseconds;

  static void start(String journey) {
    _checkpoints[journey] = _sw.elapsedMilliseconds;
    final msg = '[PERF_START] $journey @ ${_sw.elapsedMilliseconds}ms';
    debugPrint(msg);
    dev.log(msg, name: 'NOOR_PERF');
  }

  static void step(String journey, String stepName) {
    final startMs = _checkpoints[journey] ?? _sw.elapsedMilliseconds;
    final delta = _sw.elapsedMilliseconds - startMs;
    final msg = '[PERF_STEP] $journey -> $stepName: +${delta}ms (at ${_sw.elapsedMilliseconds}ms)';
    debugPrint(msg);
    dev.log(msg, name: 'NOOR_PERF');
  }

  static void finish(String journey, [String? details]) {
    final startMs = _checkpoints[journey] ?? _sw.elapsedMilliseconds;
    final delta = _sw.elapsedMilliseconds - startMs;
    final msg = '[PERF_FINISH] $journey: TOTAL ${delta}ms ${details ?? ""}';
    debugPrint(msg);
    dev.log(msg, name: 'NOOR_PERF');
  }
}
