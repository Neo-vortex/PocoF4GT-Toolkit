import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import 'color_swatch_grid.dart';
import 'rgb_slider.dart';

/// Full RGB + brightness editor: three channel sliders, a brightness
/// slider and a preset swatch grid. Shared by every trigger that can
/// drive the LED's raw colour mode (charging always; full charge,
/// notification and low battery when their custom-colour toggle is on).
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
    final color = Color.fromARGB(255, r, g, b);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RgbSlider(label: 'R', value: r, trackColor: AppColors.neonRed, onChanged: onRChanged),
        RgbSlider(label: 'G', value: g, trackColor: AppColors.neonGreen, onChanged: onGChanged),
        RgbSlider(label: 'B', value: b, trackColor: AppColors.neonBlue, onChanged: onBChanged),
        const SizedBox(height: 4),
        Row(
          children: [
            const Text('Brightness',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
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
        const SizedBox(height: 8),
        const Text('Presets',
            style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
        const SizedBox(height: 10),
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
