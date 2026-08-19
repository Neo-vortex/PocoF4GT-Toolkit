import 'package:flutter/material.dart';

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
    final color = on ? AppColors.neonGreen : AppColors.textMuted;

    return GestureDetector(
      onTap: busy ? null : () => onChanged(!on),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        width: 76,
        height: 40,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          color: on
              ? AppColors.neonGreen.withValues(alpha: 0.18)
              : AppColors.surfaceHighlight,
          border: Border.all(color: color.withValues(alpha: on ? 0.5 : 0.3)),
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
              color: busy ? AppColors.textMuted : color,
              boxShadow: on
                  ? [
                      BoxShadow(
                        color: color.withValues(alpha: 0.6),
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
                    color: on ? Colors.black : AppColors.background,
                  ),
          ),
        ),
      ),
    );
  }
}
