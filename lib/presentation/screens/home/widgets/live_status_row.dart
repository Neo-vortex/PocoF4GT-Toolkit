import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// A single glanceable strip of live daemon telemetry, replacing a grid
/// of separately-bordered cards — one surface, one row, divided by hairline
/// separators. Reads as one instrument panel instead of four small boxes.
class LiveStatusRow extends StatelessWidget {
  final List<LiveStat> stats;

  const LiveStatusRow({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          for (var i = 0; i < stats.length; i++) ...[
            if (i > 0)
              SizedBox(
                height: 32,
                child: VerticalDivider(color: c.border, width: 1),
              ),
            Expanded(child: _StatCell(stat: stats[i])),
          ],
        ],
      ),
    );
  }
}

class LiveStat {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const LiveStat({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });
}

class _StatCell extends StatelessWidget {
  final LiveStat stat;

  const _StatCell({required this.stat});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      children: [
        Icon(stat.icon, size: 16, color: stat.color),
        const SizedBox(height: 8),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: Text(
            stat.value,
            key: ValueKey(stat.value),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: c.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          stat.label,
          style: TextStyle(fontSize: 11, color: c.textMuted),
        ),
      ],
    );
  }
}
