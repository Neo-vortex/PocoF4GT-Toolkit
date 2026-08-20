import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../bloc/daemon/daemon_bloc.dart';
import '../../../bloc/daemon/daemon_event.dart';
import '../../../bloc/daemon/daemon_state.dart';
import '../../../bloc/profile/profile_bloc.dart';
import '../../../bloc/profile/profile_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../data/models/daemon_status.dart';
import '../../nav/app_nav.dart';
import '../../shared/led_chip_showcase.dart';
import '../../shared/status_chip.dart';
import 'widgets/live_status_row.dart';
import 'widgets/power_toggle.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Color _targetColor(LedTarget target) {
    switch (target) {
      case LedTarget.full:
        return LedSpectrum.green;
      case LedTarget.charging:
        return LedSpectrum.amber;
      case LedTarget.lowBatt:
        return LedSpectrum.red;
      case LedTarget.notif:
        return LedSpectrum.blue;
      case LedTarget.off:
      case LedTarget.unknown:
        return const Color(0xFF8B8B93);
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
        return 'Unknown';
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
              Spacing.xxl, Spacing.xl, Spacing.xxl, 0),
          sliver: SliverToBoxAdapter(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Home',
                          style: Theme.of(context).textTheme.displaySmall),
                      const SizedBox(height: 2),
                      Text('POCO F4 GT · aw22xxx',
                          style: TextStyle(color: c.textMuted, fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
              Spacing.xxl, Spacing.xxl, Spacing.xxl, 120),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              BlocBuilder<DaemonBloc, DaemonState>(
                builder: (context, daemonState) {
                  final running = daemonState.phase == DaemonPhase.running;
                  final target =
                      running ? daemonState.status.target : LedTarget.off;
                  final color = _targetColor(target);
                  final active = running && target != LedTarget.off;

                  return Container(
                    padding: const EdgeInsets.fromLTRB(
                        Spacing.xxl, Spacing.xxxl, Spacing.xxl, Spacing.xxl),
                    decoration: BoxDecoration(
                      color: c.surfaceRaised,
                      borderRadius: BorderRadius.circular(Radii.xl),
                    ),
                    child: Column(
                      children: [
                        LedChipShowcase(color: color, active: active),
                        const SizedBox(height: Spacing.xxl),
                        AnimatedDefaultTextStyle(
                          duration: Motion.standard,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall!
                              .copyWith(color: active ? c.textPrimary : c.textMuted),
                          child: Text(running
                              ? _targetLabel(target)
                              : (daemonState.phase == DaemonPhase.starting
                                  ? 'Starting…'
                                  : 'LED idle')),
                        ),
                        const SizedBox(height: Spacing.sm),
                        StatusChip(
                          icon: running
                              ? Icons.sensors_rounded
                              : Icons.sensors_off_rounded,
                          label: running
                              ? 'Watching battery & notifications'
                              : 'Background monitor stopped',
                          color: running ? c.success : c.textMuted,
                        ),
                        const SizedBox(height: Spacing.xxl),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                running
                                    ? 'The daemon is live and driving the chip automatically.'
                                    : 'Turn on to let the LED react to your device on its own.',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                            const SizedBox(width: Spacing.lg),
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
                          const SizedBox(height: Spacing.lg),
                          Text(
                            daemonState.errorMessage ?? 'Something went wrong.',
                            style: TextStyle(color: c.danger, fontSize: 12.5),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.04, end: 0),

              const SizedBox(height: Spacing.xl),

              _ShortcutRow(),

              const SizedBox(height: Spacing.xl),

              BlocBuilder<DaemonBloc, DaemonState>(
                builder: (context, state) {
                  final s = state.status;
                  final running = state.phase == DaemonPhase.running;
                  return LiveStatusRow(stats: [
                    LiveStat(
                      icon: Icons.battery_charging_full_rounded,
                      label: 'Battery',
                      value: running ? (s.battStatus ?? '—') : '—',
                      color: LedSpectrum.amber,
                    ),
                    LiveStat(
                      icon: Icons.percent_rounded,
                      label: 'Capacity',
                      value:
                          running && s.capacity != null ? '${s.capacity}%' : '—',
                      color: LedSpectrum.green,
                    ),
                    LiveStat(
                      icon: Icons.notifications_rounded,
                      label: 'Notifs',
                      value: running ? '${s.notifCount ?? 0}' : '—',
                      color: LedSpectrum.blue,
                    ),
                    LiveStat(
                      icon: Icons.smartphone_rounded,
                      label: 'Screen',
                      value:
                          running ? (s.screenOff == true ? 'Off' : 'On') : '—',
                      color: LedSpectrum.violet,
                    ),
                  ]);
                },
              ).animate().fadeIn(delay: 100.ms, duration: 400.ms),

              const SizedBox(height: Spacing.xxl),
              Center(
                child: Text(
                  'Built on @kingD2N\'s original Magisk module',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: c.textMuted, fontSize: 11.5),
                ),
              ).animate().fadeIn(delay: 200.ms, duration: 400.ms),
            ]),
          ),
        ),
      ],
    );
  }
}

class _ShortcutRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ShortcutChip(
            icon: Icons.palette_rounded,
            label: 'Colors & modes',
            onTap: () => AppNav.of(context).goTo(1),
          ),
        ),
        const SizedBox(width: Spacing.md),
        Expanded(
          child: _ShortcutChip(
            icon: Icons.sports_esports_rounded,
            label: 'Triggers',
            onTap: () => AppNav.of(context).goTo(2),
          ),
        ),
      ],
    );
  }
}

class _ShortcutChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ShortcutChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: c.surfaceRaised,
      borderRadius: BorderRadius.circular(Radii.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Radii.md),
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: Spacing.lg, vertical: Spacing.lg),
          child: Row(
            children: [
              Icon(icon, size: 18, color: c.textSecondary),
              const SizedBox(width: Spacing.sm),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.labelLarge,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(Icons.chevron_right_rounded, size: 18, color: c.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}
