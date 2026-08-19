import 'package:equatable/equatable.dart';

import '../../data/models/led_profile.dart';

enum ProfileStatus { loading, ready }

class ProfileState extends Equatable {
  final ProfileStatus status;
  final LedProfile profile;

  const ProfileState({
    this.status = ProfileStatus.loading,
    this.profile = LedProfile.defaults,
  });

  ProfileState copyWith({ProfileStatus? status, LedProfile? profile}) {
    return ProfileState(
      status: status ?? this.status,
      profile: profile ?? this.profile,
    );
  }

  @override
  List<Object?> get props => [status, profile];
}
