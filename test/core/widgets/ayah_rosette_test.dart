import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/widgets/ayah_rosette.dart';

void main() {
  group('AyahRosette', () {
    test('toArabicDigits converts Western numerals to Eastern Arabic numerals', () {
      expect(AyahRosette.toArabicDigits(1), '١');
      expect(AyahRosette.toArabicDigits(7), '٧');
      expect(AyahRosette.toArabicDigits(114), '١١٤');
      expect(AyahRosette.toArabicDigits(255), '٢٥٥');
    });

    testWidgets('renders without throwing and displays numeral with default rosette style', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: AyahRosette(ayahNumber: 255),
            ),
          ),
        ),
      );

      expect(find.byType(AyahRosette), findsOneWidget);
      expect(find.text('٢٥٥'), findsOneWidget);
      final widget = tester.widget<AyahRosette>(find.byType(AyahRosette));
      expect(widget.style, AyahRosetteStyle.rosette);
    });

    testWidgets('renders circular medallion style cleanly with correct Arabic numeral', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: AyahRosette(
                ayahNumber: 7,
                style: AyahRosetteStyle.circular,
                size: 28,
                color: Colors.amber,
              ),
            ),
          ),
        ),
      );

      expect(find.byType(AyahRosette), findsOneWidget);
      expect(find.text('٧'), findsOneWidget);
      final widget = tester.widget<AyahRosette>(find.byType(AyahRosette));
      expect(widget.style, AyahRosetteStyle.circular);
      expect(widget.size, 28);
      expect(widget.color, Colors.amber);
    });
  });
}
