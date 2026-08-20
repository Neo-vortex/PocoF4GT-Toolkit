import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/trigger_daemon_status.dart';
import '../../data/models/trigger_profile.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/repositories/trigger_repository.dart';
import 'trigger_event.dart';
import 'trigger_state.dart';

/// Owns both the trigger profile (persisted settings) and the daemon
/// lifecycle in one bloc — unlike LED's split Profile/Daemon blocs, since
/// triggers only have one screen's worth of settings, one bloc is enough.
/// Any profile edit while the daemon is running hot-restarts it so
/// coordinate/enable changes take effect immediately.
class TriggerBloc extends Bloc<TriggerEvent, TriggerState> {
  final TriggerRepository _triggerRepository;
  final SettingsRepository _settingsRepository;
  Timer? _pollTimer;

  TriggerBloc({
    required TriggerRepository triggerRepository,
    required SettingsRepository settingsRepository,
  })  : _triggerRepository = triggerRepository,
        _settingsRepository = settingsRepository,
        super(const TriggerState()) {
    on<TriggerLoadRequested>(_onLoad);
    on<TriggerResetRequested>(
        (e, emit) => _applyProfile(emit, (_) => TriggerProfile.defaults));

    on<TriggerSideEnabledChanged>((e, emit) => _applyProfile(
        emit,
        (p) => p.withSide(e.isLeft, (s) => s.copyWith(enabled: e.value))));
    on<TriggerSideModeChanged>((e, emit) => _applyProfile(
        emit, (p) => p.withSide(e.isLeft, (s) => s.copyWith(mode: e.mode))));
    on<TriggerActionSet>((e, emit) => _applyProfile(
        emit,
        (p) => p.withSide(
            e.isLeft, (s) => s.withAction(e.slot, e.action))));
    on<TriggerStartOnBootChanged>((e, emit) =>
        _applyProfile(emit, (p) => p.copyWith(startOnBoot: e.value)));

    on<TriggerStartRequested>(_onStart);
    on<TriggerStopRequested>(_onStop);
    on<TriggerStatusPolled>(_onPoll);

    _pollTimer = Timer.periodic(
      const Duration(seconds: 2),
      (_) => add(const TriggerStatusPolled()),
    );
    add(const TriggerLoadRequested());
    add(const TriggerStatusPolled());
  }

  Future<void> _onLoad(
    TriggerLoadRequested event,
    Emitter<TriggerState> emit,
  ) async {
    final profile = await _settingsRepository.loadTriggerProfile();
    emit(state.copyWith(
      profileStatus: TriggerProfileStatus.ready,
      profile: profile,
    ));
  }

  Future<void> _applyProfile(
    Emitter<TriggerState> emit,
    TriggerProfile Function(TriggerProfile current) transform,
  ) async {
    final updated = transform(state.profile);
    emit(state.copyWith(
      profileStatus: TriggerProfileStatus.ready,
      profile: updated,
    ));
    await _settingsRepository.saveTriggerProfile(updated);
    if (state.daemonPhase == TriggerDaemonPhase.running) {
      emit(state.copyWith(daemonPhase: TriggerDaemonPhase.starting));
      await _startAndRefresh(emit, updated);
    }
  }

  Future<void> _onStart(
    TriggerStartRequested event,
    Emitter<TriggerState> emit,
  ) async {
    emit(state.copyWith(daemonPhase: TriggerDaemonPhase.starting));
    await _startAndRefresh(emit, state.profile);
  }

  /// Starts (or restarts, for a hot-reload after an edit) the daemon, then
  /// polls real status rather than assuming the shell command's own exit
  /// code tells the whole story — the daemon runs detached in the
  /// background, so "the `start` command didn't fail" and "the daemon is
  /// actually up and watching the right device" are genuinely different
  /// things.
  Future<void> _startAndRefresh(
    Emitter<TriggerState> emit,
    TriggerProfile profile,
  ) async {
    final ok = await _triggerRepository.start(profile);
    if (!ok) {
      emit(state.copyWith(
        daemonPhase: TriggerDaemonPhase.error,
        errorMessage: 'Failed to start the trigger daemon. Check root access.',
      ));
      return;
    }
    await _settingsRepository.setTriggerDaemonWasRunning(true);
    final status = await _triggerRepository.pollStatus();
    emit(state.copyWith(
      daemonPhase:
          status.running ? TriggerDaemonPhase.running : TriggerDaemonPhase.error,
      daemonStatus: status,
      errorMessage: (!status.running || status.deviceFound)
          ? null
          : 'xm_gamekey input device not found on this kernel.',
    ));
  }

  Future<void> _onStop(
    TriggerStopRequested event,
    Emitter<TriggerState> emit,
  ) async {
    emit(state.copyWith(daemonPhase: TriggerDaemonPhase.stopping));
    // [TriggerRepository.stop] checks the killed PID is actually gone
    // before its own pidfile cleanup destroys the only record of what
    // that PID was, so its result here is trustworthy — if the kill
    // genuinely failed, say so instead of quietly claiming "stopped"
    // while the daemon keeps firing in the background.
    final ok = await _triggerRepository.stop();
    await _settingsRepository.setTriggerDaemonWasRunning(false);
    emit(state.copyWith(
      daemonPhase: ok ? TriggerDaemonPhase.stopped : TriggerDaemonPhase.error,
      daemonStatus: TriggerDaemonStatus.stopped,
      errorMessage:
          ok ? null : 'Couldn\'t fully stop the trigger daemon — try again.',
    ));
  }

  Future<void> _onPoll(
    TriggerStatusPolled event,
    Emitter<TriggerState> emit,
  ) async {
    if (state.isBusy) return;
    final status = await _triggerRepository.pollStatus();
    emit(state.copyWith(
      daemonPhase: status.running
          ? TriggerDaemonPhase.running
          : TriggerDaemonPhase.stopped,
      daemonStatus: status,
    ));
  }

  @override
  Future<void> close() {
    _pollTimer?.cancel();
    return super.close();
  }
}
