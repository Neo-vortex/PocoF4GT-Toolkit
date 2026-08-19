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
import '../../shared/color_mode_toggle.dart';
import '../../shared/section_header.dart';
import 'widgets/effect_index_picker.dart';
import 'widgets/trigger_card.dart';

class EffectsScreen extends StatelessWidget {
  const EffectsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        const SliverAppBar(
          pinned: false,
          floating: true,
          title: AppBarTitle(
            title: 'Effects',
            subtitle: 'Firmware effect or custom colour, per LED state',
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 120),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              BlocBuilder<ProfileBloc, ProfileState>(
                builder: (context, state) {
                  final p = state.profile;
                  final testCubit = context.watch<LedTestCubit>();
                  final testing =
                      testCubit.state.status == LedTestStatus.running;
                  final bloc = context.read<ProfileBloc>();
                  final test = context.read<LedTestCubit>();

                  return Column(
                    children: [
                      TriggerCard(
                        icon: Icons.battery_full_rounded,
                        color: AppColors.neonGreen,
                        title: 'Full charge',
                        description: 'When your battery hits 100% or reports Full',
                        enabled: p.fullEnabled,
                        onEnabledChanged: (v) =>
                            bloc.add(ProfileFullEnabledChanged(v)),
                        onTest: () => p.fullUseCustomColor
                            ? test.testColor(p.fullR, p.fullG, p.fullB,
                                p.fullBrightness,
                                label: 'Full charge',
                                imaxIndex: p.maxCurrentIndex)
                            : test.testEffect(p.fullEffect,
                                label: 'Full charge',
                                r: p.fullR,
                                g: p.fullG,
                                b: p.fullB,
                                brightness: p.fullBrightness,
                                imaxIndex: p.maxCurrentIndex,
                                pulseSpeedMs: p.pulseSpeedMs),
                        testing: testing && testCubit.state.label == 'Full charge',
                        body: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _ModeRow(
                              accent: AppColors.neonGreen,
                              useCustomColor: p.fullUseCustomColor,
                              onChanged: (v) =>
                                  bloc.add(ProfileFullColorModeChanged(v)),
                            ),
                            const SizedBox(height: 12),
                            if (p.fullUseCustomColor)
                              ColorEditor(
                                r: p.fullR,
                                g: p.fullG,
                                b: p.fullB,
                                brightness: p.fullBrightness,
                                onRChanged: (v) => bloc.add(
                                    ProfileFullColorChanged(v, p.fullG, p.fullB)),
                                onGChanged: (v) => bloc.add(
                                    ProfileFullColorChanged(p.fullR, v, p.fullB)),
                                onBChanged: (v) => bloc.add(
                                    ProfileFullColorChanged(p.fullR, p.fullG, v)),
                                onBrightnessChanged: (v) =>
                                    bloc.add(ProfileFullBrightnessChanged(v)),
                              )
                            else
                              EffectPicker(
                                value: p.fullEffect,
                                color: AppColors.neonGreen,
                                onChanged: (v) =>
                                    bloc.add(ProfileFullEffectChanged(v)),
                              ),
                          ],
                        ),
                      ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.05, end: 0),
                      const SizedBox(height: 14),
                      TriggerCard(
                        icon: Icons.notifications_active_rounded,
                        color: AppColors.neonBlue,
                        title: 'Notification',
                        description: 'You\'ve got an unread notification',
                        enabled: p.notifEnabled,
                        onEnabledChanged: (v) =>
                            bloc.add(ProfileNotifEnabledChanged(v)),
                        onTest: () => p.notifUseCustomColor
                            ? test.testColor(p.notifR, p.notifG, p.notifB,
                                p.notifBrightness,
                                label: 'Notification',
                                imaxIndex: p.maxCurrentIndex)
                            : test.testEffect(p.notifEffect,
                                label: 'Notification',
                                r: p.notifR,
                                g: p.notifG,
                                b: p.notifB,
                                brightness: p.notifBrightness,
                                imaxIndex: p.maxCurrentIndex,
                                pulseSpeedMs: p.pulseSpeedMs),
                        testing:
                            testing && testCubit.state.label == 'Notification',
                        body: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _ModeRow(
                              accent: AppColors.neonBlue,
                              useCustomColor: p.notifUseCustomColor,
                              onChanged: (v) =>
                                  bloc.add(ProfileNotifColorModeChanged(v)),
                            ),
                            const SizedBox(height: 12),
                            if (p.notifUseCustomColor)
                              ColorEditor(
                                r: p.notifR,
                                g: p.notifG,
                                b: p.notifB,
                                brightness: p.notifBrightness,
                                onRChanged: (v) => bloc.add(ProfileNotifColorChanged(
                                    v, p.notifG, p.notifB)),
                                onGChanged: (v) => bloc.add(ProfileNotifColorChanged(
                                    p.notifR, v, p.notifB)),
                                onBChanged: (v) => bloc.add(ProfileNotifColorChanged(
                                    p.notifR, p.notifG, v)),
                                onBrightnessChanged: (v) =>
                                    bloc.add(ProfileNotifBrightnessChanged(v)),
                              )
                            else
                              EffectPicker(
                                value: p.notifEffect,
                                color: AppColors.neonBlue,
                                onChanged: (v) =>
                                    bloc.add(ProfileNotifEffectChanged(v)),
                              ),
                            const SizedBox(height: 4),
                            _InlineToggle(
                              label: 'Only while screen is off',
                              value: p.notifOnlyWhenScreenOff,
                              color: AppColors.neonBlue,
                              onChanged: (v) => bloc
                                  .add(ProfileNotifOnlyScreenOffChanged(v)),
                            ),
                          ],
                        ),
                      ).animate().fadeIn(delay: 60.ms, duration: 350.ms).slideY(
                          begin: 0.05, end: 0),
                      const SizedBox(height: 14),
                      TriggerCard(
                        icon: Icons.battery_alert_rounded,
                        color: AppColors.neonRed,
                        title: 'Low battery',
                        description:
                            'Battery drops to or below your threshold',
                        enabled: p.lowBattEnabled,
                        onEnabledChanged: (v) =>
                            bloc.add(ProfileLowBattEnabledChanged(v)),
                        onTest: () => p.lowBattUseCustomColor
                            ? test.testColor(p.lowBattR, p.lowBattG, p.lowBattB,
                                p.lowBattBrightness,
                                label: 'Low battery',
                                imaxIndex: p.maxCurrentIndex)
                            : test.testEffect(p.lowBattEffect,
                                label: 'Low battery',
                                r: p.lowBattR,
                                g: p.lowBattG,
                                b: p.lowBattB,
                                brightness: p.lowBattBrightness,
                                imaxIndex: p.maxCurrentIndex,
                                pulseSpeedMs: p.pulseSpeedMs),
                        testing:
                            testing && testCubit.state.label == 'Low battery',
                        body: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _ModeRow(
                              accent: AppColors.neonRed,
                              useCustomColor: p.lowBattUseCustomColor,
                              onChanged: (v) =>
                                  bloc.add(ProfileLowBattColorModeChanged(v)),
                            ),
                            const SizedBox(height: 12),
                            if (p.lowBattUseCustomColor)
                              ColorEditor(
                                r: p.lowBattR,
                                g: p.lowBattG,
                                b: p.lowBattB,
                                brightness: p.lowBattBrightness,
                                onRChanged: (v) => bloc.add(
                                    ProfileLowBattColorChanged(
                                        v, p.lowBattG, p.lowBattB)),
                                onGChanged: (v) => bloc.add(
                                    ProfileLowBattColorChanged(
                                        p.lowBattR, v, p.lowBattB)),
                                onBChanged: (v) => bloc.add(
                                    ProfileLowBattColorChanged(
                                        p.lowBattR, p.lowBattG, v)),
                                onBrightnessChanged: (v) => bloc
                                    .add(ProfileLowBattBrightnessChanged(v)),
                              )
                            else
                              EffectPicker(
                                value: p.lowBattEffect,
                                color: AppColors.neonRed,
                                onChanged: (v) =>
                                    bloc.add(ProfileLowBattEffectChanged(v)),
                              ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                const Text(
                                  'Threshold',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 13,
                                  ),
                                ),
                                Expanded(
                                  child: SliderTheme(
                                    data: SliderTheme.of(context).copyWith(
                                      activeTrackColor: AppColors.neonRed,
                                      thumbColor: AppColors.neonRed,
                                      trackHeight: 4,
                                    ),
                                    child: Slider(
                                      value: p.lowBattThreshold.toDouble(),
                                      min: 1,
                                      max: 50,
                                      divisions: 49,
                                      label: '${p.lowBattThreshold}%',
                                      onChanged: (v) => bloc.add(
                                          ProfileLowBattThresholdChanged(
                                              v.round())),
                                    ),
                                  ),
                                ),
                                Text(
                                  '${p.lowBattThreshold}%',
                                  style: const TextStyle(
                                    color: AppColors.neonRed,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ).animate().fadeIn(delay: 120.ms, duration: 350.ms).slideY(
                          begin: 0.05, end: 0),
                    ],
                  );
                },
              ),
              const SectionHeader(
                title: 'Effect vs. custom colour',
                subtitle:
                    'Effect plays one of the built-in patterns from your '
                    'phone, and the Music ones pulse along with audio. '
                    'Color skips all that and lets you pick any shade you '
                    'like. Hit Test to preview whichever one you\'re using. '
                    'You\'ll find breathing speed and max brightness under '
                    'Settings > Hardware.',
              ),
            ]),
          ),
        ),
      ],
    );
  }
}

class _ModeRow extends StatelessWidget {
  final Color accent;
  final bool useCustomColor;
  final ValueChanged<bool> onChanged;

  const _ModeRow({
    required this.accent,
    required this.useCustomColor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Text(
          'Mode',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        const Spacer(),
        ColorModeToggle(
          useCustomColor: useCustomColor,
          accent: accent,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _InlineToggle extends StatelessWidget {
  final String label;
  final bool value;
  final Color color;
  final ValueChanged<bool> onChanged;

  const _InlineToggle({
    required this.label,
    required this.value,
    required this.color,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
        ),
        Switch(value: value, onChanged: onChanged),
      ],
    );
  }
}
