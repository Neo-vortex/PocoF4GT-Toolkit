import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';

/// A minimal schematic of the phone in the landscape gaming grip, with
/// the two shoulder triggers highlighted — this is what answers "which
/// physical button is this?" at a glance, without needing a literal
/// product photo.
class PhoneTriggerDiagram extends StatelessWidget {
  final bool leftActive;
  final bool rightActive;
  final Color leftColor;
  final Color rightColor;

  const PhoneTriggerDiagram({
    super.key,
    required this.leftActive,
    required this.rightActive,
    required this.leftColor,
    required this.rightColor,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      height: 84,
      child: Center(
        child: AspectRatio(
          aspectRatio: 2.15,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              // Phone body, landscape.
              Container(
                decoration: BoxDecoration(
                  color: c.surfaceHighlight,
                  borderRadius: BorderRadius.circular(Radii.lg),
                ),
                child: Center(
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: c.background,
                    ),
                    child: Icon(Icons.videogame_asset_rounded,
                        size: 13, color: c.textMuted),
                  ),
                ),
              ),
              // Left shoulder trigger.
              Positioned(
                left: -8,
                child: _Bumper(active: leftActive, color: leftColor),
              ),
              // Right shoulder trigger.
              Positioned(
                right: -8,
                child: _Bumper(active: rightActive, color: rightColor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Bumper extends StatelessWidget {
  final bool active;
  final Color color;

  const _Bumper({required this.active, required this.color});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AnimatedContainer(
      duration: Motion.standard,
      curve: Motion.standardCurve,
      width: 16,
      height: 44,
      decoration: BoxDecoration(
        color: active ? color.withValues(alpha: 0.85) : c.border,
        borderRadius: BorderRadius.circular(8),
        boxShadow: active
            ? [
                BoxShadow(
                  color: color.withValues(alpha: 0.55),
                  blurRadius: 14,
                  spreadRadius: 0,
                ),
              ]
            : null,
      ),
    );
  }
}
