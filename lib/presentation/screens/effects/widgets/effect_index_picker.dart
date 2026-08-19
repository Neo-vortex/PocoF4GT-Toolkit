import 'package:flutter/material.dart';

import '../../../../core/led/aw22xxx_effects.dart';
import '../../../../core/theme/app_colors.dart';

/// Picks a firmware effect by name from the driver's real 19-entry table
/// (reverse-engineered from the kernel source — see [AwEffects]), instead
/// of a raw 0-63 slider. The old slider let you dial in indices 19-63,
/// which the driver's `aw22xxx_cfg_update()` silently rejects (the LED
/// just doesn't change) — this can't select an invalid index at all.
class EffectPicker extends StatelessWidget {
  final int value;
  final Color color;
  final ValueChanged<int> onChanged;

  const EffectPicker({
    super.key,
    required this.value,
    required this.color,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final selected = AwEffects.byIndex(value);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: AwEffects.all.map((effect) {
            final isSelected = effect.index == value;
            return GestureDetector(
              onTap: () => onChanged(effect.index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? color.withValues(alpha: 0.18)
                      : AppColors.surfaceHighlight,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isSelected ? color : Colors.transparent,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (effect.audioReactive) ...[
                      Icon(Icons.graphic_eq_rounded,
                          size: 13,
                          color: isSelected ? color : AppColors.textMuted),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      effect.name,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: isSelected ? color : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        Text(
          selected.description,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
      ],
    );
  }
}
