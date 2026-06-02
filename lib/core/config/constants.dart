import 'package:flutter/material.dart';

// Keep backward compat — screens importing AppColors from constants get the same values
// New code should import from app_theme.dart
class AppColors {
  static const Color primary = Color(0xFFD4A843);
  static const Color gold = Color(0xFFD4A843);
  static const Color goldLight = Color(0xFFE8C76A);

  static const Color darkScaffold = Color(0xFF000000);
  static const Color darkCard = Color(0xFF1C1C1E);
  static const Color darkCardSecondary = Color(0xFF2C2C2E);

  static const Color lightScaffold = Color(0xFFF2F2F7);
  static const Color lightCard = Colors.white;

  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFFAEAEB2);
  static const Color textLight = Color(0xFF1C1C1E);

  static const Color error = Color(0xFFFF3B30);
  static const Color success = Color(0xFF34C759);
  static const Color warning = Color(0xFFFF9500);

  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFD4A843), Color(0xFFE8C76A), Color(0xFFD4A843)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
