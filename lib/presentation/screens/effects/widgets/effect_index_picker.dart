import 'package:flutter/material.dart';

import '../../../../core/led/aw22xxx_effects.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';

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
    final c = context.colors;
    final selected = AwEffects.byIndex(value);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: Spacing.sm,
          runSpacing: Spacing.sm,
          children: AwEffects.all.map((effect) {
            final isSelected = effect.index == value;
            return GestureDetector(
              onTap: () => onChanged(effect.index),
              child: AnimatedContainer(
                duration: Motion.quick,
                padding: const EdgeInsets.symmetric(
                    horizontal: Spacing.md, vertical: Spacing.sm),
                decoration: BoxDecoration(
                  color: isSelected
                      ? color.withValues(alpha: 0.18)
                      : c.surfaceHighlight,
                  borderRadius: BorderRadius.circular(Radii.sm - 2),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (effect.breathing)
                      _PulsingDot(color: isSelected ? color : c.textMuted)
                    else if (effect.audioReactive)
                      Icon(Icons.graphic_eq_rounded,
                          size: 13, color: isSelected ? color : c.textMuted)
                    else
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSelected ? color : c.textMuted,
                        ),
                      ),
                    const SizedBox(width: 6),
                    Text(
                      effect.name,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: isSelected ? color : c.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: Spacing.sm),
        Text(
          selected.description,
          style: TextStyle(color: c.textMuted, fontSize: 12),
        ),
      ],
    );
  }
}

/// A small breathing dot that mirrors what "Breathe" actually does on the
/// hardware, so the preset reads as a preview rather than just a label.
class _PulsingDot extends StatefulWidget {
  final Color color;
  const _PulsingDot({required this.color});

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = 0.35 + _controller.value * 0.65;
        return Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.color.withValues(alpha: t),
          ),
        );
      },
    );
  }
}
