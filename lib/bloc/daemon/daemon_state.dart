import 'package:equatable/equatable.dart';

import '../../data/models/daemon_status.dart';

enum DaemonPhase { unknown, starting, stopping, running, stopped, error }

class DaemonState extends Equatable {
  final DaemonPhase phase;
  final DaemonStatus status;
  final String? errorMessage;

  const DaemonState({
    this.phase = DaemonPhase.unknown,
    this.status = DaemonStatus.stopped,
    this.errorMessage,
  });

  bool get isBusy =>
      phase == DaemonPhase.starting || phase == DaemonPhase.stopping;

  DaemonState copyWith({
    DaemonPhase? phase,
    DaemonStatus? status,
    String? errorMessage,
  }) {
    return DaemonState(
      phase: phase ?? this.phase,
      status: status ?? this.status,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [phase, status, errorMessage];
}
