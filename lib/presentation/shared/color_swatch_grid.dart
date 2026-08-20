import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/design_tokens.dart';

class ColorSwatchGrid extends StatelessWidget {
  final Color current;
  final ValueChanged<Color> onPicked;

  const ColorSwatchGrid({
    super.key,
    required this.current,
    required this.onPicked,
  });

  static const _presets = [
    Color(0xFF00FF00), // stock green
    Color(0xFFFF0000),
    Color(0xFF0066FF),
    Color(0xFFFFFFFF),
    Color(0xFFFFA500),
    LedSpectrum.violet,
    LedSpectrum.cyan,
    Color(0xFFFF00AA),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Wrap(
      spacing: Spacing.md,
      runSpacing: Spacing.md,
      children: _presets.map((swatch) {
        final selected = swatch.toARGB32() == current.toARGB32();
        return GestureDetector(
          onTap: () => onPicked(swatch),
          child: AnimatedContainer(
            duration: Motion.quick,
            curve: Motion.spring,
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: swatch,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? c.textPrimary : c.border,
                width: selected ? 3 : 1,
              ),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: swatch.withValues(alpha: 0.5),
                        blurRadius: 12,
                        spreadRadius: 1,
                      ),
                    ]
                  : null,
            ),
          ),
        );
      }).toList(),
    );
  }
}
