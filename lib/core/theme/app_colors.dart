import 'package:flutter/material.dart';

/// NOOR's refined "Parchment & Pine" brand palette.
///
/// Designed to feel calm, spiritual, premium, and focused.
/// Replaces commercial neon green with Deep Pine Teal, paired with
/// Warm Ivory (reducing screen glare) and deep Obsidian (for OLED night reading).
/// Antique Gold is used with strict restraint as an accent for sacred highlights.
class AppColors {
  AppColors._();

  // Primary brand colors
  static const Color tealPrimary = Color(0xFF0E4749); // Pine Teal
  static const Color tealPrimaryDark = Color(0xFF6FBFB4);
  static const Color tealDeep = Color(0xFF093132);
  static const Color gold = Color(0xFFC9A24B); // Antique Gold
  static const Color goldMuted = Color(0xFFB58F3E);

  // Light theme: Parchment & Cotton Rag
  static const Color lightBackground = Color(0xFFFAF8F4); // Warm Ivory
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceSubtle = Color(0xFFF3EFE6);
  static const Color lightOnBackground = Color(0xFF1B1B1B);
  static const Color lightTextPrimary = Color(0xFF1B2423); // Charcoal (14.2:1 AAA)
  static const Color lightTextSecondary = Color(0xFF5A6664);
  static const Color lightTextTertiary = Color(0xFF8A9694);
  static const Color lightDivider = Color(0xFFE5DFC9);
  static const Color lightCardBorder = Color(0xFFEAE4D4);

  // Dark theme: Obsidian Night
  static const Color darkBackground = Color(0xFF0F1615); // Deep Obsidian
  static const Color darkSurface = Color(0xFF17201F);
  static const Color darkSurfaceSubtle = Color(0xFF1D2827);
  static const Color darkOnBackground = Color(0xFFEDEDED);
  static const Color darkTextPrimary = Color(0xFFEDEDED); // Chalk (15.1:1 AAA)
  static const Color darkTextSecondary = Color(0xFFA0ABA9);
  static const Color darkTextTertiary = Color(0xFF6B7775);
  static const Color darkDivider = Color(0xFF2B3A38);
  static const Color darkCardBorder = Color(0xFF243230);

  // Semantic & status
  static const Color error = Color(0xFFB3261E);
  static const Color success = Color(0xFF2E7D32);
}
