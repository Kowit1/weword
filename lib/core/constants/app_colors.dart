import 'package:flutter/material.dart';

/// Centralised color palette for the app.
///
/// Uses a rich indigo/purple primary with teal accents —
/// designed for a modern, premium feel with strong dark-mode support.
class AppColors {
  AppColors._();

  // Primary palette
  static const Color primary = Color(0xFF6C63FF);
  static const Color primaryLight = Color(0xFF9D97FF);
  static const Color primaryDark = Color(0xFF4A42DB);

  // Accent / secondary
  static const Color accent = Color(0xFF00D9A6);
  static const Color accentLight = Color(0xFF5EFFD4);
  static const Color accentDark = Color(0xFF00A87D);

  // Backgrounds
  static const Color scaffoldDark = Color(0xFF0F0F1A);
  static const Color surfaceDark = Color(0xFF1A1A2E);
  static const Color cardDark = Color(0xFF222240);

  static const Color scaffoldLight = Color(0xFFF5F5FA);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color cardLight = Color(0xFFFFFFFF);

  // Text
  static const Color textPrimaryDark = Color(0xFFF0F0F5);
  static const Color textSecondaryDark = Color(0xFF9E9EB8);

  static const Color textPrimaryLight = Color(0xFF1A1A2E);
  static const Color textSecondaryLight = Color(0xFF6E6E85);

  // Semantic
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFEF5350);
  static const Color warning = Color(0xFFFFB74D);

  // Quiz option colours
  static const Color optionA = Color(0xFF6C63FF);
  static const Color optionB = Color(0xFF00D9A6);
  static const Color optionC = Color(0xFFFF6B6B);
  static const Color optionD = Color(0xFFFFD93D);
}
