import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/led_profile.dart';
import '../../data/repositories/settings_repository.dart';
import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final SettingsRepository _repository;

  ProfileBloc({required SettingsRepository repository})
      : _repository = repository,
        super(const ProfileState()) {
    on<ProfileLoadRequested>(_onLoad);
    on<ProfileResetRequested>((event, emit) => _apply(emit, (_) => LedProfile.defaults));

    on<ProfileFullEffectChanged>(
        (e, emit) => _apply(emit, (p) => p.copyWith(fullEffect: e.value)));
    on<ProfileNotifEffectChanged>(
        (e, emit) => _apply(emit, (p) => p.copyWith(notifEffect: e.value)));
    on<ProfileLowBattEffectChanged>(
        (e, emit) => _apply(emit, (p) => p.copyWith(lowBattEffect: e.value)));

    on<ProfileFullEnabledChanged>(
        (e, emit) => _apply(emit, (p) => p.copyWith(fullEnabled: e.value)));
    on<ProfileNotifEnabledChanged>(
        (e, emit) => _apply(emit, (p) => p.copyWith(notifEnabled: e.value)));
    on<ProfileLowBattEnabledChanged>(
        (e, emit) => _apply(emit, (p) => p.copyWith(lowBattEnabled: e.value)));
    on<ProfileChargingEnabledChanged>((e, emit) =>
        _apply(emit, (p) => p.copyWith(chargingEnabled: e.value)));

    on<ProfileLowBattThresholdChanged>((e, emit) =>
        _apply(emit, (p) => p.copyWith(lowBattThreshold: e.value)));
    on<ProfileSenseDelayChanged>(
        (e, emit) => _apply(emit, (p) => p.copyWith(senseDelaySeconds: e.value)));
    on<ProfileNotifOnlyScreenOffChanged>((e, emit) =>
        _apply(emit, (p) => p.copyWith(notifOnlyWhenScreenOff: e.value)));

    on<ProfileChargingColorChanged>((e, emit) => _apply(
        emit,
        (p) => p.copyWith(chargingR: e.r, chargingG: e.g, chargingB: e.b)));
    on<ProfileChargingBrightnessChanged>((e, emit) =>
        _apply(emit, (p) => p.copyWith(chargingBrightness: e.value)));

    on<ProfileStartOnBootChanged>(
        (e, emit) => _apply(emit, (p) => p.copyWith(startOnBoot: e.value)));
    on<ProfilePerformanceTweaksChanged>((e, emit) =>
        _apply(emit, (p) => p.copyWith(applyPerformanceTweaks: e.value)));

    on<ProfileFullColorModeChanged>((e, emit) =>
        _apply(emit, (p) => p.copyWith(fullUseCustomColor: e.useCustomColor)));
    on<ProfileFullColorChanged>((e, emit) => _apply(
        emit, (p) => p.copyWith(fullR: e.r, fullG: e.g, fullB: e.b)));
    on<ProfileFullBrightnessChanged>(
        (e, emit) => _apply(emit, (p) => p.copyWith(fullBrightness: e.value)));

    on<ProfileNotifColorModeChanged>((e, emit) => _apply(
        emit, (p) => p.copyWith(notifUseCustomColor: e.useCustomColor)));
    on<ProfileNotifColorChanged>((e, emit) => _apply(
        emit, (p) => p.copyWith(notifR: e.r, notifG: e.g, notifB: e.b)));
    on<ProfileNotifBrightnessChanged>((e, emit) =>
        _apply(emit, (p) => p.copyWith(notifBrightness: e.value)));

    on<ProfileLowBattColorModeChanged>((e, emit) => _apply(
        emit, (p) => p.copyWith(lowBattUseCustomColor: e.useCustomColor)));
    on<ProfileLowBattColorChanged>((e, emit) => _apply(
        emit,
        (p) => p.copyWith(lowBattR: e.r, lowBattG: e.g, lowBattB: e.b)));
    on<ProfileLowBattBrightnessChanged>((e, emit) =>
        _apply(emit, (p) => p.copyWith(lowBattBrightness: e.value)));

    on<ProfileMaxCurrentChanged>(
        (e, emit) => _apply(emit, (p) => p.copyWith(maxCurrentIndex: e.value)));
    on<ProfilePulseSpeedChanged>(
        (e, emit) => _apply(emit, (p) => p.copyWith(pulseSpeedMs: e.value)));
  }

  Future<void> _onLoad(
    ProfileLoadRequested event,
    Emitter<ProfileState> emit,
  ) async {
    final profile = await _repository.loadProfile();
    emit(ProfileState(status: ProfileStatus.ready, profile: profile));
  }

  Future<void> _apply(
    Emitter<ProfileState> emit,
    LedProfile Function(LedProfile current) transform,
  ) async {
    final updated = transform(state.profile);
    emit(state.copyWith(status: ProfileStatus.ready, profile: updated));
    await _repository.saveProfile(updated);
  }
}
