import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Centralized typographic scale for NOOR.
///
/// Designed with generous line-heights for Arabic script to prevent
/// diacritic (Tashkeel) clipping at all scales. Compatible with
/// system Dynamic Type scaling up to 200%.
class AppTypography {
  AppTypography._();

  // Font family candidates
  static const String quranFontFamily = 'AmiriQuran';
  static const List<String> quranFontFamilyFallback = [
    'AmiriQuran',
    'Amiri',
    'Scheherazade New',
    'Noto Naskh Arabic',
    'Traditional Arabic',
  ];

  static const String? uiFontFamily = null; // Uses system Naskh / sans-serif default

  // Quran Verse Typography (Verse-Flow Mode)
  static TextStyle quranVerse(
    BuildContext context, {
    double fontSize = 24.0,
    Color? color,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextStyle(
      fontFamily: quranFontFamily,
      fontFamilyFallback: quranFontFamilyFallback,
      fontSize: fontSize,
      height: 2.1, // Crucial for multi-level diacritic stacking without clipping
      color: color ?? (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
      textBaseline: TextBaseline.alphabetic,
    );
  }

  // Quran Page Boundary Marker Label
  static TextStyle quranPageMarker(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextStyle(
      fontSize: 12.0,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.5,
      height: 1.5,
      color: isDark ? AppColors.gold : AppColors.goldMuted,
    );
  }

  // Translation text
  static TextStyle translation(
    BuildContext context, {
    double fontSize = 14.0,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextStyle(
      fontSize: fontSize,
      height: 1.6,
      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
    );
  }

  // Headings
  static TextStyle headlineLarge(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextStyle(
      fontSize: 22.0,
      fontWeight: FontWeight.bold,
      height: 1.4,
      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
    );
  }

  static TextStyle headlineMedium(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextStyle(
      fontSize: 18.0,
      fontWeight: FontWeight.w600,
      height: 1.4,
      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
    );
  }

  static TextStyle titleMedium(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextStyle(
      fontSize: 16.0,
      fontWeight: FontWeight.w600,
      height: 1.4,
      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
    );
  }

  // Body
  static TextStyle bodyMedium(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextStyle(
      fontSize: 14.0,
      fontWeight: FontWeight.normal,
      height: 1.5,
      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
    );
  }

  static TextStyle bodySmall(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextStyle(
      fontSize: 12.0,
      fontWeight: FontWeight.normal,
      height: 1.4,
      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
    );
  }

  // Card Title
  static TextStyle cardTitle(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextStyle(
      fontSize: 16.0,
      fontWeight: FontWeight.w600,
      height: 1.4,
      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
    );
  }

  // Hadith Arabic Typography
  static TextStyle hadithArabic(BuildContext context, {double fontSize = 18.0}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextStyle(
      fontFamily: quranFontFamily,
      fontFamilyFallback: quranFontFamilyFallback,
      fontSize: fontSize,
      height: 1.9,
      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
    );
  }

  // Label & Captions
  static TextStyle caption(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextStyle(
      fontSize: 12.0,
      fontWeight: FontWeight.normal,
      height: 1.4,
      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
    );
  }

  static TextStyle labelSmall(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextStyle(
      fontSize: 11.0,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.2,
      color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
    );
  }

  // Button
  static TextStyle button(BuildContext context) {
    return const TextStyle(
      fontSize: 14.0,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.2,
      height: 1.2,
    );
  }

  // Small Badge / Pill Label
  static TextStyle badge(BuildContext context, {Color? color}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextStyle(
      fontSize: 11.5,
      fontWeight: FontWeight.bold,
      letterSpacing: 0.2,
      height: 1.2,
      color: color ?? (isDark ? AppColors.gold : AppColors.tealPrimary),
    );
  }

  // Section Header Title
  static TextStyle sectionHeaderTitle(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextStyle(
      fontSize: 15.0,
      fontWeight: FontWeight.bold,
      height: 1.3,
      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
    );
  }

  // Search Field Hint
  static TextStyle searchHint(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextStyle(
      fontSize: 14.0,
      fontWeight: FontWeight.normal,
      color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
    );
  }

  // Metadata / Date / Verse Info
  static TextStyle metadata(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextStyle(
      fontSize: 12.0,
      fontWeight: FontWeight.w500,
      color: isDark ? AppColors.gold : AppColors.goldMuted,
    );
  }
}
