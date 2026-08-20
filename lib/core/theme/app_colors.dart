import 'package:flutter/material.dart';

/// UI chrome tokens — background, surface, text, border. These adapt
/// between light and dark; they say nothing about what colour the LED
/// itself is. For that, see [LedSpectrum], which is deliberately NOT
/// theme-dependent: an LED showing red is red whether the app is in
/// light or dark mode, the same way a physical light doesn't change
/// colour because you opened its companion app at night.
///
/// Access via `context.colors` rather than importing this file's
/// instances directly, so every widget stays theme-aware for free.
@immutable
class AppColorsExt extends ThemeExtension<AppColorsExt> {
  final Color background;
  final Color surface;
  final Color surfaceRaised;
  final Color surfaceHighlight;
  final Color border;
  final Color borderStrong;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color danger;
  final Color warning;
  final Color success;
  final Color accent;
  final Color scrim;

  const AppColorsExt({
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.surfaceHighlight,
    required this.border,
    required this.borderStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.danger,
    required this.warning,
    required this.success,
    required this.accent,
    required this.scrim,
  });

  static const dark = AppColorsExt(
    background: Color(0xFF0A0A0C),
    surface: Color(0xFF141416),
    surfaceRaised: Color(0xFF1B1B1F),
    surfaceHighlight: Color(0xFF242429),
    border: Color(0xFF232327),
    borderStrong: Color(0xFF34343B),
    textPrimary: Color(0xFFF5F5F7),
    textSecondary: Color(0xFFA3A3AB),
    textMuted: Color(0xFF6E6E76),
    danger: Color(0xFFFF6B6B),
    warning: Color(0xFFFFB020),
    success: Color(0xFF35D07F),
    accent: Color(0xFFEDEDF2),
    scrim: Color(0xCC000000),
  );

  static const light = AppColorsExt(
    background: Color(0xFFF3F3F5),
    surface: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFFFFFFF),
    surfaceHighlight: Color(0xFFEBEBEE),
    border: Color(0xFFE3E3E7),
    borderStrong: Color(0xFFD1D1D8),
    textPrimary: Color(0xFF19191C),
    textSecondary: Color(0xFF5B5B63),
    textMuted: Color(0xFF8B8B93),
    danger: Color(0xFFD03A3A),
    warning: Color(0xFFB2740A),
    success: Color(0xFF1E9A5C),
    accent: Color(0xFF19191C),
    scrim: Color(0x66000000),
  );

  @override
  AppColorsExt copyWith({
    Color? background,
    Color? surface,
    Color? surfaceRaised,
    Color? surfaceHighlight,
    Color? border,
    Color? borderStrong,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? danger,
    Color? warning,
    Color? success,
    Color? accent,
    Color? scrim,
  }) {
    return AppColorsExt(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      surfaceHighlight: surfaceHighlight ?? this.surfaceHighlight,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      danger: danger ?? this.danger,
      warning: warning ?? this.warning,
      success: success ?? this.success,
      accent: accent ?? this.accent,
      scrim: scrim ?? this.scrim,
    );
  }

  @override
  AppColorsExt lerp(ThemeExtension<AppColorsExt>? other, double t) {
    if (other is! AppColorsExt) return this;
    return AppColorsExt(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceRaised: Color.lerp(surfaceRaised, other.surfaceRaised, t)!,
      surfaceHighlight:
          Color.lerp(surfaceHighlight, other.surfaceHighlight, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      success: Color.lerp(success, other.success, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
    );
  }
}

extension AppColorsX on BuildContext {
  AppColorsExt get colors =>
      Theme.of(this).extension<AppColorsExt>() ?? AppColorsExt.dark;
}

/// The LED's own colour palette — theme-independent, since these
/// represent real hardware RGB values, not UI accents. Used for effect
/// swatches, the colour picker, and anywhere the app shows what the LED
/// itself is actually doing.
class LedSpectrum {
  LedSpectrum._();

  static const red = Color(0xFFFF3B5C);
  static const amber = Color(0xFFFFB020);
  static const green = Color(0xFF31E27C);
  static const cyan = Color(0xFF29D6E8);
  static const blue = Color(0xFF4C6FFF);
  static const violet = Color(0xFFB259FF);

  static const List<Color> spectrum = [red, amber, green, cyan, blue, violet];

  static Color forTarget(String target) {
    switch (target) {
      case 'full':
        return green;
      case 'charging':
        return amber;
      case 'lowbatt':
        return red;
      case 'notif':
        return blue;
      default:
        return const Color(0xFF8B8B93);
    }
  }
}

/// Back-compat shim so the pre-redesign call sites (`AppColors.neonRed`,
/// `AppColors.background`, etc.) that haven't been migrated to
/// `context.colors`/[LedSpectrum] yet keep compiling against the dark
/// palette while the migration lands screen by screen.
class AppColors {
  AppColors._();

  static const background = Color(0xFF0A0A0C);
  static const surface = Color(0xFF141416);
  static const surfaceRaised = Color(0xFF1B1B1F);
  static const surfaceHighlight = Color(0xFF242429);
  static const border = Color(0xFF232327);
  static const textPrimary = Color(0xFFF5F5F7);
  static const textSecondary = Color(0xFFA3A3AB);
  static const textMuted = Color(0xFF6E6E76);
  static const danger = Color(0xFFFF6B6B);
  static const warning = Color(0xFFFFB020);
  static const success = Color(0xFF35D07F);

  static const neonRed = LedSpectrum.red;
  static const neonAmber = LedSpectrum.amber;
  static const neonGreen = LedSpectrum.green;
  static const neonCyan = LedSpectrum.cyan;
  static const neonBlue = LedSpectrum.blue;
  static const neonViolet = LedSpectrum.violet;
  static const List<Color> spectrum = LedSpectrum.spectrum;
  static Color forTarget(String target) => LedSpectrum.forTarget(target);
}
