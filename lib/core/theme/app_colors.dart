import 'package:flutter/material.dart';

/// NOOR's palette. Deliberately not Material's default purple/teal —
/// "calm, premium, minimal, spiritual" per the design brief. Deep teal
/// reads as both contemplative and distinct from the sea of green
/// Islamic apps default to; warm gold is used sparingly as an accent
/// (Qur'an highlights, prayer-time emphasis), not as a background color.
class AppColors {
  AppColors._();

  static const Color tealPrimary = Color(0xFF0E4749);
  static const Color tealPrimaryDark = Color(0xFF6FBFB4);
  static const Color gold = Color(0xFFC9A24B);

  static const Color lightBackground = Color(0xFFFAF8F4);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightOnBackground = Color(0xFF1B1B1B);

  static const Color darkBackground = Color(0xFF0F1615);
  static const Color darkSurface = Color(0xFF17201F);
  static const Color darkOnBackground = Color(0xFFEDEDED);

  static const Color error = Color(0xFFB3261E);
}
