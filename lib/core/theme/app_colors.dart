import 'package:flutter/material.dart';

/// NOOR's refined "Parchment & Pine" brand palette.
///
/// Designed to feel calm, spiritual, premium, and focused.
/// Replaces commercial neon green with Deep Pine Teal, paired with
/// Warm Ivory (reducing screen glare) and deep Obsidian (for OLED night reading).
/// Antique Gold is used with strict restraint as an accent for sacred highlights.
class AppColors {
  AppColors._();

  // Primary brand colors (Fresh UI redesign)
  static const Color navyPrimary = Color(0xFF17243B); // Ink / Deep Navy
  static const Color indigoPrimary = Color(0xFF475CF5); // Interactive Indigo
  static const Color indigoSubtle = Color(0xFFE9EDFF);
  static const Color gold = Color(0xFFF4B646); // Brand Gold
  static const Color goldSubtle = Color(0xFFFFF4DC);
  static const Color goldMuted = Color(0xFFB58F3E);
  static const Color mintPrimary = Color(0xFF159B7B); // Accessible Mint
  static const Color mintAccent = Color(0xFF91E6CD); // Bright Mint
  static const Color mintSubtle = Color(0xFFE4F5EF);
  static const Color lavenderSubtle = Color(0xFFF0EAFF);

  // Backward compatibility aliases
  static const Color tealPrimary = indigoPrimary;
  static const Color tealPrimaryDark = Color(0xFF6E81FF);
  static const Color tealDeep = navyPrimary;

  // Light theme: Fresh Warm White & Clean Paper
  static const Color lightBackground = Color(0xFFF8F9FC); // Warm white
  static const Color lightSurface = Color(0xFFFFFFFF); // Clean paper
  static const Color lightSurfaceSubtle = Color(0xFFF0F3F9);
  static const Color lightOnBackground = Color(0xFF17243B);
  static const Color lightTextPrimary = Color(0xFF17243B); // Ink (13.8:1 AAA)
  static const Color lightTextSecondary = Color(0xFF55657E); // High-contrast Muted (6.2:1 AAA)
  static const Color lightTextTertiary = Color(0xFF6B7C96); // Legible Tertiary (4.5:1 AA)
  static const Color lightDivider = Color(0xFFE2E7F0); // Visible subtle line
  static const Color lightCardBorder = Color(0xFFE2E7F0);

  // Dark theme: Deep Midnight Ink
  static const Color darkBackground = Color(0xFF0F1626); // Deep midnight
  static const Color darkSurface = Color(0xFF17243B); // Navy card surface
  static const Color darkSurfaceSubtle = Color(0xFF1E2D47);
  static const Color darkOnBackground = Color(0xFFF8F9FC);
  static const Color darkTextPrimary = Color(0xFFF8F9FC); // Warm White (14.5:1 AAA)
  static const Color darkTextSecondary = Color(0xFFA6B5CC); // Soft slate (high legibility)
  static const Color darkTextTertiary = Color(0xFF8294AC);
  static const Color darkDivider = Color(0xFF263753);
  static const Color darkCardBorder = Color(0xFF263753);

  // Semantic & status
  static const Color error = Color(0xFFD32F2F);
  static const Color success = Color(0xFF159B7B);

  // --- Semantic Contextual Tokens ---

  /// Dynamic primary brand / interactive accent (Indigo in Light mode, Bright Indigo/Gold in Dark mode).
  static Color accent(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? const Color(0xFF6E81FF) : indigoPrimary;
  }

  /// Subtle background for badges, active chips, icon containers.
  static Color accentSubtle(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF6E81FF).withValues(alpha: 0.18)
        : indigoSubtle;
  }

  /// Subtle border for active items or accented cards.
  static Color accentBorder(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF6E81FF).withValues(alpha: 0.35)
        : indigoPrimary.withValues(alpha: 0.25);
  }

  /// Main surface color for cards and panels.
  static Color surface(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? darkSurface : lightSurface;
  }

  /// Secondary subtle surface for unselected chips, inner containers, input fills.
  static Color surfaceSubtle(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? darkSurfaceSubtle : lightSurfaceSubtle;
  }

  /// Screen scaffold background color.
  static Color background(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? darkBackground : lightBackground;
  }

  /// Standard card border color.
  static Color cardBorder(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? darkCardBorder : lightCardBorder;
  }

  /// Standard divider line color.
  static Color divider(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? darkDivider : lightDivider;
  }

  /// Primary readable text color (AAA contrast).
  static Color textPrimary(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? darkTextPrimary : lightTextPrimary;
  }

  /// Secondary muted text color (AA contrast).
  static Color textSecondary(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? darkTextSecondary : lightTextSecondary;
  }

  /// Tertiary placeholder / hint text color.
  static Color textTertiary(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? darkTextTertiary : lightTextTertiary;
  }
}
