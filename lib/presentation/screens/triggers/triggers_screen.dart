import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../bloc/trigger/trigger_bloc.dart';
import '../../../bloc/trigger/trigger_event.dart';
import '../../../bloc/trigger/trigger_state.dart';
import '../../../bloc/trigger_test/trigger_test_cubit.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/design_tokens.dart';
import '../../shared/section_header.dart';
import '../../shared/status_chip.dart';
import '../home/widgets/power_toggle.dart';
import '../settings/widgets/settings_tile.dart';
import 'widgets/phone_trigger_diagram.dart';
import 'widgets/trigger_target_card.dart';

class TriggersScreen extends StatelessWidget {
  const TriggersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
              Spacing.xxl, Spacing.xl, Spacing.xxl, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Triggers',
                    style: Theme.of(context).textTheme.displaySmall),
                const SizedBox(height: 2),
                Text('Map the shoulder buttons to on-screen taps',
                    style: TextStyle(color: c.textMuted, fontSize: 13)),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
              Spacing.xxl, Spacing.xl, Spacing.xxl, 120),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              BlocBuilder<TriggerBloc, TriggerState>(
                builder: (context, state) {
                  final running =
                      state.daemonPhase == TriggerDaemonPhase.running;
                  return Container(
                    padding: const EdgeInsets.all(Spacing.xl),
                    decoration: BoxDecoration(
                      color: c.surfaceRaised,
                      borderRadius: BorderRadius.circular(Radii.xl),
                    ),
                    child: Column(
                      children: [
                        PhoneTriggerDiagram(
                          leftActive: running && state.profile.left.enabled,
                          rightActive: running && state.profile.right.enabled,
                          leftColor: LedSpectrum.cyan,
                          rightColor: LedSpectrum.violet,
                        ),
                        const SizedBox(height: Spacing.xl),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Trigger watcher',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium),
                                  const SizedBox(height: 4),
                                  StatusChip(
                                    icon: running
                                        ? Icons.sensors_rounded
                                        : Icons.sensors_off_rounded,
                                    label: running
                                        ? 'Watching xm_gamekey'
                                        : (state.daemonPhase ==
                                                TriggerDaemonPhase.starting
                                            ? 'Starting…'
                                            : 'Stopped'),
                                    color: running
                                        ? LedSpectrum.violet
                                        : c.textMuted,
                                  ),
                                  if (state.errorMessage != null) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      state.errorMessage!,
                                      style: TextStyle(
                                          color: c.danger, fontSize: 12),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            PowerToggle(
                              on: running,
                              busy: state.isBusy,
                              onChanged: (value) {
                                final bloc = context.read<TriggerBloc>();
                                if (value) {
                                  bloc.add(const TriggerStartRequested());
                                } else {
                                  bloc.add(const TriggerStopRequested());
                                }
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ).animate().fadeIn(delay: 60.ms, duration: 350.ms),

              const SizedBox(height: Spacing.xl),

              BlocBuilder<TriggerBloc, TriggerState>(
                builder: (context, state) {
                  final p = state.profile;
                  final bloc = context.read<TriggerBloc>();
                  final testCubit = context.watch<TriggerTestCubit>();
                  final activeTestKey =
                      testCubit.state.status == TriggerTestStatus.running
                          ? testCubit.state.label
                          : null;

                  return Column(
                    children: [
                      TriggerTargetCard(
                        icon: Icons.keyboard_double_arrow_left_rounded,
                        color: LedSpectrum.cyan,
                        title: 'Left trigger',
                        description: 'Shoulder button on your left in landscape',
                        config: p.left,
                        activeTestKey: activeTestKey,
                        onEnabledChanged: (v) =>
                            bloc.add(TriggerSideEnabledChanged(true, v)),
                        onModeChanged: (m) =>
                            bloc.add(TriggerSideModeChanged(true, m)),
                        onActionChanged: (slot, action) =>
                            bloc.add(TriggerActionSet(true, slot, action)),
                        onTest: (action, key) => context
                            .read<TriggerTestCubit>()
                            .testAction(action, label: key),
                      ).animate().fadeIn(delay: 100.ms, duration: 350.ms).slideY(
                          begin: 0.05, end: 0),
                      const SizedBox(height: Spacing.md),
                      TriggerTargetCard(
                        icon: Icons.keyboard_double_arrow_right_rounded,
                        color: LedSpectrum.violet,
                        title: 'Right trigger',
                        description: 'Shoulder button on your right in landscape',
                        config: p.right,
                        activeTestKey: activeTestKey,
                        onEnabledChanged: (v) =>
                            bloc.add(TriggerSideEnabledChanged(false, v)),
                        onModeChanged: (m) =>
                            bloc.add(TriggerSideModeChanged(false, m)),
                        onActionChanged: (slot, action) =>
                            bloc.add(TriggerActionSet(false, slot, action)),
                        onTest: (action, key) => context
                            .read<TriggerTestCubit>()
                            .testAction(action, label: key),
                      ).animate().fadeIn(delay: 160.ms, duration: 350.ms).slideY(
                          begin: 0.05, end: 0),
                    ],
                  );
                },
              ),

              const SizedBox(height: Spacing.xl),

              BlocBuilder<TriggerBloc, TriggerState>(
                builder: (context, state) {
                  return SettingsCard(
                    child: SettingsSwitchRow(
                      icon: Icons.restart_alt_rounded,
                      color: LedSpectrum.amber,
                      title: 'Start on boot',
                      subtitle: 'Re-launch the trigger watcher after reboot',
                      value: state.profile.startOnBoot,
                      onChanged: (v) => context
                          .read<TriggerBloc>()
                          .add(TriggerStartOnBootChanged(v)),
                    ),
                  );
                },
              ).animate().fadeIn(delay: 200.ms, duration: 300.ms),

              const SizedBox(height: Spacing.lg),

              const SectionHeader(
                title: 'How this works',
                subtitle:
                    'Your phone already turns trigger presses into taps for '
                    'a couple of built-in games, but regular apps aren\'t '
                    'allowed to use that system. So this watches the '
                    'trigger hardware directly with root instead. Direct '
                    'mode holds a touch down for as long as you hold the '
                    'button, same as before. Gestures mode splits one '
                    'button into a tap, a long-press and a double-press, '
                    'each bound to its own action, but needs a brief pause '
                    'after release to tell a tap from a double-press, so '
                    'it trades a little speed for more control. One thing '
                    'to know either way: some games don\'t register both '
                    'triggers pressed at once as two separate touches, so '
                    'it\'s most reliable one at a time.',
              ),
            ]),
          ),
        ),
      ],
    );
  }
}
