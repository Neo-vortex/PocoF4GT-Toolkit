import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';

/// Shared shell for a single trigger's settings section: icon, title, an
/// enable switch, and an animated body that collapses when disabled. One
/// flat surface, no border — the accent colour and spacing carry the
/// hierarchy instead of an outline.
class TriggerCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String description;
  final bool enabled;
  final ValueChanged<bool> onEnabledChanged;
  final Widget body;
  final VoidCallback onTest;
  final bool testing;

  const TriggerCard({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
    required this.enabled,
    required this.onEnabledChanged,
    required this.body,
    required this.onTest,
    this.testing = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AnimatedContainer(
      duration: Motion.standard,
      curve: Motion.standardCurve,
      padding: const EdgeInsets.all(Spacing.xl),
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        borderRadius: BorderRadius.circular(Radii.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: enabled ? 0.16 : 0.08),
                  borderRadius: BorderRadius.circular(Radii.sm),
                ),
                child: Icon(
                  icon,
                  color: enabled ? color : c.textMuted,
                  size: 20,
                ),
              ),
              const SizedBox(width: Spacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      description,
                      style: TextStyle(color: c.textMuted, fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              Switch(value: enabled, onChanged: onEnabledChanged),
            ],
          ),
          AnimatedSize(
            duration: Motion.standard,
            curve: Motion.standardCurve,
            child: enabled
                ? Column(
                    children: [
                      const SizedBox(height: Spacing.lg),
                      Divider(color: c.border),
                      const SizedBox(height: Spacing.sm),
                      body,
                      const SizedBox(height: Spacing.xs),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: testing ? null : onTest,
                          icon: testing
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Icon(Icons.play_arrow_rounded, color: color),
                          label: Text(
                            'Test on LED',
                            style: TextStyle(color: color),
                          ),
                        ),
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
