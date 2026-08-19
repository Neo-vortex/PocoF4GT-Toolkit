import 'package:equatable/equatable.dart';

import '../../data/models/trigger_daemon_status.dart';
import '../../data/models/trigger_profile.dart';

enum TriggerProfileStatus { loading, ready }

enum TriggerDaemonPhase { unknown, starting, stopping, running, stopped, error }

class TriggerState extends Equatable {
  final TriggerProfileStatus profileStatus;
  final TriggerProfile profile;
  final TriggerDaemonPhase daemonPhase;
  final TriggerDaemonStatus daemonStatus;
  final String? errorMessage;

  const TriggerState({
    this.profileStatus = TriggerProfileStatus.loading,
    this.profile = TriggerProfile.defaults,
    this.daemonPhase = TriggerDaemonPhase.unknown,
    this.daemonStatus = TriggerDaemonStatus.stopped,
    this.errorMessage,
  });

  bool get isBusy =>
      daemonPhase == TriggerDaemonPhase.starting ||
      daemonPhase == TriggerDaemonPhase.stopping;

  TriggerState copyWith({
    TriggerProfileStatus? profileStatus,
    TriggerProfile? profile,
    TriggerDaemonPhase? daemonPhase,
    TriggerDaemonStatus? daemonStatus,
    String? errorMessage,
  }) {
    return TriggerState(
      profileStatus: profileStatus ?? this.profileStatus,
      profile: profile ?? this.profile,
      daemonPhase: daemonPhase ?? this.daemonPhase,
      daemonStatus: daemonStatus ?? this.daemonStatus,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props =>
      [profileStatus, profile, daemonPhase, daemonStatus, errorMessage];
}
