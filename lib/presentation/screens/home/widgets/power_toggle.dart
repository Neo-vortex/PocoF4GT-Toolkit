import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';

/// A large, tactile master power switch — bigger and more deliberate than
/// a standard [Switch] since this is the single most important control in
/// the app (it starts/stops the root daemon).
class PowerToggle extends StatelessWidget {
  final bool on;
  final bool busy;
  final ValueChanged<bool> onChanged;

  const PowerToggle({
    super.key,
    required this.on,
    required this.busy,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final onColor = c.success;
    final color = on ? onColor : c.textMuted;

    return GestureDetector(
      onTap: busy
          ? null
          : () {
              HapticFeedback.mediumImpact();
              onChanged(!on);
            },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        width: 76,
        height: 40,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          color: on ? onColor.withValues(alpha: 0.18) : c.surfaceHighlight,
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          alignment: on ? Alignment.centerRight : Alignment.centerLeft,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 280),
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: busy ? c.textMuted : color,
              boxShadow: on
                  ? [
                      BoxShadow(
                        color: color.withValues(alpha: 0.55),
                        blurRadius: 10,
                        spreadRadius: 1,
                      ),
                    ]
                  : null,
            ),
            child: busy
                ? const Padding(
                    padding: EdgeInsets.all(8),
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.black,
                    ),
                  )
                : Icon(
                    Icons.power_settings_new_rounded,
                    size: 18,
                    color: on ? Colors.black : c.background,
                  ),
          ),
        ),
      ),
    );
  }
}
