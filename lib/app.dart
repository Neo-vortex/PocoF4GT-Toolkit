import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'bloc/daemon/daemon_bloc.dart';
import 'bloc/daemon/daemon_event.dart';
import 'bloc/daemon/daemon_state.dart';
import 'bloc/led_test/led_test_cubit.dart';
import 'bloc/profile/profile_bloc.dart';
import 'bloc/profile/profile_event.dart';
import 'bloc/profile/profile_state.dart';
import 'bloc/root_access/root_access_bloc.dart';
import 'bloc/root_access/root_access_event.dart';
import 'bloc/root_access/root_access_state.dart';
import 'bloc/trigger/trigger_bloc.dart';
import 'bloc/trigger_test/trigger_test_cubit.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/app_list_repository.dart';
import 'data/repositories/led_repository.dart';
import 'data/repositories/macro_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'data/repositories/trigger_repository.dart';
import 'presentation/nav/app_shell.dart';
import 'presentation/screens/root_gate/root_gate_screen.dart';

class F4GtToolkitApp extends StatelessWidget {
  const F4GtToolkitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => LedRepository()),
        RepositoryProvider(create: (_) => TriggerRepository()),
        RepositoryProvider(create: (_) => SettingsRepository()),
        RepositoryProvider(create: (_) => const MacroRepository()),
        RepositoryProvider(create: (_) => const AppListRepository()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => RootAccessBloc(
              repository: context.read<LedRepository>(),
            )..add(const RootAccessCheckRequested()),
          ),
          BlocProvider(
            create: (context) => ProfileBloc(
              repository: context.read<SettingsRepository>(),
            )..add(const ProfileLoadRequested()),
          ),
          BlocProvider(
            create: (context) => DaemonBloc(
              ledRepository: context.read<LedRepository>(),
              settingsRepository: context.read<SettingsRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) => LedTestCubit(
              repository: context.read<LedRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) => TriggerBloc(
              triggerRepository: context.read<TriggerRepository>(),
              settingsRepository: context.read<SettingsRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) => TriggerTestCubit(
              repository: context.read<TriggerRepository>(),
            ),
          ),
        ],
        child: MaterialApp(
          title: 'F4 GT Toolkit',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.system,
          home: const _RootAwareShell(),
        ),
      ),
    );
  }
}

/// Gates the whole UI behind a root-access check, and hot-applies any
/// profile edit straight to the running daemon so users see changes take
/// effect on the LED without a manual restart.
class _RootAwareShell extends StatelessWidget {
  const _RootAwareShell();

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileBloc, ProfileState>(
      listenWhen: (previous, current) =>
          previous.profile != current.profile &&
          current.status == ProfileStatus.ready,
      listener: (context, state) {
        final daemonBloc = context.read<DaemonBloc>();
        if (daemonBloc.state.phase == DaemonPhase.running) {
          daemonBloc.add(DaemonStartRequested(state.profile));
        }
      },
      child: BlocBuilder<RootAccessBloc, RootAccessState>(
        builder: (context, rootState) {
          if (!rootState.isGranted) {
            return RootGateScreen(status: rootState.status);
          }
          return const AppShell();
        },
      ),
    );
  }
}
