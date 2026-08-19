import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../bloc/daemon/daemon_bloc.dart';
import '../../../bloc/daemon/daemon_event.dart';
import '../../../bloc/daemon/daemon_state.dart';
import '../../../bloc/profile/profile_bloc.dart';
import '../../../bloc/profile/profile_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/daemon_status.dart';
import '../../shared/app_bar_title.dart';
import '../../shared/led_chip_showcase.dart';
import '../../shared/section_header.dart';
import '../../shared/status_chip.dart';
import 'widgets/power_toggle.dart';
import 'widgets/stat_tile.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Color _targetColor(LedTarget target) {
    switch (target) {
      case LedTarget.full:
        return AppColors.neonGreen;
      case LedTarget.charging:
        return AppColors.neonAmber;
      case LedTarget.lowBatt:
        return AppColors.neonRed;
      case LedTarget.notif:
        return AppColors.neonBlue;
      case LedTarget.off:
      case LedTarget.unknown:
        return AppColors.textMuted;
    }
  }

  String _targetLabel(LedTarget target) {
    switch (target) {
      case LedTarget.full:
        return 'Full charge';
      case LedTarget.charging:
        return 'Charging';
      case LedTarget.lowBatt:
        return 'Low battery';
      case LedTarget.notif:
        return 'Notification';
      case LedTarget.off:
        return 'Idle';
      case LedTarget.unknown:
        return '—';
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        const SliverAppBar(
          pinned: false,
          floating: true,
          title: AppBarTitle(title: 'LED Control', subtitle: 'POCO F4 GT · aw22xxx'),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 120),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              BlocBuilder<DaemonBloc, DaemonState>(
                builder: (context, daemonState) {
                  final running = daemonState.phase == DaemonPhase.running;
                  final target = running
                      ? daemonState.status.target
                      : LedTarget.off;
                  final color = _targetColor(target);

                  return Container(
                    padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceRaised,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        LedChipShowcase(
                          color: color,
                          active: running && target != LedTarget.off,
                        ),
                        const SizedBox(height: 20),
                        StatusChip(
                          label: running
                              ? _targetLabel(target)
                              : (daemonState.phase == DaemonPhase.starting
                                  ? 'Starting…'
                                  : 'Daemon stopped'),
                          color: running ? color : AppColors.textMuted,
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Background monitor',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  running
                                      ? 'Watching battery & notifications'
                                      : 'Tap to start watching your device',
                                  style: const TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                            BlocBuilder<ProfileBloc, ProfileState>(
                              builder: (context, profileState) {
                                return PowerToggle(
                                  on: running,
                                  busy: daemonState.isBusy,
                                  onChanged: (value) {
                                    final bloc = context.read<DaemonBloc>();
                                    if (value) {
                                      bloc.add(DaemonStartRequested(
                                          profileState.profile));
                                    } else {
                                      bloc.add(const DaemonStopRequested());
                                    }
                                  },
                                );
                              },
                            ),
                          ],
                        ),
                        if (daemonState.phase == DaemonPhase.error) ...[
                          const SizedBox(height: 16),
                          Text(
                            daemonState.errorMessage ?? 'Something went wrong.',
                            style: const TextStyle(
                              color: AppColors.danger,
                              fontSize: 12.5,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.04, end: 0),

              const SectionHeader(
                title: 'Live status',
                subtitle: 'What the background service is seeing right now',
              ),
              BlocBuilder<DaemonBloc, DaemonState>(
                builder: (context, state) {
                  final s = state.status;
                  final running = state.phase == DaemonPhase.running;
                  return GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.35,
                    children: [
                      StatTile(
                        icon: Icons.battery_charging_full_rounded,
                        label: 'Battery',
                        value: running ? (s.battStatus ?? '—') : '—',
                        color: AppColors.neonAmber,
                      ),
                      StatTile(
                        icon: Icons.percent_rounded,
                        label: 'Capacity',
                        value: running && s.capacity != null
                            ? '${s.capacity}%'
                            : '—',
                        color: AppColors.neonGreen,
                      ),
                      StatTile(
                        icon: Icons.notifications_rounded,
                        label: 'Notifications',
                        value: running ? '${s.notifCount ?? 0}' : '—',
                        color: AppColors.neonBlue,
                      ),
                      StatTile(
                        icon: Icons.smartphone_rounded,
                        label: 'Screen',
                        value: running
                            ? (s.screenOff == true ? 'Off' : 'On')
                            : '—',
                        color: AppColors.neonViolet,
                      ),
                    ],
                  );
                },
              ).animate().fadeIn(delay: 100.ms, duration: 400.ms),

              const SizedBox(height: 8),
              Center(
                child: Text(
                  'LED · POCO F4 GT (ingres)\nby @neovortex',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textMuted.withValues(alpha: 0.7),
                    fontSize: 11.5,
                    height: 1.6,
                  ),
                ),
              ).animate().fadeIn(delay: 200.ms, duration: 400.ms),
            ]),
          ),
        ),
      ],
    );
  }
}
