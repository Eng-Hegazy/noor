import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';

import 'geomagnetic_service.dart';

/// Clean orientation packet delivered by the hardware-fused sensor engine.
class QiblaOrientationData {
  const QiblaOrientationData({
    required this.magneticHeading,
    required this.trueHeading,
    required this.smoothedTrueHeading,
    required this.relativeQiblaAngle,
    required this.pitch,
    required this.roll,
    required this.accuracy,
    required this.sensorType,
  });

  /// Raw or normalized azimuth relative to Geomagnetic North in degrees [0, 360).
  final double magneticHeading;

  /// True Heading relative to True Geodetic North in degrees [0, 360).
  /// Computed as: (magneticHeading + declination + 360) % 360.
  final double trueHeading;

  /// Jitter-free, vector-smoothed True Heading in degrees [0, 360).
  final double smoothedTrueHeading;

  /// Signed relative needle deflection angle in degrees [-180, +180].
  /// 0° means the top of the phone points directly toward the Holy Kaaba.
  /// Positive (+) means Kaaba is to the right (clockwise).
  /// Negative (-) means Kaaba is to the left (counter-clockwise).
  final double relativeQiblaAngle;

  /// Device tilt forward/backward in degrees [-90, +90].
  final double pitch;

  /// Device tilt sideways in degrees [-180, +180].
  final double roll;

  /// Sensor calibration accuracy status:
  /// 0 = Unreliable (calibration needed)
  /// 1 = Low
  /// 2 = Medium
  /// 3 = High
  final int accuracy;

  /// Underlying Android sensor used (ROTATION_VECTOR or ACCEL_MAG fallback).
  final String sensorType;

  /// Whether the phone is held too steep for reliable 2D compass projection.
  bool get isTiltedTooSteep => pitch.abs() > 70.0 || roll.abs() > 70.0;

  /// Whether sensor accuracy is sufficient for precise Qibla alignment.
  bool get isCalibrationNeeded => accuracy <= 1;
}

/// Unit-vector circular smoother that completely eliminates:
/// 1. 0° / 360° discontinuity wrap bugs
/// 2. Cold-start lag (starts immediately at current angle rather than 0°)
/// 3. Over-smoothing during fast device rotations (adaptive velocity alpha)
class CircularVectorSmoother {
  CircularVectorSmoother({this.baseAlpha = 0.22});

  final double baseAlpha;
  double? _sx;
  double? _sy;
  double? _lastAngle;

  void reset() {
    _sx = null;
    _sy = null;
    _lastAngle = null;
  }

  double update(double angleDeg) {
    final rad = angleDeg * (math.pi / 180.0);
    final vx = math.cos(rad);
    final vy = math.sin(rad);

    if (_sx == null || _sy == null) {
      _sx = vx;
      _sy = vy;
      _lastAngle = angleDeg;
      return (angleDeg + 360.0) % 360.0;
    }

    // Adaptive alpha: If device is turning rapidly, increase alpha to eliminate lag.
    // If turning slowly or held still, use baseAlpha for rock-solid stability.
    final delta = (((angleDeg - _lastAngle! + 180.0) % 360.0) - 180.0).abs();
    final effectiveAlpha = (delta > 15.0) ? 0.65 : ((delta > 6.0) ? 0.40 : baseAlpha);

    _sx = (1.0 - effectiveAlpha) * _sx! + effectiveAlpha * vx;
    _sy = (1.0 - effectiveAlpha) * _sy! + effectiveAlpha * vy;
    _lastAngle = angleDeg;

    final smoothedRad = math.atan2(_sy!, _sx!);
    return (smoothedRad * (180.0 / math.pi) + 360.0) % 360.0;
  }
}

/// Service providing a reliable, tilt-compensated stream of Qibla orientation.
class QiblaSensorService {
  static const EventChannel _nativeChannel = EventChannel('org.noor.noor/qibla_compass');

  /// Creates an orientation stream for the given geographic coordinates.
  static Stream<QiblaOrientationData> streamOrientation({
    required double latitude,
    required double longitude,
  }) {
    final smoother = CircularVectorSmoother(baseAlpha: 0.22);
    final declination = GeomagneticService.getDeclination(latitude, longitude);
    final trueBearing = GeomagneticService.calculateTrueQiblaBearing(latitude, longitude);

    Stream<dynamic>? rawStream;
    bool isNative = false;

    // Prefer native Android event channel on Android platform
    if (!kIsWeb && Platform.isAndroid) {
      try {
        rawStream = _nativeChannel.receiveBroadcastStream();
        isNative = true;
      } catch (_) {
        rawStream = null;
      }
    }

    // Fallback to flutter_compass if native channel fails or on other platforms
    if (rawStream == null) {
      final fallbackEvents = FlutterCompass.events;
      if (fallbackEvents != null) {
        rawStream = fallbackEvents;
        isNative = false;
      }
    }

    if (rawStream == null) {
      return const Stream.empty();
    }

    return rawStream.map<QiblaOrientationData>((dynamic event) {
      double rawMagHeading;
      double pitch = 0.0;
      double roll = 0.0;
      int accuracy = 3; // Default to high
      String sensorType = 'FALLBACK';

      if (isNative && event is Map) {
        final headingNum = event['heading'] as num?;
        rawMagHeading = headingNum?.toDouble() ?? 0.0;
        pitch = (event['pitch'] as num?)?.toDouble() ?? 0.0;
        roll = (event['roll'] as num?)?.toDouble() ?? 0.0;
        accuracy = (event['accuracy'] as num?)?.toInt() ?? 3;
        sensorType = (event['sensorType'] as String?) ?? 'ROTATION_VECTOR';
      } else if (event is CompassEvent) {
        // flutter_compass range normalization
        rawMagHeading = ((event.heading ?? 0.0) + 360.0) % 360.0;
        final acc = event.accuracy;
        if (acc != null) {
          accuracy = acc > 35 ? 1 : (acc > 20 ? 2 : 3);
        }
        sensorType = 'FLUTTER_COMPASS';
      } else {
        rawMagHeading = 0.0;
      }

      // Convert Geomagnetic Heading to True Geodetic Heading
      final trueHeading = (rawMagHeading + declination + 360.0) % 360.0;

      // Filter True Heading with zero-boundary vector smoother
      final smoothedTrueHeading = smoother.update(trueHeading);

      // Signed relative angle to Kaaba [-180, +180]
      final relativeQiblaAngle = (((trueBearing - smoothedTrueHeading + 180.0) % 360.0) - 180.0);

      return QiblaOrientationData(
        magneticHeading: rawMagHeading,
        trueHeading: trueHeading,
        smoothedTrueHeading: smoothedTrueHeading,
        relativeQiblaAngle: relativeQiblaAngle,
        pitch: pitch,
        roll: roll,
        accuracy: accuracy,
        sensorType: sensorType,
      );
    });
  }
}
