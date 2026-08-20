import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/design_tokens.dart';
import 'color_swatch_grid.dart';
import 'rgb_slider.dart';

/// Full RGB + brightness editor: a live colour preview, three channel
/// sliders, a brightness slider and a preset swatch grid. Shared by every
/// trigger that can drive the LED's raw colour mode (charging always;
/// full charge, notification and low battery when their custom-colour
/// toggle is on).
class ColorEditor extends StatelessWidget {
  final int r;
  final int g;
  final int b;
  final int brightness;
  final ValueChanged<int> onRChanged;
  final ValueChanged<int> onGChanged;
  final ValueChanged<int> onBChanged;
  final ValueChanged<int> onBrightnessChanged;

  const ColorEditor({
    super.key,
    required this.r,
    required this.g,
    required this.b,
    required this.brightness,
    required this.onRChanged,
    required this.onGChanged,
    required this.onBChanged,
    required this.onBrightnessChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = Color.fromARGB(255, r, g, b);
    final hex = '#${r.toRadixString(16).padLeft(2, '0')}'
            '${g.toRadixString(16).padLeft(2, '0')}'
            '${b.toRadixString(16).padLeft(2, '0')}'
        .toUpperCase();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedContainer(
          duration: Motion.standard,
          height: 56,
          decoration: BoxDecoration(
            color: color.withValues(alpha: brightness / 255),
            borderRadius: BorderRadius.circular(Radii.sm),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.35 * (brightness / 255)),
                blurRadius: 20,
                spreadRadius: -4,
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            hex,
            style: TextStyle(
              fontFeatures: const [FontFeature.tabularFigures()],
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
              color: ThemeData.estimateBrightnessForColor(color) ==
                      Brightness.dark
                  ? Colors.white
                  : Colors.black,
            ),
          ),
        ),
        const SizedBox(height: Spacing.lg),
        RgbSlider(label: 'R', value: r, trackColor: LedSpectrum.red, onChanged: onRChanged),
        RgbSlider(label: 'G', value: g, trackColor: LedSpectrum.green, onChanged: onGChanged),
        RgbSlider(label: 'B', value: b, trackColor: LedSpectrum.blue, onChanged: onBChanged),
        const SizedBox(height: Spacing.xs),
        Row(
          children: [
            Text('Brightness',
                style: TextStyle(color: c.textSecondary, fontSize: 13)),
            Expanded(
              child: Slider(
                value: brightness.toDouble(),
                min: 0,
                max: 255,
                divisions: 255,
                onChanged: (v) => onBrightnessChanged(v.round()),
              ),
            ),
            SizedBox(
              width: 36,
              child: Text('$brightness',
                  textAlign: TextAlign.end,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
        const SizedBox(height: Spacing.sm),
        Text('Presets', style: TextStyle(color: c.textMuted, fontSize: 12.5)),
        const SizedBox(height: Spacing.md),
        ColorSwatchGrid(
          current: color,
          onPicked: (c) => _onSwatchPicked(c),
        ),
      ],
    );
  }

  void _onSwatchPicked(Color c) {
    onRChanged((c.r * 255).round());
    onGChanged((c.g * 255).round());
    onBChanged((c.b * 255).round());
  }
}
