import 'package:flutter/material.dart';

/// App color palette - emergency red theme
class AppColors {
  AppColors._();

  // Primary emergency colors
  static const Color primary = Color(0xFFD32F2F);
  static const Color primaryDark = Color(0xFFB71C1C);
  static const Color primaryLight = Color(0xFFEF5350);
  static const Color accent = Color(0xFFFF5252);

  // Background colors
  static const Color background = Color(0xFF0D0D0D);
  static const Color surface = Color(0xFF1A1A1A);
  static const Color surfaceVariant = Color(0xFF252525);
  static const Color card = Color(0xFF1E1E1E);

  // Text colors
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB0B0B0);
  static const Color textHint = Color(0xFF6B6B6B);

  // Status colors
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFF44336);
  static const Color info = Color(0xFF2196F3);

  // Gradient stops
  static const List<Color> emergencyGradient = [
    Color(0xFFB71C1C),
    Color(0xFFD32F2F),
    Color(0xFFEF5350),
  ];

  static const List<Color> darkGradient = [
    Color(0xFF0D0D0D),
    Color(0xFF1A1A1A),
  ];

  // Glassmorphism overlay
  static const Color glassOverlay = Color(0x1AFFFFFF);
  static const Color glassBorder = Color(0x33FFFFFF);

  // Volunteer/safe mode
  static const Color safeGreen = Color(0xFF2E7D32);
  static const Color volunteerBlue = Color(0xFF1565C0);
}
