import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/theme/app_colors.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/core/theme/app_typography.dart';

void main() {
  group('AppTheme & Design System Tokens', () {
    test('Light theme satisfies Parchment & Pine foundation values', () {
      final theme = AppTheme.light();
      expect(theme.brightness, Brightness.light);
      expect(theme.scaffoldBackgroundColor, AppColors.lightBackground);
      expect(theme.colorScheme.primary, AppColors.tealPrimary);
      expect(theme.colorScheme.secondary, AppColors.gold);
      expect(theme.cardTheme.elevation, 0.0);
    });

    test('Dark theme satisfies Obsidian Night foundation values', () {
      final theme = AppTheme.dark();
      expect(theme.brightness, Brightness.dark);
      expect(theme.scaffoldBackgroundColor, AppColors.darkBackground);
      expect(theme.colorScheme.primary, AppColors.tealPrimaryDark);
      expect(theme.cardTheme.elevation, 0.0);
    });

    testWidgets('AppTypography styles build without error', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Builder(
            builder: (context) {
              final quranStyle = AppTypography.quranVerse(context);
              expect(quranStyle.height, greaterThanOrEqualTo(1.8));
              expect(quranStyle.color, isNotNull);

              final markerStyle = AppTypography.quranPageMarker(context);
              expect(markerStyle.color, isNotNull);

              final transStyle = AppTypography.translation(context);
              expect(transStyle.color, isNotNull);

              return const SizedBox();
            },
          ),
        ),
      );
    });
  });
}
