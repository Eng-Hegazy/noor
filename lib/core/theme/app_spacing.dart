import 'package:flutter/material.dart';

/// Centralized layout metrics and spacing tokens for NOOR.
///
/// Follows a strict 4pt/8pt grid system to preserve visual rhythm
/// and dignified whitespace across all screen densities.
class AppSpacing {
  AppSpacing._();

  static const double xxs = 2.0;
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double base = 16.0;
  static const double lg = 20.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;
  static const double hero = 48.0;

  // Screen padding
  static const EdgeInsets screenPadding = EdgeInsets.symmetric(
    horizontal: base,
    vertical: md,
  );

  static const EdgeInsetsDirectional screenPaddingDirectional = EdgeInsetsDirectional.only(
    start: base,
    end: base,
    top: md,
    bottom: xl,
  );

  // Card padding
  static const EdgeInsets cardPadding = EdgeInsets.all(base);
  static const EdgeInsets cardPaddingDense = EdgeInsets.all(md);

  // Border radiuses
  static const double radiusSm = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;
  static const double radiusXl = 24.0;
  static const double radiusPill = 999.0;
}
