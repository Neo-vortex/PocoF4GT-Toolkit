import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../bloc/led_test/led_test_cubit.dart';
import '../../../bloc/profile/profile_bloc.dart';
import '../../../bloc/profile/profile_event.dart';
import '../../../bloc/profile/profile_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/design_tokens.dart';
import '../../shared/color_editor.dart';
import '../../shared/led_chip_showcase.dart';
import '../../shared/section_header.dart';

/// Charging colour: what the LED shows while the phone is plugged in.
/// Embedded as one section of the consolidated LED screen.
class ChargingScreen extends StatelessWidget {
  const ChargingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        final p = state.profile;
        final color =
            Color.fromARGB(255, p.chargingR, p.chargingG, p.chargingB);
        final testCubit = context.watch<LedTestCubit>();
        final testing = testCubit.state.status == LedTestStatus.running;

        return Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: Spacing.xxl),
              decoration: BoxDecoration(
                color: c.surfaceRaised,
                borderRadius: BorderRadius.circular(Radii.xl),
              ),
              child: LedChipShowcase(color: color, active: true, size: 180),
            ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.05, end: 0),
            const SizedBox(height: Spacing.lg),
            Container(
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
                      Expanded(
                        child: Text('Enable charging colour',
                            style: Theme.of(context).textTheme.titleMedium),
                      ),
                      Switch(
                        value: p.chargingEnabled,
                        onChanged: (v) => context
                            .read<ProfileBloc>()
                            .add(ProfileChargingEnabledChanged(v)),
                      ),
                    ],
                  ),
                  const SizedBox(height: Spacing.md),
                  Divider(color: c.border),
                  const SizedBox(height: Spacing.md),
                  ColorEditor(
                    r: p.chargingR,
                    g: p.chargingG,
                    b: p.chargingB,
                    brightness: p.chargingBrightness,
                    onRChanged: (v) => context.read<ProfileBloc>().add(
                        ProfileChargingColorChanged(
                            v, p.chargingG, p.chargingB)),
                    onGChanged: (v) => context.read<ProfileBloc>().add(
                        ProfileChargingColorChanged(
                            p.chargingR, v, p.chargingB)),
                    onBChanged: (v) => context.read<ProfileBloc>().add(
                        ProfileChargingColorChanged(
                            p.chargingR, p.chargingG, v)),
                    onBrightnessChanged: (v) => context
                        .read<ProfileBloc>()
                        .add(ProfileChargingBrightnessChanged(v)),
                  ),
                  const SizedBox(height: Spacing.lg),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: testing
                          ? null
                          : () => context.read<LedTestCubit>().testColor(
                              p.chargingR, p.chargingG, p.chargingB,
                              p.chargingBrightness,
                              label: 'Charging color',
                              imaxIndex: p.maxCurrentIndex),
                      icon: testing
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2))
                          : Icon(Icons.play_arrow_rounded, color: color),
                      label:
                          Text('Test on LED', style: TextStyle(color: color)),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 80.ms, duration: 350.ms).slideY(
                begin: 0.05, end: 0),
            const SizedBox(height: Spacing.lg),
            const SectionHeader(
              title: 'Why custom colour?',
              subtitle:
                  'Charging always shows your exact colour instead of a '
                  'fixed pattern, so you can match it to anything, not '
                  'just the built-in options.',
            ),
          ],
        );
      },
    );
  }
}
