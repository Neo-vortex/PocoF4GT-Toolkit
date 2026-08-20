import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Full-bleed backdrop: the theme's base surface with two soft, static
/// colour blooms in the corners so every screen feels like it belongs to
/// the same "device" rather than a flat rectangle. The blooms are barely
/// there in light mode (bright backgrounds wash out subtlety fast) and a
/// little more present in dark.
class GradientBackground extends StatelessWidget {
  final Widget child;

  const GradientBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bloomAlpha = isDark ? 0.14 : 0.05;
    return Container(
      decoration: BoxDecoration(color: c.background),
      child: Stack(
        children: [
          Positioned(
            top: -120,
            right: -100,
            child: _blob(LedSpectrum.violet, 260, bloomAlpha),
          ),
          Positioned(
            bottom: -140,
            left: -110,
            child: _blob(LedSpectrum.cyan, 280, bloomAlpha),
          ),
          child,
        ],
      ),
    );
  }

  Widget _blob(Color color, double size, double alpha) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color.withValues(alpha: alpha), Colors.transparent],
          ),
        ),
      ),
    );
  }
}
