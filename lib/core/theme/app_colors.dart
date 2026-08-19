import 'package:flutter/material.dart';

/// A dark, neon-accented palette that echoes an RGB notification LED.
class AppColors {
  AppColors._();

  static const background = Color(0xFF0A0B10);
  static const surface = Color(0xFF13141C);
  static const surfaceRaised = Color(0xFF1B1D29);
  static const surfaceHighlight = Color(0xFF242737);

  static const border = Color(0xFF2A2D3D);

  static const textPrimary = Color(0xFFF3F4F8);
  static const textSecondary = Color(0xFF9A9CB0);
  static const textMuted = Color(0xFF636578);

  // Accent gradient — cycles across the RGB spectrum, used for the hero
  // LED preview, the master power switch and headline accents.
  static const neonRed = Color(0xFFFF3B5C);
  static const neonAmber = Color(0xFFFFB020);
  static const neonGreen = Color(0xFF31E27C);
  static const neonCyan = Color(0xFF29D6E8);
  static const neonBlue = Color(0xFF4C6FFF);
  static const neonViolet = Color(0xFFB259FF);

  static const success = neonGreen;
  static const warning = neonAmber;
  static const danger = neonRed;

  static const List<Color> spectrum = [
    neonRed,
    neonAmber,
    neonGreen,
    neonCyan,
    neonBlue,
    neonViolet,
  ];

  static Color forTarget(String target) {
    switch (target) {
      case 'full':
        return neonGreen;
      case 'charging':
        return neonAmber;
      case 'lowbatt':
        return neonRed;
      case 'notif':
        return neonBlue;
      default:
        return textMuted;
    }
  }
}
