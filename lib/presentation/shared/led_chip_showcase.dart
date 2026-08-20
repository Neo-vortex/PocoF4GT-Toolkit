import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// The LED driver chip, rendered as a drag-to-tilt hardware object with
/// an ambient glow in whatever colour the LED is actually showing. This
/// is the app's hero visual — the thing that answers "what is my LED
/// doing?" at a glance, so [active] and [color] should always reflect
/// real hardware state, never a placeholder.
class LedChipShowcase extends StatefulWidget {
  final Color color;
  final bool active;

  /// Height of the 3D stage. Home uses the default hero size; smaller
  /// contextual previews (charging, mode picker) can size down.
  final double size;
  final bool showHint;

  const LedChipShowcase({
    super.key,
    required this.color,
    required this.active,
    this.size = 220,
    this.showHint = true,
  });

  @override
  State<LedChipShowcase> createState() => _LedChipShowcaseState();
}

class _LedChipShowcaseState extends State<LedChipShowcase>
    with TickerProviderStateMixin {
  static const double _maxTilt = 0.5; // radians

  double _dragX = 0; // rotateY
  double _dragY = -0.08; // rotateX, slight resting tilt
  bool _touched = false;

  late final AnimationController _glowController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat(reverse: true);

  late final AnimationController _springController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );
  Animation<double>? _springX;
  Animation<double>? _springY;

  @override
  void dispose() {
    _glowController.dispose();
    _springController.dispose();
    super.dispose();
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _touched = true;
      _dragX = (_dragX + details.delta.dx * 0.008).clamp(-_maxTilt, _maxTilt);
      _dragY = (_dragY - details.delta.dy * 0.008).clamp(-_maxTilt, _maxTilt);
    });
  }

  void _onPanEnd(DragEndDetails details) {
    const restX = 0.0;
    const restY = -0.08;
    _springX = Tween<double>(begin: _dragX, end: restX)
        .chain(CurveTween(curve: Curves.elasticOut))
        .animate(_springController);
    _springY = Tween<double>(begin: _dragY, end: restY)
        .chain(CurveTween(curve: Curves.elasticOut))
        .animate(_springController);
    _springController
      ..reset()
      ..forward();
    _springController.addListener(_applySpring);
    _springController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _springController.removeListener(_applySpring);
      }
    });
  }

  void _applySpring() {
    setState(() {
      _dragX = _springX!.value;
      _dragY = _springY!.value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final muted = context.colors.textMuted;
    final imgHeight = widget.size * 0.76;

    return GestureDetector(
      onPanUpdate: _onPanUpdate,
      onPanEnd: _onPanEnd,
      child: Column(
        children: [
          SizedBox(
            height: widget.size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Soft ambient bloom behind the whole stage — this is what
                // makes the hardware feel lit, not just outlined.
                AnimatedBuilder(
                  animation: _glowController,
                  builder: (context, child) {
                    final pulse = widget.active
                        ? (0.5 + _glowController.value * 0.5)
                        : 0.22;
                    return Container(
                      width: widget.size * 1.15,
                      height: widget.size * 1.15,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            widget.color.withValues(alpha: 0.32 * pulse),
                            widget.color.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.0016)
                    ..rotateX(_dragY)
                    ..rotateY(_dragX),
                  child: AnimatedBuilder(
                    animation: _glowController,
                    builder: (context, child) {
                      final pulse = widget.active
                          ? (0.55 + _glowController.value * 0.45)
                          : 0.3;
                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.4),
                              blurRadius: 28,
                              offset: const Offset(0, 16),
                            ),
                            BoxShadow(
                              color:
                                  widget.color.withValues(alpha: 0.45 * pulse),
                              blurRadius: 56,
                              spreadRadius: -4,
                            ),
                          ],
                        ),
                        child: child,
                      );
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.asset(
                        'assets/images/led_chip_board.png',
                        height: imgHeight,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
                if (widget.showHint)
                  Positioned(
                    bottom: 0,
                    child: AnimatedOpacity(
                      opacity: _touched ? 0 : 1,
                      duration: const Duration(milliseconds: 400),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.touch_app_rounded, size: 13, color: muted),
                          const SizedBox(width: 6),
                          Text(
                            'Drag to rotate',
                            style: TextStyle(color: muted, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
