import 'dart:async';
import 'dart:developer' as developer;
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../services/qibla/geomagnetic_service.dart';
import '../../../../services/qibla/qibla_sensor_service.dart';

/// Accurate, tilt-compensated, dignified Qibla compass widget.
///
/// Features:
/// 1. True North geodetic bearing calculation to the Kaaba via great-circle trigonometry.
/// 2. Geomagnetic declination correction based on NOAA WMM2025.
/// 3. Native hardware-fused orientation with NO 45° pitch 180-degree flip bugs.
/// 4. Unit-vector circular smoothing eliminating 0°/360° discontinuities and cold-start lag.
/// 5. Proximity handling for Makkah / Al-Masjid Al-Haram.
/// 6. Upright counter-rotated Kaaba badge preventing inverted text.
/// 7. Dynamic calibration & tilt guidance prompts.
class QiblaCompass extends StatefulWidget {
  const QiblaCompass({
    required this.latitude,
    required this.longitude,
    this.locationAccuracyMeters,
    this.locationTimestamp,
    this.showDiagnostic = true,
    super.key,
  });

  final double latitude;
  final double longitude;
  final double? locationAccuracyMeters;
  final DateTime? locationTimestamp;
  final bool showDiagnostic;

  @override
  State<QiblaCompass> createState() => _QiblaCompassState();
}

class _QiblaCompassState extends State<QiblaCompass> {
  QiblaOrientationData? _orientationData;
  bool _sensorAvailable = true;
  bool _hasHapticFired = false;
  StreamSubscription<QiblaOrientationData>? _subscription;

  @override
  void initState() {
    super.initState();
    _initCompass();
  }

  @override
  void didUpdateWidget(covariant QiblaCompass oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.latitude != widget.latitude || oldWidget.longitude != widget.longitude) {
      _initCompass();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  void _initCompass() {
    _subscription?.cancel();

    final stream = QiblaSensorService.streamOrientation(
      latitude: widget.latitude,
      longitude: widget.longitude,
    );

    _subscription = stream.listen(
      (data) {
        if (!mounted) return;

        final isAligned = data.relativeQiblaAngle.abs() <= 2.5;
        if (isAligned && !_hasHapticFired) {
          HapticFeedback.mediumImpact();
          _hasHapticFired = true;
        } else if (!isAligned) {
          _hasHapticFired = false;
        }

        if (_orientationData == null ||
            (data.smoothedTrueHeading -
                    (_orientationData?.smoothedTrueHeading ?? 0))
                .abs() >
                2.0) {
          final trueBearing = GeomagneticService.calculateTrueQiblaBearing(
            widget.latitude,
            widget.longitude,
          );
          final declination = GeomagneticService.getDeclination(
            widget.latitude,
            widget.longitude,
          );
          developer.log(
            'Lat=${widget.latitude.toStringAsFixed(4)}, Lng=${widget.longitude.toStringAsFixed(4)}, '
            'Bearing=${trueBearing.toStringAsFixed(1)}°, RawMag=${data.magneticHeading.toStringAsFixed(1)}°, '
            'Declination=${declination >= 0 ? "+" : ""}${declination.toStringAsFixed(1)}°, '
            'TrueHead=${data.trueHeading.toStringAsFixed(1)}°, Smoothed=${data.smoothedTrueHeading.toStringAsFixed(1)}°, '
            'RelAngle=${data.relativeQiblaAngle.toStringAsFixed(1)}°, Pitch=${data.pitch.toStringAsFixed(1)}°, '
            'Sensor=${data.sensorType}, Acc=${data.accuracy}',
            name: 'NOOR_QIBLA_DIAGNOSTIC',
          );
        }

        setState(() {
          _orientationData = data;
          _sensorAvailable = true;
        });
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

    final orientation = _orientationData;
    final smoothedHeading = orientation?.smoothedTrueHeading ?? 0.0;
    final relativeAngle = orientation?.relativeQiblaAngle ?? (((trueBearing - smoothedHeading + 180) % 360) - 180);
    final isAligned = _sensorAvailable && orientation != null && relativeAngle.abs() <= 2.5;
    final relativeNeedleRad = relativeAngle * (math.pi / 180.0);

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
                    angle: -smoothedHeading * (math.pi / 180.0),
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

                  // Device Forward Axis Reference Notch (Phone Top = 0°)
                  Positioned(
                    top: 2,
                    child: Icon(
                      Icons.arrow_drop_down,
                      size: 22,
                      color: isAligned ? AppColors.gold : (isDark ? Colors.white70 : AppColors.tealPrimary),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Tilt warning banner if device is tilted too steep (> 70°)
          if (orientation != null && orientation.isTiltedTooSteep)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: AppCard(
                backgroundColor: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
                child: Row(
                  children: [
                    const Icon(Icons.screen_rotation, color: AppColors.gold, size: 20),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        isArabic
                            ? 'يرجى إمساك الهاتف أفقياً (موازياً للأرض) للحصول على أعلى دقة استقرار.'
                            : 'Hold your phone horizontally flat for optimal compass accuracy.',
                        style: AppTypography.caption(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Sensor calibration prompt if accuracy is low/unreliable
          if (orientation != null && orientation.isCalibrationNeeded)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: AppCard(
                backgroundColor: isDark ? const Color(0xFF2D2305) : const Color(0xFFFFF8E1),
                borderColor: AppColors.gold,
                child: Row(
                  children: [
                    const Icon(Icons.sync_problem, color: AppColors.gold, size: 26),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isArabic
                                ? 'معايرة البوصلة مطلوبة (الدقة: ${_accuracyLabelArabic(orientation.accuracy)})'
                                : 'Compass Calibration Needed (Accuracy: ${_accuracyLabelEnglish(orientation.accuracy)})',
                            style: AppTypography.titleMedium(context).copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: isDark ? AppColors.gold : const Color(0xFFB78103),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            isArabic
                                ? 'حرك هاتفك في الهواء على شكل رقم 8 لإزالة التداخل المغناطيسي ومعايرة الحساس.'
                                : 'Move phone in a figure-8 motion in the air to eliminate magnetic interference.',
                            style: AppTypography.caption(context),
                          ),
                        ],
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

          // Visible Diagnostic Mode Panel (Phase 4 Deliverable)
          if (widget.showDiagnostic)
            _DiagnosticPanel(
              latitude: widget.latitude,
              longitude: widget.longitude,
              locationAccuracyMeters: widget.locationAccuracyMeters,
              locationTimestamp: widget.locationTimestamp,
              trueBearing: trueBearing,
              declination: declination,
              orientation: orientation,
              relativeAngle: relativeAngle,
              relativeNeedleRad: relativeNeedleRad,
              isDark: isDark,
            ),
        ],
      ),
    );
  }

  static String _accuracyLabelArabic(int accuracy) {
    switch (accuracy) {
      case 0:
        return 'غير موثوقة';
      case 1:
        return 'منخفضة';
      case 2:
        return 'متوسطة';
      case 3:
        return 'عالية';
      default:
        return 'غير معروفة';
    }
  }

  static String _accuracyLabelEnglish(int accuracy) {
    switch (accuracy) {
      case 0:
        return 'Unreliable';
      case 1:
        return 'Low';
      case 2:
        return 'Medium';
      case 3:
        return 'High';
      default:
        return 'Unknown';
    }
  }
}

/// Visible Diagnostic Panel displaying the 10 live pipeline parameters
/// and the 2D visual vectors diagram.
class _DiagnosticPanel extends StatelessWidget {
  const _DiagnosticPanel({
    required this.latitude,
    required this.longitude,
    required this.locationAccuracyMeters,
    required this.locationTimestamp,
    required this.trueBearing,
    required this.declination,
    required this.orientation,
    required this.relativeAngle,
    required this.relativeNeedleRad,
    required this.isDark,
  });

  final double latitude;
  final double longitude;
  final double? locationAccuracyMeters;
  final DateTime? locationTimestamp;
  final double trueBearing;
  final double declination;
  final QiblaOrientationData? orientation;
  final double relativeAngle;
  final double relativeNeedleRad;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final statusColor = (orientation?.accuracy ?? 0) >= 2 ? Colors.green : Colors.amber;

    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.lg),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF161B22) : const Color(0xFFF6F8FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF30363D) : const Color(0xFFD0D7DE),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: statusColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'DIAGNOSTIC MODE — QIBLA PIPELINE',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          const Divider(height: 1),
          const SizedBox(height: AppSpacing.sm),

          // 2D Diagnostic Vector Diagram
          Center(
            child: CustomPaint(
              size: const Size(220, 220),
              painter: _DiagnosticVectorsPainter(
                trueHeading: orientation?.smoothedTrueHeading ?? 0.0,
                trueBearing: trueBearing,
                relativeAngle: relativeAngle,
                relativeNeedleRad: relativeNeedleRad,
                isDark: isDark,
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1),
          const SizedBox(height: AppSpacing.sm),

          // 10 Key Telemetry Parameters
          _buildParamRow('1. Latitude & Longitude', '${latitude.toStringAsFixed(6)}°, ${longitude.toStringAsFixed(6)}°'),
          _buildParamRow(
            '2. Location Accuracy',
            locationAccuracyMeters != null
                ? '±${locationAccuracyMeters!.toStringAsFixed(1)} m ${locationTimestamp != null ? "(${locationTimestamp!.toLocal().toIso8601String().substring(11, 19)})" : ""}'
                : 'Manual / City DB Fix',
          ),
          _buildParamRow('3. Qibla Bearing (True)', '${trueBearing.toStringAsFixed(2)}° (Geodetic True North)'),
          _buildParamRow('4. Raw Sensor Azimuth', '${orientation?.magneticHeading.toStringAsFixed(2) ?? "---"}° (Geomagnetic North)'),
          _buildParamRow('5. Magnetic Declination', '${declination >= 0 ? "+" : ""}${declination.toStringAsFixed(2)}° (NOAA WMM2025)'),
          _buildParamRow('6. True Heading', '${orientation?.trueHeading.toStringAsFixed(2) ?? "---"}° (Smoothed: ${orientation?.smoothedTrueHeading.toStringAsFixed(2) ?? "---"}°)'),
          _buildParamRow('7. Relative Qibla Angle', '${relativeAngle >= 0 ? "+" : ""}${relativeAngle.toStringAsFixed(2)}° (Deflection from phone top)'),
          _buildParamRow('8. Arrow Rotation Angle', '${(relativeNeedleRad * 180.0 / math.pi).toStringAsFixed(2)}° (${relativeNeedleRad.toStringAsFixed(3)} rad)'),
          _buildParamRow('9. Pitch & Roll Tilt', 'Pitch: ${orientation?.pitch.toStringAsFixed(1) ?? "---"}°, Roll: ${orientation?.roll.toStringAsFixed(1) ?? "---"}°'),
          _buildParamRow(
            '10. Sensor Status & Type',
            'Acc: ${orientation?.accuracy ?? 0} (${_accuracyText(orientation?.accuracy)}) [${orientation?.sensorType ?? "N/A"}]',
          ),
        ],
      ),
    );
  }

  Widget _buildParamRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 11,
                color: isDark ? Colors.grey[400] : Colors.grey[700],
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 5,
            child: Text(
              value,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 11,
                color: isDark ? Colors.white : Colors.black87,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _accuracyText(int? accuracy) {
    switch (accuracy) {
      case 0:
        return 'UNRELIABLE (Figure-8 Cal Needed)';
      case 1:
        return 'LOW';
      case 2:
        return 'MEDIUM';
      case 3:
        return 'HIGH';
      default:
        return 'UNKNOWN';
    }
  }
}

/// 2D Canvas Painter that renders the 4-vector visual diagram:
/// - Cyan: Device forward direction (top of phone)
/// - Red: True North (N), with East (E), South (S), West (W)
/// - Gold: True Qibla direction with relative deflection arc
class _DiagnosticVectorsPainter extends CustomPainter {
  const _DiagnosticVectorsPainter({
    required this.trueHeading,
    required this.trueBearing,
    required this.relativeAngle,
    required this.relativeNeedleRad,
    required this.isDark,
  });

  final double trueHeading;
  final double trueBearing;
  final double relativeAngle;
  final double relativeNeedleRad;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const radius = 75.0;

    // 1. Draw outer circle
    final circlePaint = Paint()
      ..color = isDark ? Colors.white24 : Colors.black12
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(center, radius, circlePaint);

    // 2. Draw Forward Vector (Device Top = 0° in phone frame)
    final forwardPaint = Paint()
      ..color = const Color(0xFF00B4D8)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    final forwardTip = Offset(center.dx, center.dy - radius);
    canvas.drawLine(center, forwardTip, forwardPaint);
    _drawArrowHead(canvas, forwardTip, 0, const Color(0xFF00B4D8), size: 8);
    _drawText(
      canvas,
      'FORWARD (0°)',
      Offset(center.dx, center.dy - radius - 12),
      const TextStyle(color: Color(0xFF00B4D8), fontSize: 9, fontWeight: FontWeight.bold),
    );

    // 3. Draw Cardinals (N, E, S, W) rotated by thetaN = -trueHeading
    final thetaN = -trueHeading * (math.pi / 180.0);
    final nTip = Offset(center.dx + radius * math.sin(thetaN), center.dy - radius * math.cos(thetaN));
    final northPaint = Paint()
      ..color = Colors.redAccent
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    canvas.drawLine(center, nTip, northPaint);
    _drawArrowHead(canvas, nTip, thetaN, Colors.redAccent, size: 7);
    _drawText(
      canvas,
      'N',
      Offset(center.dx + (radius + 12) * math.sin(thetaN), center.dy - (radius + 12) * math.cos(thetaN)),
      const TextStyle(color: Colors.redAccent, fontSize: 11, fontWeight: FontWeight.bold),
    );

    // E, S, W markers
    final cardinals = [
      ('E', thetaN + math.pi / 2),
      ('S', thetaN + math.pi),
      ('W', thetaN + 3 * math.pi / 2),
    ];
    for (final c in cardinals) {
      final pos = Offset(
        center.dx + (radius + 10) * math.sin(c.$2),
        center.dy - (radius + 10) * math.cos(c.$2),
      );
      _drawText(
        canvas,
        c.$1,
        pos,
        TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[600], fontSize: 9, fontWeight: FontWeight.w600),
      );
    }

    // 4. Draw Relative Angle Arc
    final arcPaint = Paint()
      ..color = AppColors.gold.withValues(alpha: 0.3)
      ..strokeWidth = 20.0
      ..style = PaintingStyle.stroke;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius * 0.45),
      -math.pi / 2,
      relativeNeedleRad,
      false,
      arcPaint,
    );

    // 5. Draw Qibla Direction Vector
    final qiblaPaint = Paint()
      ..color = AppColors.gold
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;
    final qiblaTip = Offset(
      center.dx + radius * math.sin(relativeNeedleRad),
      center.dy - radius * math.cos(relativeNeedleRad),
    );
    canvas.drawLine(center, qiblaTip, qiblaPaint);
    _drawArrowHead(canvas, qiblaTip, relativeNeedleRad, AppColors.gold, size: 9);

    final qiblaTextPos = Offset(
      center.dx + (radius * 0.7) * math.sin(relativeNeedleRad) + (math.sin(relativeNeedleRad) > 0 ? 24 : -24),
      center.dy - (radius * 0.7) * math.cos(relativeNeedleRad),
    );
    _drawText(
      canvas,
      'QIBLA\n${relativeAngle >= 0 ? "+" : ""}${relativeAngle.toStringAsFixed(1)}°',
      qiblaTextPos,
      const TextStyle(
        color: AppColors.gold,
        fontSize: 9,
        fontWeight: FontWeight.bold,
        height: 1.1,
      ),
    );

    // 6. Center Pivot
    canvas.drawCircle(center, 4, Paint()..color = const Color(0xFF00B4D8));
  }

  void _drawArrowHead(Canvas canvas, Offset tip, double angle, Color color, {double size = 8}) {
    final path = Path();
    final leftAngle = angle + math.pi * 0.82;
    final rightAngle = angle - math.pi * 0.82;
    path.moveTo(tip.dx, tip.dy);
    path.lineTo(tip.dx + size * math.sin(leftAngle), tip.dy - size * math.cos(leftAngle));
    path.lineTo(tip.dx + size * math.sin(rightAngle), tip.dy - size * math.cos(rightAngle));
    path.close();
    canvas.drawPath(path, Paint()..color = color..style = PaintingStyle.fill);
  }

  void _drawText(Canvas canvas, String text, Offset center, TextStyle style) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _DiagnosticVectorsPainter oldDelegate) {
    return oldDelegate.trueHeading != trueHeading ||
        oldDelegate.trueBearing != trueBearing ||
        oldDelegate.relativeAngle != relativeAngle ||
        oldDelegate.relativeNeedleRad != relativeNeedleRad ||
        oldDelegate.isDark != isDark;
  }
}
