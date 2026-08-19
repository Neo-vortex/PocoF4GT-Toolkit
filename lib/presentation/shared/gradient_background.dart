import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Full-bleed backdrop: near-black base with two soft, static colour
/// blooms in the corners so every screen feels like it belongs to the
/// same "device" rather than a flat grey rectangle.
class GradientBackground extends StatelessWidget {
  final Widget child;

  const GradientBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(color: AppColors.background),
      child: Stack(
        children: [
          Positioned(
            top: -120,
            right: -100,
            child: _blob(AppColors.neonViolet, 260),
          ),
          Positioned(
            bottom: -140,
            left: -110,
            child: _blob(AppColors.neonCyan, 280),
          ),
          child,
        ],
      ),
    );
  }

  Widget _blob(Color color, double size) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color.withValues(alpha: 0.16), Colors.transparent],
          ),
        ),
      ),
    );
  }
}
