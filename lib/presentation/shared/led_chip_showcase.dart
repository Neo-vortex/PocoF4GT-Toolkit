import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Shows a close-up photo of the actual AW22xxx LED driver board — the
/// same chip design built into the phone — with a soft glow behind it in
/// whatever colour the LED is currently showing. A small caption makes it
/// obvious this is a zoomed-in reference shot of the chip, not the phone.
class LedChipShowcase extends StatefulWidget {
  final Color color;
  final bool active;

  const LedChipShowcase({super.key, required this.color, required this.active});

  @override
  State<LedChipShowcase> createState() => _LedChipShowcaseState();
}

class _LedChipShowcaseState extends State<LedChipShowcase>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final pulse = widget.active ? (0.55 + _controller.value * 0.45) : 0.3;
            return Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: widget.color.withValues(alpha: 0.35 * pulse),
                    blurRadius: 50,
                    spreadRadius: -6,
                  ),
                ],
              ),
              child: child,
            );
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              'assets/images/led_chip_board.png',
              fit: BoxFit.contain,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.info_outline_rounded,
                size: 13, color: AppColors.textMuted),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                'This is the AW22xxx chip that drives your LED, zoomed in so you can see it properly',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textMuted.withValues(alpha: 0.85),
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
