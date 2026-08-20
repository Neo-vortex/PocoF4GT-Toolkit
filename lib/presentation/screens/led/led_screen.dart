import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/design_tokens.dart';
import '../charging/charging_screen.dart';
import '../effects/effects_screen.dart';

/// The LED tab: colours/modes and charging behaviour live here as two
/// sections switched by a segmented control, rather than two separate
/// bottom-nav destinations — they're both "what does the LED do", just
/// for different triggers, so they belong under one roof.
class LedScreen extends StatefulWidget {
  const LedScreen({super.key});

  @override
  State<LedScreen> createState() => _LedScreenState();
}

class _LedScreenState extends State<LedScreen> {
  int _section = 0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
              Spacing.xxl, Spacing.xl, Spacing.xxl, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('LED', style: Theme.of(context).textTheme.displaySmall),
                const SizedBox(height: 2),
                Text('Colours, modes and charging behaviour',
                    style: TextStyle(color: c.textMuted, fontSize: 13)),
                const SizedBox(height: Spacing.xl),
                _SectionSwitch(
                  index: _section,
                  onChanged: (i) {
                    if (i == _section) return;
                    HapticFeedback.selectionClick();
                    setState(() => _section = i);
                  },
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
              Spacing.xxl, Spacing.xl, Spacing.xxl, 120),
          sliver: SliverToBoxAdapter(
            child: AnimatedSwitcher(
              duration: Motion.standard,
              switchInCurve: Motion.enter,
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.02),
                    end: Offset.zero,
                  ).animate(anim),
                  child: child,
                ),
              ),
              child: KeyedSubtree(
                key: ValueKey(_section),
                child: _section == 0
                    ? const EffectsScreen()
                    : const ChargingScreen(),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionSwitch extends StatelessWidget {
  final int index;
  final ValueChanged<int> onChanged;

  const _SectionSwitch({required this.index, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.surfaceHighlight,
        borderRadius: BorderRadius.circular(Radii.md),
      ),
      child: Row(
        children: [
          Expanded(
              child: _tab(context, 0, 'Colours & modes', Icons.palette_rounded)),
          Expanded(
              child: _tab(context, 1, 'Charging', Icons.bolt_rounded)),
        ],
      ),
    );
  }

  Widget _tab(BuildContext context, int i, String label, IconData icon) {
    final c = context.colors;
    final selected = i == index;
    return GestureDetector(
      onTap: () => onChanged(i),
      child: AnimatedContainer(
        duration: Motion.quick,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? c.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(Radii.sm),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: selected ? c.textPrimary : c.textMuted),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? c.textPrimary : c.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
