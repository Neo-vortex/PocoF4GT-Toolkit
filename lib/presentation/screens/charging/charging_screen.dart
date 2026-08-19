import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../bloc/led_test/led_test_cubit.dart';
import '../../../bloc/profile/profile_bloc.dart';
import '../../../bloc/profile/profile_event.dart';
import '../../../bloc/profile/profile_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../shared/app_bar_title.dart';
import '../../shared/color_editor.dart';
import '../../shared/led_chip_showcase.dart';
import '../../shared/section_header.dart';

class ChargingScreen extends StatelessWidget {
  const ChargingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        const SliverAppBar(
          pinned: false,
          floating: true,
          title: AppBarTitle(
            title: 'Charging',
            subtitle: 'Custom colour while the battery is charging',
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 120),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              BlocBuilder<ProfileBloc, ProfileState>(
                builder: (context, state) {
                  final p = state.profile;
                  final color = Color.fromARGB(
                      255, p.chargingR, p.chargingG, p.chargingB);
                  final testCubit = context.watch<LedTestCubit>();
                  final testing =
                      testCubit.state.status == LedTestStatus.running;

                  return Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 28),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceRaised,
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                              color: color.withValues(alpha: 0.35)),
                        ),
                        child: Column(
                          children: [
                            LedChipShowcase(color: color, active: true),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 12,
                                  height: 12,
                                  margin: const EdgeInsets.only(right: 8),
                                  decoration: BoxDecoration(
                                    color: color,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                Text(
                                  '#${p.chargingR.toRadixString(16).padLeft(2, '0')}'
                                          '${p.chargingG.toRadixString(16).padLeft(2, '0')}'
                                          '${p.chargingB.toRadixString(16).padLeft(2, '0')}'
                                      .toUpperCase(),
                                  style: const TextStyle(
                                    fontFeatures: [FontFeature.tabularFigures()],
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.05, end: 0),

                      const SizedBox(height: 16),

                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceRaised,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text('Enable charging colour',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium),
                                ),
                                Switch(
                                  value: p.chargingEnabled,
                                  onChanged: (v) => context
                                      .read<ProfileBloc>()
                                      .add(ProfileChargingEnabledChanged(v)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            const Divider(),
                            const SizedBox(height: 12),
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
                            const SizedBox(height: 16),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                onPressed: testing
                                    ? null
                                    : () => context
                                        .read<LedTestCubit>()
                                        .testColor(
                                            p.chargingR,
                                            p.chargingG,
                                            p.chargingB,
                                            p.chargingBrightness,
                                            label: 'Charging color',
                                            imaxIndex: p.maxCurrentIndex),
                                icon: testing
                                    ? const SizedBox(
                                        width: 14,
                                        height: 14,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2))
                                    : Icon(Icons.play_arrow_rounded,
                                        color: color),
                                label: Text('Test on LED',
                                    style: TextStyle(color: color)),
                              ),
                            ),
                          ],
                        ),
                      ).animate().fadeIn(delay: 80.ms, duration: 350.ms).slideY(
                          begin: 0.05, end: 0),
                    ],
                  );
                },
              ),
              const SectionHeader(
                title: 'Why custom colour?',
                subtitle:
                    'Charging always shows your exact colour instead of a '
                    'fixed pattern, so you can match it to anything, not '
                    'just the built-in options.',
              ),
            ]),
          ),
        ),
      ],
    );
  }
}
