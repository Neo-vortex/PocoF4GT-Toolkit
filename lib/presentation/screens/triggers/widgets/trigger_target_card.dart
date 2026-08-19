import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../calibration_screen.dart';

/// One shoulder trigger's settings: enable switch, calibrated position and
/// a live "Test" tap — mirrors [TriggerCard] from the LED Effects screen
/// but for a single physical-coordinate target instead of an effect.
class TriggerTargetCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String description;
  final bool enabled;
  final ValueChanged<bool> onEnabledChanged;
  final double x;
  final double y;
  final ValueChanged<Offset> onPositionChanged;
  final VoidCallback onTest;
  final bool testing;

  const TriggerTargetCard({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
    required this.enabled,
    required this.onEnabledChanged,
    required this.x,
    required this.y,
    required this.onPositionChanged,
    required this.onTest,
    this.testing = false,
  });

  Future<void> _recalibrate(BuildContext context) async {
    final result = await Navigator.of(context).push<Offset>(
      MaterialPageRoute(
        builder: (_) => CalibrationScreen(
          title: title,
          accent: color,
          initial: Offset(x, y),
        ),
        fullscreenDialog: true,
      ),
    );
    if (result != null) onPositionChanged(result);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: enabled ? color.withValues(alpha: 0.35) : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: enabled ? 0.16 : 0.06),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  icon,
                  color: enabled ? color : AppColors.textMuted,
                  size: 20,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      description,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(value: enabled, onChanged: onEnabledChanged),
            ],
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            child: enabled
                ? Column(
                    children: [
                      const SizedBox(height: 12),
                      const Divider(),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Icon(Icons.gps_fixed_rounded,
                              size: 15, color: AppColors.textMuted),
                          const SizedBox(width: 8),
                          Text(
                            'Fires at (${x.round()}, ${y.round()})',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _recalibrate(context),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: color,
                                side: BorderSide(
                                    color: color.withValues(alpha: 0.5)),
                                padding: const EdgeInsets.symmetric(
                                    vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              icon: const Icon(Icons.my_location_rounded,
                                  size: 16),
                              label: const Text('Recalibrate'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextButton.icon(
                              onPressed: testing ? null : onTest,
                              icon: testing
                                  ? const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2))
                                  : Icon(Icons.play_arrow_rounded,
                                      color: color),
                              label: Text('Test',
                                  style: TextStyle(color: color)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}
