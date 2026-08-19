import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Two-way switch between "firmware effect index" and "custom RGB colour"
/// for a trigger. Effects screen uses this so full charge / notification /
/// low battery can opt into the same raw-colour mode charging always uses.
class ColorModeToggle extends StatelessWidget {
  final bool useCustomColor;
  final Color accent;
  final ValueChanged<bool> onChanged;

  const ColorModeToggle({
    super.key,
    required this.useCustomColor,
    required this.accent,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.surfaceHighlight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _segment(
            label: 'Effect',
            icon: Icons.auto_awesome_rounded,
            selected: !useCustomColor,
            onTap: () => onChanged(false),
          ),
          _segment(
            label: 'Color',
            icon: Icons.palette_rounded,
            selected: useCustomColor,
            onTap: () => onChanged(true),
          ),
        ],
      ),
    );
  }

  Widget _segment({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? accent.withValues(alpha: 0.18) : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: selected ? accent : AppColors.textMuted),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: selected ? accent : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
