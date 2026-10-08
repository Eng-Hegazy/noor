import 'dart:async';
import 'dart:math' as math;
import 'package:adhan_dart/adhan_dart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';

import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';

/// Unhurried, dignified Qibla compass widget.
///
/// Features:
/// 1. Real-time compass heading from device magnetometer
/// 2. Astronomical Qibla direction calculation via [Qibla.qibla]
/// 3. Clear alignment feedback when pointing toward Makkah (within ±3°)
/// 4. Graceful offline fallback when magnetometer sensor is unavailable
class QiblaCompass extends StatefulWidget {
  const QiblaCompass({
    required this.latitude,
    required this.longitude,
    super.key,
  });

  final double latitude;
  final double longitude;

  @override
  State<QiblaCompass> createState() => _QiblaCompassState();
}

class _QiblaCompassState extends State<QiblaCompass> {
  double? _deviceHeading;
  bool _sensorAvailable = true;
  StreamSubscription<CompassEvent>? _subscription;

  @override
  void initState() {
    super.initState();
    _initCompass();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  void _initCompass() {
    final stream = FlutterCompass.events;
    if (stream == null) {
      setState(() => _sensorAvailable = false);
      return;
    }

    _subscription = stream.listen(
      (event) {
        if (!mounted) return;
        if (event.heading == null) {
          setState(() => _sensorAvailable = false);
        } else {
          setState(() {
            _deviceHeading = event.heading;
            _sensorAvailable = true;
          });
        }
      },
      onError: (_) {
        if (mounted) {
          setState(() => _sensorAvailable = false);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final qiblaDirection = Qibla.qibla(Coordinates(widget.latitude, widget.longitude));

    // Difference between heading and Qibla direction
    final heading = _deviceHeading ?? 0.0;
    final diff = ((qiblaDirection - heading + 180) % 360) - 180;
    final isAligned = _sensorAvailable && diff.abs() <= 3.0;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Direction Banner
        Text(
          '${qiblaDirection.toStringAsFixed(1)}°',
          style: AppTypography.headlineLarge(context).copyWith(
            color: isDark ? AppColors.gold : AppColors.tealPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          isAligned
              ? 'Aligned with the Kaaba'
              : 'Qibla Bearing from True North',
          style: AppTypography.bodySmall(context).copyWith(
            color: isAligned ? AppColors.gold : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
            fontWeight: isAligned ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),

        // Compass Dial
        Center(
          child: SizedBox(
            width: 260,
            height: 260,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Outer Ring
                Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isAligned
                          ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                          : (isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder),
                      width: isAligned ? 3 : 2,
                    ),
                    color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                  ),
                ),

                // Rotating dial based on device heading
                Transform.rotate(
                  angle: -heading * (math.pi / 180),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Cardinal points
                      const Positioned(
                        top: 12,
                        child: Text('N', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                      ),
                      const Positioned(
                        bottom: 12,
                        child: Text('S', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      const Positioned(
                        right: 14,
                        child: Text('E', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      const Positioned(
                        left: 14,
                        child: Text('W', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),

                      // Kaaba Pointer Needle
                      Transform.rotate(
                        angle: qiblaDirection * (math.pi / 180),
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 28),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.navigation,
                                  size: 32,
                                  color: isAligned
                                      ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                                      : (isDark ? AppColors.goldMuted : AppColors.gold),
                                ),
                                const SizedBox(height: 2),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Text(
                                    'KAABA',
                                    style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Center Pivot Dot
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: isAligned
                        ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                        : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: AppSpacing.xl),

        // Fallback banner when magnetic sensor is absent
        if (!_sensorAvailable)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: AppCard(
              backgroundColor: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: AppColors.gold),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      l10n.compassUnavailable,
                      style: AppTypography.bodySmall(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
