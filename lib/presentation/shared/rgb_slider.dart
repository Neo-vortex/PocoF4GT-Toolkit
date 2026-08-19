import 'package:flutter/material.dart';

class RgbSlider extends StatelessWidget {
  final String label;
  final int value;
  final Color trackColor;
  final ValueChanged<int> onChanged;

  const RgbSlider({
    super.key,
    required this.label,
    required this.value,
    required this.trackColor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 18,
          child: Text(
            label,
            style: TextStyle(
              color: trackColor,
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
        ),
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: trackColor,
              thumbColor: trackColor,
              inactiveTrackColor: trackColor.withValues(alpha: 0.15),
              overlayColor: trackColor.withValues(alpha: 0.15),
              trackHeight: 6,
            ),
            child: Slider(
              value: value.toDouble(),
              min: 0,
              max: 255,
              divisions: 255,
              onChanged: (v) => onChanged(v.round()),
            ),
          ),
        ),
        SizedBox(
          width: 36,
          child: Text(
            '$value',
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          ),
        ),
      ],
    );
  }
}
