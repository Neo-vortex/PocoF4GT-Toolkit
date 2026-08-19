import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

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
    AppColors.neonViolet,
    AppColors.neonCyan,
    Color(0xFFFF00AA),
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: _presets.map((c) {
        final selected = c.toARGB32() == current.toARGB32();
        return GestureDetector(
          onTap: () => onPicked(c),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: c,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? Colors.white : Colors.white24,
                width: selected ? 3 : 1,
              ),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: c.withValues(alpha: 0.6),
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
