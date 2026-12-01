import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Visual rendering style for the Ayah number medallion.
enum AyahRosetteStyle {
  /// Understated 8-pointed Islamic geometric rosette outline.
  rosette,

  /// Dignified circular Quran medallion with concentric rings and ornamental rim accents.
  circular,
}

/// Static, restrained vector-based Ayah number rosette (الفاصلة النورانية).
///
/// Features an understated 8-pointed geometric rosette outline or circular medallion encasing the
/// Arabic ayah numeral. Strictly non-animated, static, and free from glowing effects.
class AyahRosette extends StatelessWidget {
  const AyahRosette({
    required this.ayahNumber,
    this.size = 28.0,
    this.color,
    this.style = AyahRosetteStyle.rosette,
    super.key,
  });

  final int ayahNumber;
  final double size;
  final Color? color;
  final AyahRosetteStyle style;

  static final List<String> _arabicDigitsCache = List<String>.generate(301, (i) {
    const arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return i.toString().split('').map((char) {
      final index = int.tryParse(char);
      return index != null ? arabicDigits[index] : char;
    }).join('');
  });

  static String toArabicDigits(int number) {
    if (number >= 0 && number < _arabicDigitsCache.length) {
      return _arabicDigitsCache[number];
    }
    const arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return number.toString().split('').map((char) {
      final index = int.tryParse(char);
      return index != null ? arabicDigits[index] : char;
    }).join('');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final strokeColor = color ?? (isDark ? AppColors.gold : AppColors.goldMuted);

    return RepaintBoundary(
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: Size(size, size),
              painter: style == AyahRosetteStyle.circular
                  ? _CircularMedallionPainter(color: strokeColor)
                  : _EightPointStarPainter(color: strokeColor),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 1.0),
              child: Text(
                toArabicDigits(ayahNumber),
                style: TextStyle(
                  fontSize: size * 0.42,
                  fontWeight: FontWeight.w600,
                  color: strokeColor,
                  height: 1.0,
                ),
                textDirection: TextDirection.ltr,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EightPointStarPainter extends CustomPainter {
  const _EightPointStarPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..isAntiAlias = true;

    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width / 2 - 1.0;
    final innerRadius = outerRadius * 0.78;

    final path = Path();
    const points = 16;
    for (int i = 0; i < points; i++) {
      final radius = (i % 2 == 0) ? outerRadius : innerRadius;
      final angle = (i * math.pi / (points / 2)) - (math.pi / 2);
      final x = center.dx + radius * math.cos(angle);
      final y = center.dy + radius * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _EightPointStarPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _CircularMedallionPainter extends CustomPainter {
  const _CircularMedallionPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width / 2 - 1.0;
    final innerRadius = outerRadius * 0.82;

    // Outer circle
    final outerPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..isAntiAlias = true;
    canvas.drawCircle(center, outerRadius, outerPaint);

    // Inner concentric circle
    final innerPaint = Paint()
      ..color = color.withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..isAntiAlias = true;
    canvas.drawCircle(center, innerRadius, innerPaint);

    // 8 ornamental petal accents on the outer rim
    final accentPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    const points = 8;
    for (int i = 0; i < points; i++) {
      final angle = i * (2 * math.pi / points);
      final dotCenter = Offset(
        center.dx + outerRadius * math.cos(angle),
        center.dy + outerRadius * math.sin(angle),
      );
      canvas.drawCircle(dotCenter, 1.2, accentPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CircularMedallionPainter oldDelegate) =>
      oldDelegate.color != color;
}

