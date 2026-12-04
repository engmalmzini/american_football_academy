import 'package:flutter/material.dart';

/// American Football Visual Identity — Dark Navy, Charcoal & Gold
class AppColors {
  AppColors._();

  // Backgrounds
  static const Color darkBackground = Color(0xFF0B111E); // Deep Charcoal / Navy
  static const Color navyDeep = Color(0xFF070B14);
  static const Color cardBackground = Color(0xFF141D2E); // Dark Navy Surface
  static const Color cardElevated = Color(0xFF1E2A40); // Lighter Card Surface
  static const Color surfaceBorder = Color(0xFF2B3A55);

  // Accents — Gold / Amber
  static const Color gold = Color(0xFFFFD700);
  static const Color goldDark = Color(0xFFD4AF37);
  static const Color goldLight = Color(0xFFFFE57F);
  static const Color goldAccent = Color(0xFFE5B80B);

  // Secondary Accents — Football Pitch & Field Lines
  static const Color fieldGreen = Color(0xFF10B981);
  static const Color fieldGreenDark = Color(0xFF047857);
  static const Color flagOrange = Color(0xFFF97316); // Accent for Flag Football
  static const Color tackleRed = Color(0xFFEF4444);  // Accent for Tackle Football

  // Texts
  static const Color textWhite = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);

  // Feedback & Badges
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color errorRed = Color(0xFFEF4444);

  // Aliases used by community / auth screens ported from the soccer academy.
  static const Color primary = gold;
  static const Color primaryLight = goldLight;
  static const Color primaryDark = goldDark;
  static const Color accent = gold;
  static const Color accentBright = goldLight;
  static const Color rankGold = gold;
  static const Color neonGreen = goldLight;
  static const Color lightGreen = fieldGreen;
  static const Color secondaryGray = textSecondary;
}
