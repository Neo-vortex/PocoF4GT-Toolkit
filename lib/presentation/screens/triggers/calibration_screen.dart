import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Full-screen "tap where you want the trigger to fire" calibration.
///
/// Touch coordinates are absolute physical-screen pixels shared by every
/// app on the device, so a point captured here is valid for firing at the
/// same spot in a game later — there's no per-app coordinate translation
/// needed. Flutter reports taps in logical pixels, so this converts with
/// [MediaQuery.devicePixelRatio] before returning.
class CalibrationScreen extends StatefulWidget {
  final String title;
  final Color accent;

  /// Initial marker position, in physical pixels.
  final Offset initial;

  const CalibrationScreen({
    super.key,
    required this.title,
    required this.accent,
    required this.initial,
  });

  @override
  State<CalibrationScreen> createState() => _CalibrationScreenState();
}

class _CalibrationScreenState extends State<CalibrationScreen> {
  late Offset _logicalPos;

  @override
  void initState() {
    super.initState();
    // Devicepixelratio isn't available until the first frame binds to a
    // BuildContext with a MediaQuery, so seed with the raw value and fix
    // up in the first build via a post-frame callback isn't needed here —
    // GestureDetector taps always report logical px directly, and we only
    // need to convert on the way *out*, so just show a reasonable default
    // (centre) until [didChangeDependencies] scales the seed once.
    _logicalPos = const Offset(200, 400);
    _seeded = false;
  }

  bool _seeded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_seeded) {
      final dpr = MediaQuery.of(context).devicePixelRatio;
      _logicalPos = Offset(widget.initial.dx / dpr, widget.initial.dy / dpr);
      _seeded = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.of(context).devicePixelRatio;
    final physical = Offset(_logicalPos.dx * dpr, _logicalPos.dy * dpr);

    return Scaffold(
      backgroundColor: context.colors.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (d) => setState(() => _logicalPos = d.localPosition),
              onPanUpdate: (d) => setState(() => _logicalPos = d.localPosition),
              child: CustomPaint(
                painter: _GridPainter(context.colors.border),
                child: const SizedBox.expand(),
              ),
            ),
          ),
          IgnorePointer(
            child: AnimatedPositioned(
              duration: const Duration(milliseconds: 80),
              left: _logicalPos.dx - 28,
              top: _logicalPos.dy - 28,
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: widget.accent, width: 2.5),
                  color: widget.accent.withValues(alpha: 0.18),
                  boxShadow: [
                    BoxShadow(
                      color: widget.accent.withValues(alpha: 0.5),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Center(
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: widget.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: context.colors.surfaceRaised.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.touch_app_rounded,
                            color: widget.accent, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(widget.title,
                                  style:
                                      Theme.of(context).textTheme.titleMedium),
                              Text(
                                'Tap or drag where the ${widget.title.toLowerCase()} should touch',
                                style: const TextStyle(
                                    color: AppColors.textMuted, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: OutlinedButton.styleFrom(
                            padding:
                                const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text('Cancel'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: FilledButton(
                          onPressed: () => Navigator.of(context).pop(physical),
                          style: FilledButton.styleFrom(
                            backgroundColor: widget.accent,
                            foregroundColor: Colors.black,
                            padding:
                                const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            'Set (${physical.dx.round()}, ${physical.dy.round()})',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  final Color lineColor;
  _GridPainter(this.lineColor);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor.withValues(alpha: 0.5)
      ..strokeWidth = 1;
    const step = 48.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
