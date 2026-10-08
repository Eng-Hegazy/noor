import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';

import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../services/qibla/geomagnetic_service.dart';

/// Accurate, smoothed, and dignified Qibla compass widget.
///
/// Features:
/// 1. True North geodetic bearing calculation to the Kaaba
/// 2. Geomagnetic declination correction based on NOAA WMM
/// 3. Low-pass filtered sensor smoothing to eliminate jitter
/// 4. Proximity handling for Makkah / Al-Masjid Al-Haram
/// 5. Upright counter-rotated Kaaba badge preventing inverted text
/// 6. Sensor calibration guide when sensor accuracy is low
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
  double _smoothedHeading = 0.0;
  bool _sensorAvailable = true;
  int? _sensorAccuracy;
  bool _hasHapticFired = false;
  StreamSubscription<CompassEvent>? _subscription;

  static const double _smoothingFactor = 0.18; // Low-pass filter weight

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
          final magneticHeading = event.heading!;
          final declination = GeomagneticService.getDeclination(widget.latitude, widget.longitude);
          final trueHeading = (magneticHeading + declination + 360.0) % 360.0;

          // Low-pass circular angle smoothing
          final diff = ((trueHeading - _smoothedHeading + 180) % 360) - 180;
          final newSmoothed = (_smoothedHeading + diff * _smoothingFactor + 360) % 360;

          final trueBearing = GeomagneticService.calculateTrueQiblaBearing(widget.latitude, widget.longitude);
          final angleOffset = (((trueBearing - newSmoothed + 180) % 360) - 180).abs();
          final isAligned = angleOffset <= 2.5;

          if (isAligned && !_hasHapticFired) {
            HapticFeedback.mediumImpact();
            _hasHapticFired = true;
          } else if (!isAligned) {
            _hasHapticFired = false;
          }

          setState(() {
            _smoothedHeading = newSmoothed;
            _sensorAccuracy = event.accuracy?.round();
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
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Check proximity to Makkah (within 1km of Kaaba)
    final isAtHaram = GeomagneticService.isAtHaram(widget.latitude, widget.longitude);
    if (isAtHaram) {
      return Center(
        child: Padding(
          padding: AppSpacing.screenPadding,
          child: AppCard(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.mosque, size: 48, color: AppColors.gold),
                const SizedBox(height: AppSpacing.md),
                Text(
                  isArabic ? 'أنت في رحاب المسجد الحرام' : 'You are at the Sacred Mosque',
                  style: AppTypography.cardTitle(context).copyWith(
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  isArabic
                      ? 'استقبل الكعبة المشرفة مباشرة؛ فصلاتك صحيحة إلى أي جهة منها.'
                      : 'Face the Holy Kaaba directly. Prayer is valid facing it in any direction.',
                  style: AppTypography.bodySmall(context),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    final trueBearing = GeomagneticService.calculateTrueQiblaBearing(widget.latitude, widget.longitude);
    final declination = GeomagneticService.getDeclination(widget.latitude, widget.longitude);
    final distanceKm = GeomagneticService.distanceToKaabaKm(widget.latitude, widget.longitude);

    // Angular difference between smoothed true heading and true Qibla bearing
    final diff = ((trueBearing - _smoothedHeading + 180) % 360) - 180;
    final isAligned = _sensorAvailable && diff.abs() <= 2.5;

    final relativeNeedleRad = diff * (math.pi / 180.0);

    return SingleChildScrollView(
      padding: AppSpacing.screenPadding,
      child: Column(
        children: [
          // Direction Header & Angle Banner
          Text(
            '${trueBearing.toStringAsFixed(1)}°',
            style: AppTypography.headlineLarge(context).copyWith(
              color: isAligned ? AppColors.gold : (isDark ? AppColors.gold : AppColors.tealPrimary),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            isAligned
                ? (isArabic ? 'أنت باتجاه القبلة تماماً' : 'Aligned with the Kaaba')
                : (isArabic
                    ? 'اتجاه القبلة من الشمال الحقيقي'
                    : 'Qibla Bearing from True North'),
            style: AppTypography.bodySmall(context).copyWith(
              color: isAligned
                  ? AppColors.gold
                  : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
              fontWeight: isAligned ? FontWeight.bold : FontWeight.w500,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            isArabic
                ? 'المسافة إلى مكة: ${distanceKm.toStringAsFixed(0)} كم • تصحيح المغناطيسية: ${declination >= 0 ? '+' : ''}${declination.toStringAsFixed(1)}°'
                : 'Distance to Makkah: ${distanceKm.toStringAsFixed(0)} km • Declination: ${declination >= 0 ? '+' : ''}${declination.toStringAsFixed(1)}°',
            style: AppTypography.caption(context).copyWith(
              fontSize: 11,
              color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Compass Dial
          Center(
            child: SizedBox(
              width: 270,
              height: 270,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Outer Dial Ring with dynamic glow on alignment
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: 270,
                    height: 270,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isAligned
                            ? AppColors.gold
                            : (isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder),
                        width: isAligned ? 3.5 : 2.0,
                      ),
                      boxShadow: isAligned
                          ? [
                              BoxShadow(
                                color: AppColors.gold.withValues(alpha: 0.3),
                                blurRadius: 18,
                                spreadRadius: 3,
                              ),
                            ]
                          : null,
                      color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                    ),
                  ),

                  // Rotating Compass Dial (Cardinals rotate so North aligns to True North)
                  Transform.rotate(
                    angle: -_smoothedHeading * (math.pi / 180.0),
                    child: const Stack(
                      alignment: Alignment.center,
                      children: [
                        // Cardinal Points
                        Positioned(
                          top: 10,
                          child: Text(
                            'N',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Colors.redAccent,
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 10,
                          child: Text(
                            'S',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                        Positioned(
                          right: 12,
                          child: Text(
                            'E',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                        Positioned(
                          left: 12,
                          child: Text(
                            'W',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Qibla Pointer Needle & Upright Kaaba Badge
                  Transform.rotate(
                    angle: relativeNeedleRad,
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Needle pointer
                            Icon(
                              Icons.navigation,
                              size: 36,
                              color: isAligned ? AppColors.gold : AppColors.goldMuted,
                            ),
                            const SizedBox(height: 4),
                            // Kaaba Badge: Counter-rotated to ALWAYS stay visually upright
                            Transform.rotate(
                              angle: -relativeNeedleRad,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: isAligned
                                      ? AppColors.gold
                                      : (isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: isAligned ? AppColors.gold : AppColors.darkCardBorder,
                                    width: 1,
                                  ),
                                ),
                                child: Text(
                                  isArabic ? 'الكعبة' : 'KAABA',
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                    color: isAligned
                                        ? Colors.black
                                        : (isDark ? Colors.white : AppColors.tealPrimary),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Center Pivot Dot
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: isAligned ? AppColors.gold : AppColors.tealPrimary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Low sensor accuracy calibration prompt
          if (_sensorAccuracy != null && _sensorAccuracy! < 2)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: AppCard(
                backgroundColor: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
                child: Row(
                  children: [
                    const Icon(Icons.sync_problem, color: AppColors.gold, size: 20),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        isArabic
                            ? 'دقة الحساس منخفضة: حرك هاتفك على شكل رقم 8 في الهواء لمعايرة البوصلة.'
                            : 'Compass accuracy low: move your phone in a figure-8 motion to calibrate.',
                        style: AppTypography.caption(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Fallback notice when magnetic sensor is absent
          if (!_sensorAvailable)
            AppCard(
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
        ],
      ),
    );
  }
}
