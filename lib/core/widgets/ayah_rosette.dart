import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Static, restrained vector-based Ayah number rosette (الفاصلة النورانية).
///
/// Features an understated 8-pointed geometric rosette outline encasing the
/// Arabic ayah numeral. Strictly non-animated, static, and free from glowing effects.
class AyahRosette extends StatelessWidget {
  const AyahRosette({
    required this.ayahNumber,
    this.size = 28.0,
    this.color,
    super.key,
  });

  final int ayahNumber;
  final double size;
  final Color? color;

  static String toArabicDigits(int number) {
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

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _EightPointStarPainter(color: strokeColor),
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
