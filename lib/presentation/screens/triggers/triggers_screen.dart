import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../bloc/trigger/trigger_bloc.dart';
import '../../../bloc/trigger/trigger_event.dart';
import '../../../bloc/trigger/trigger_state.dart';
import '../../../bloc/trigger_test/trigger_test_cubit.dart';
import '../../../core/theme/app_colors.dart';
import '../../shared/app_bar_title.dart';
import '../../shared/section_header.dart';
import '../../shared/status_chip.dart';
import '../home/widgets/power_toggle.dart';
import '../settings/widgets/settings_tile.dart';
import 'widgets/trigger_target_card.dart';

class TriggersScreen extends StatelessWidget {
  const TriggersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        const SliverAppBar(
          pinned: false,
          floating: true,
          title: AppBarTitle(
            title: 'Triggers',
            subtitle: 'Map the shoulder triggers to on-screen taps',
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 120),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              BlocBuilder<TriggerBloc, TriggerState>(
                builder: (context, state) {
                  final running = state.daemonPhase == TriggerDaemonPhase.running;
                  return Container(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceRaised,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: (running
                                    ? AppColors.neonViolet
                                    : AppColors.textMuted)
                                .withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(Icons.sports_esports_rounded,
                              color: running
                                  ? AppColors.neonViolet
                                  : AppColors.textMuted),
                        ),
                        const SizedBox(width: 14),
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
                                label: running
                                    ? 'Watching xm_gamekey'
                                    : (state.daemonPhase ==
                                            TriggerDaemonPhase.starting
                                        ? 'Starting…'
                                        : 'Stopped'),
                                color: running
                                    ? AppColors.neonViolet
                                    : AppColors.textMuted,
                              ),
                              if (state.errorMessage != null) ...[
                                const SizedBox(height: 6),
                                Text(
                                  state.errorMessage!,
                                  style: const TextStyle(
                                      color: AppColors.danger, fontSize: 12),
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
                  );
                },
              ).animate().fadeIn(delay: 60.ms, duration: 350.ms),

              const SizedBox(height: 16),

              BlocBuilder<TriggerBloc, TriggerState>(
                builder: (context, state) {
                  final p = state.profile;
                  final bloc = context.read<TriggerBloc>();
                  final testCubit = context.watch<TriggerTestCubit>();
                  final testing =
                      testCubit.state.status == TriggerTestStatus.running;

                  return Column(
                    children: [
                      TriggerTargetCard(
                        icon: Icons.keyboard_double_arrow_left_rounded,
                        color: AppColors.neonCyan,
                        title: 'Left trigger',
                        description: 'Shoulder button on your left in landscape',
                        enabled: p.leftEnabled,
                        onEnabledChanged: (v) =>
                            bloc.add(TriggerLeftEnabledChanged(v)),
                        x: p.leftX,
                        y: p.leftY,
                        onPositionChanged: (offset) => bloc.add(
                            TriggerLeftPositionChanged(offset.dx, offset.dy)),
                        onTest: () => context
                            .read<TriggerTestCubit>()
                            .testTap(p.leftX, p.leftY, label: 'left'),
                        testing: testing && testCubit.state.label == 'left',
                      ).animate().fadeIn(delay: 100.ms, duration: 350.ms).slideY(
                          begin: 0.05, end: 0),
                      const SizedBox(height: 14),
                      TriggerTargetCard(
                        icon: Icons.keyboard_double_arrow_right_rounded,
                        color: AppColors.neonViolet,
                        title: 'Right trigger',
                        description: 'Shoulder button on your right in landscape',
                        enabled: p.rightEnabled,
                        onEnabledChanged: (v) =>
                            bloc.add(TriggerRightEnabledChanged(v)),
                        x: p.rightX,
                        y: p.rightY,
                        onPositionChanged: (offset) => bloc.add(
                            TriggerRightPositionChanged(offset.dx, offset.dy)),
                        onTest: () => context
                            .read<TriggerTestCubit>()
                            .testTap(p.rightX, p.rightY, label: 'right'),
                        testing: testing && testCubit.state.label == 'right',
                      ).animate().fadeIn(delay: 160.ms, duration: 350.ms).slideY(
                          begin: 0.05, end: 0),
                    ],
                  );
                },
              ),

              const SizedBox(height: 16),

              BlocBuilder<TriggerBloc, TriggerState>(
                builder: (context, state) {
                  return SettingsCard(
                    child: SettingsSwitchRow(
                      icon: Icons.restart_alt_rounded,
                      color: AppColors.neonAmber,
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

              const SectionHeader(
                title: 'How this works',
                subtitle:
                    'Your phone already turns trigger presses into taps for '
                    'a couple of built-in games, but regular apps aren\'t '
                    'allowed to use that system. So this watches the '
                    'trigger hardware directly with root, and taps the '
                    'screen for you wherever you calibrate it, for as long '
                    'as you hold the trigger down. One thing to know: some '
                    'games don\'t register both triggers pressed at once as '
                    'two separate touches, so it\'s most reliable one at a '
                    'time.',
              ),
            ]),
          ),
        ),
      ],
    );
  }
}
