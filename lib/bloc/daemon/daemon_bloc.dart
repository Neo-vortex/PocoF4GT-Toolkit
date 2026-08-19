import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/daemon_status.dart';
import '../../data/repositories/led_repository.dart';
import '../../data/repositories/settings_repository.dart';
import 'daemon_event.dart';
import 'daemon_state.dart';

class DaemonBloc extends Bloc<DaemonEvent, DaemonState> {
  final LedRepository _ledRepository;
  final SettingsRepository _settingsRepository;
  Timer? _pollTimer;

  DaemonBloc({
    required LedRepository ledRepository,
    required SettingsRepository settingsRepository,
  })  : _ledRepository = ledRepository,
        _settingsRepository = settingsRepository,
        super(const DaemonState()) {
    on<DaemonStartRequested>(_onStart);
    on<DaemonStopRequested>(_onStop);
    on<DaemonStatusPolled>(_onPoll);

    _pollTimer = Timer.periodic(
      const Duration(seconds: 2),
      (_) => add(const DaemonStatusPolled()),
    );
    add(const DaemonStatusPolled());
  }

  Future<void> _onStart(
    DaemonStartRequested event,
    Emitter<DaemonState> emit,
  ) async {
    emit(state.copyWith(phase: DaemonPhase.starting));
    final ok = await _ledRepository.start(event.profile);
    if (!ok) {
      emit(state.copyWith(
        phase: DaemonPhase.error,
        errorMessage: 'Failed to start the LED daemon. Check root access.',
      ));
      return;
    }
    await _settingsRepository.setDaemonWasRunning(true);
    final status = await _ledRepository.pollStatus();
    emit(state.copyWith(
      phase: status.running ? DaemonPhase.running : DaemonPhase.error,
      status: status,
    ));
  }

  Future<void> _onStop(
    DaemonStopRequested event,
    Emitter<DaemonState> emit,
  ) async {
    emit(state.copyWith(phase: DaemonPhase.stopping));
    await _ledRepository.stop();
    await _settingsRepository.setDaemonWasRunning(false);
    emit(state.copyWith(phase: DaemonPhase.stopped, status: DaemonStatus.stopped));
  }

  Future<void> _onPoll(
    DaemonStatusPolled event,
    Emitter<DaemonState> emit,
  ) async {
    if (state.isBusy) return;
    final status = await _ledRepository.pollStatus();
    emit(state.copyWith(
      phase: status.running ? DaemonPhase.running : DaemonPhase.stopped,
      status: status,
    ));
  }

  @override
  Future<void> close() {
    _pollTimer?.cancel();
    return super.close();
  }
}
