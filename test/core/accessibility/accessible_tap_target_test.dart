import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/accessibility/accessible_tap_target.dart';

void main() {
  group('AccessibleTapTarget', () {
    testWidgets('enforces at least 48x48dp minimum physical hitbox', (tester) async {
      bool tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: AccessibleTapTarget(
                onTap: () => tapped = true,
                child: const SizedBox(width: 16, height: 16),
              ),
            ),
          ),
        ),
      );

      final renderBox = tester.renderObject<RenderBox>(find.byType(AccessibleTapTarget));
      expect(renderBox.size.width, greaterThanOrEqualTo(48.0));
      expect(renderBox.size.height, greaterThanOrEqualTo(48.0));

      await tester.tap(find.byType(AccessibleTapTarget));
      expect(tapped, isTrue);
    });

    testWidgets('exposes semantic label and button role', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: AccessibleTapTarget(
                semanticLabel: 'Settings',
                semanticHint: 'Opens application settings',
                onTap: () {},
                child: const Icon(Icons.settings),
              ),
            ),
          ),
        ),
      );

      final semantics = tester.getSemantics(find.byType(AccessibleTapTarget));
      expect(semantics.label, 'Settings');
      expect(semantics.hint, 'Opens application settings');
      expect(semantics.flagsCollection.isButton, isTrue);
    });
  });
}
