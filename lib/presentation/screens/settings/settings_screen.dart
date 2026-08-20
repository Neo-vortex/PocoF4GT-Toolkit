import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../bloc/profile/profile_bloc.dart';
import '../../../bloc/profile/profile_event.dart';
import '../../../bloc/profile/profile_state.dart';
import '../../../bloc/root_access/root_access_bloc.dart';
import '../../../bloc/root_access/root_access_event.dart';
import '../../../bloc/root_access/root_access_state.dart';
import '../../../core/led/aw22xxx_effects.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/design_tokens.dart';
import '../../shared/section_header.dart';
import '../../shared/status_chip.dart';
import 'widgets/settings_tile.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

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
                Text('Settings',
                    style: Theme.of(context).textTheme.displaySmall),
                const SizedBox(height: 2),
                Text('Timing, hardware limits & persistence',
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
              const SectionHeader(title: 'Root access'),
              BlocBuilder<RootAccessBloc, RootAccessState>(
                builder: (context, state) {
                  final granted = state.isGranted;
                  return SettingsCard(
                    child: Row(
                      children: [
                        Icon(
                          granted
                              ? Icons.verified_user_rounded
                              : Icons.gpp_bad_rounded,
                          color: granted
                              ? AppColors.neonGreen
                              : AppColors.neonRed,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            granted ? 'Root access granted' : 'Root not granted',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        StatusChip(
                          label: granted ? 'Active' : 'Denied',
                          color: granted ? AppColors.neonGreen : AppColors.neonRed,
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: () => context
                              .read<RootAccessBloc>()
                              .add(const RootAccessCheckRequested()),
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                        ),
                      ],
                    ),
                  );
                },
              ).animate().fadeIn(duration: 300.ms),

              const SectionHeader(title: 'Timing'),
              BlocBuilder<ProfileBloc, ProfileState>(
                builder: (context, state) {
                  final p = state.profile;
                  return SettingsCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.timer_outlined,
                                size: 18, color: AppColors.neonCyan),
                            const SizedBox(width: 10),
                            Text('Poll interval',
                                style: Theme.of(context).textTheme.titleMedium),
                            const Spacer(),
                            Text('${p.senseDelaySeconds}s',
                                style: const TextStyle(
                                    color: AppColors.neonCyan,
                                    fontWeight: FontWeight.w800)),
                          ],
                        ),
                        Text(
                          'How often the background service checks your '
                          'battery and notifications. Lower feels snappier, '
                          'higher is easier on your battery.',
                          style: const TextStyle(
                              color: AppColors.textMuted, fontSize: 12.5),
                        ),
                        Slider(
                          value: p.senseDelaySeconds.toDouble(),
                          min: 1,
                          max: 15,
                          divisions: 14,
                          label: '${p.senseDelaySeconds}s',
                          onChanged: (v) => context
                              .read<ProfileBloc>()
                              .add(ProfileSenseDelayChanged(v.round())),
                        ),
                      ],
                    ),
                  );
                },
              ).animate().fadeIn(delay: 60.ms, duration: 300.ms),

              const SectionHeader(
                title: 'Hardware',
                subtitle: 'These apply everywhere, across every effect and colour',
              ),
              BlocBuilder<ProfileBloc, ProfileState>(
                builder: (context, state) {
                  final p = state.profile;
                  return SettingsCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.bolt_rounded,
                                size: 18, color: AppColors.neonAmber),
                            const SizedBox(width: 10),
                            Text('Max current',
                                style: Theme.of(context).textTheme.titleMedium),
                            const Spacer(),
                            Text(AwImax.label(p.maxCurrentIndex),
                                style: const TextStyle(
                                    color: AppColors.neonAmber,
                                    fontWeight: FontWeight.w800)),
                          ],
                        ),
                        const Text(
                          'Controls how bright the LED can get. Your '
                          'phone won\'t go past 20mA no matter how high '
                          'you set this.',
                          style: TextStyle(
                              color: AppColors.textMuted, fontSize: 12.5),
                        ),
                        Slider(
                          value: p.maxCurrentIndex.toDouble(),
                          min: 0,
                          max: AwImax.maxIndex.toDouble(),
                          divisions: AwImax.maxIndex,
                          label: AwImax.label(p.maxCurrentIndex),
                          onChanged: (v) => context
                              .read<ProfileBloc>()
                              .add(ProfileMaxCurrentChanged(v.round())),
                        ),
                        const SizedBox(height: 8),
                        const Divider(),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.waves_rounded,
                                size: 18, color: AppColors.neonCyan),
                            const SizedBox(width: 10),
                            Text('Breathing speed',
                                style: Theme.of(context).textTheme.titleMedium),
                            const Spacer(),
                            Text('${p.pulseSpeedMs}ms',
                                style: const TextStyle(
                                    color: AppColors.neonCyan,
                                    fontWeight: FontWeight.w800)),
                          ],
                        ),
                        const Text(
                          'How fast Breathe and the two Music effects pulse. '
                          'Lower is faster.',
                          style: TextStyle(
                              color: AppColors.textMuted, fontSize: 12.5),
                        ),
                        Slider(
                          value: p.pulseSpeedMs.toDouble(),
                          min: 0,
                          max: 4032,
                          divisions: 63,
                          label: '${p.pulseSpeedMs}ms',
                          onChanged: (v) => context
                              .read<ProfileBloc>()
                              .add(ProfilePulseSpeedChanged(v.round())),
                        ),
                      ],
                    ),
                  );
                },
              ).animate().fadeIn(delay: 90.ms, duration: 300.ms),

              const SectionHeader(title: 'Persistence'),
              BlocBuilder<ProfileBloc, ProfileState>(
                builder: (context, state) {
                  final p = state.profile;
                  return SettingsCard(
                    child: Column(
                      children: [
                        SettingsSwitchRow(
                          icon: Icons.restart_alt_rounded,
                          color: AppColors.neonViolet,
                          title: 'Start on boot',
                          subtitle:
                              'Re-launch the daemon automatically after reboot',
                          value: p.startOnBoot,
                          onChanged: (v) => context
                              .read<ProfileBloc>()
                              .add(ProfileStartOnBootChanged(v)),
                        ),
                        const SizedBox(height: 16),
                        const Divider(),
                        const SizedBox(height: 16),
                        SettingsSwitchRow(
                          icon: Icons.speed_rounded,
                          color: AppColors.neonAmber,
                          title: 'Performance tweaks',
                          subtitle:
                              'Also apply the original module\'s I/O scheduler '
                              'and cached-process tuning on start',
                          value: p.applyPerformanceTweaks,
                          onChanged: (v) => context
                              .read<ProfileBloc>()
                              .add(ProfilePerformanceTweaksChanged(v)),
                        ),
                      ],
                    ),
                  );
                },
              ).animate().fadeIn(delay: 120.ms, duration: 300.ms),

              const SectionHeader(title: 'Danger zone'),
              SettingsCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Reset all parameters',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 4),
                    const Text(
                      'Restores every effect, colour and timing value to the '
                      'defaults from the original Magisk module.',
                      style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _confirmReset(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.neonRed,
                          side: const BorderSide(color: AppColors.neonRed),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.restore_rounded),
                        label: const Text('Reset to defaults'),
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 180.ms, duration: 300.ms),

              const SizedBox(height: 12),
              Center(
                child: Text(
                  'LED • POCO F4 GT (ingres) v1.0\n@neovortex',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textMuted.withValues(alpha: 0.7),
                    fontSize: 11.5,
                    height: 1.6,
                  ),
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }

  void _confirmReset(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset to defaults?'),
        content: const Text(
          'This overwrites all customized effects, colours and timing with '
          'the original module defaults.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.neonRed),
            onPressed: () {
              context.read<ProfileBloc>().add(const ProfileResetRequested());
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }
}
