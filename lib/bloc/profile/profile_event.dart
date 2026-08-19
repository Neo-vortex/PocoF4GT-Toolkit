abstract class ProfileEvent {
  const ProfileEvent();
}

class ProfileLoadRequested extends ProfileEvent {
  const ProfileLoadRequested();
}

class ProfileResetRequested extends ProfileEvent {
  const ProfileResetRequested();
}

class ProfileFullEffectChanged extends ProfileEvent {
  final int value;
  const ProfileFullEffectChanged(this.value);
}

class ProfileNotifEffectChanged extends ProfileEvent {
  final int value;
  const ProfileNotifEffectChanged(this.value);
}

class ProfileLowBattEffectChanged extends ProfileEvent {
  final int value;
  const ProfileLowBattEffectChanged(this.value);
}

class ProfileFullEnabledChanged extends ProfileEvent {
  final bool value;
  const ProfileFullEnabledChanged(this.value);
}

class ProfileNotifEnabledChanged extends ProfileEvent {
  final bool value;
  const ProfileNotifEnabledChanged(this.value);
}

class ProfileLowBattEnabledChanged extends ProfileEvent {
  final bool value;
  const ProfileLowBattEnabledChanged(this.value);
}

class ProfileChargingEnabledChanged extends ProfileEvent {
  final bool value;
  const ProfileChargingEnabledChanged(this.value);
}

class ProfileLowBattThresholdChanged extends ProfileEvent {
  final int value;
  const ProfileLowBattThresholdChanged(this.value);
}

class ProfileSenseDelayChanged extends ProfileEvent {
  final int value;
  const ProfileSenseDelayChanged(this.value);
}

class ProfileNotifOnlyScreenOffChanged extends ProfileEvent {
  final bool value;
  const ProfileNotifOnlyScreenOffChanged(this.value);
}

class ProfileChargingColorChanged extends ProfileEvent {
  final int r;
  final int g;
  final int b;
  const ProfileChargingColorChanged(this.r, this.g, this.b);
}

class ProfileChargingBrightnessChanged extends ProfileEvent {
  final int value;
  const ProfileChargingBrightnessChanged(this.value);
}

class ProfileStartOnBootChanged extends ProfileEvent {
  final bool value;
  const ProfileStartOnBootChanged(this.value);
}

class ProfileFullColorModeChanged extends ProfileEvent {
  final bool useCustomColor;
  const ProfileFullColorModeChanged(this.useCustomColor);
}

class ProfileFullColorChanged extends ProfileEvent {
  final int r;
  final int g;
  final int b;
  const ProfileFullColorChanged(this.r, this.g, this.b);
}

class ProfileFullBrightnessChanged extends ProfileEvent {
  final int value;
  const ProfileFullBrightnessChanged(this.value);
}

class ProfileNotifColorModeChanged extends ProfileEvent {
  final bool useCustomColor;
  const ProfileNotifColorModeChanged(this.useCustomColor);
}

class ProfileNotifColorChanged extends ProfileEvent {
  final int r;
  final int g;
  final int b;
  const ProfileNotifColorChanged(this.r, this.g, this.b);
}

class ProfileNotifBrightnessChanged extends ProfileEvent {
  final int value;
  const ProfileNotifBrightnessChanged(this.value);
}

class ProfileLowBattColorModeChanged extends ProfileEvent {
  final bool useCustomColor;
  const ProfileLowBattColorModeChanged(this.useCustomColor);
}

class ProfileLowBattColorChanged extends ProfileEvent {
  final int r;
  final int g;
  final int b;
  const ProfileLowBattColorChanged(this.r, this.g, this.b);
}

class ProfileLowBattBrightnessChanged extends ProfileEvent {
  final int value;
  const ProfileLowBattBrightnessChanged(this.value);
}

class ProfilePerformanceTweaksChanged extends ProfileEvent {
  final bool value;
  const ProfilePerformanceTweaksChanged(this.value);
}

class ProfileMaxCurrentChanged extends ProfileEvent {
  final int value;
  const ProfileMaxCurrentChanged(this.value);
}

class ProfilePulseSpeedChanged extends ProfileEvent {
  final int value;
  const ProfilePulseSpeedChanged(this.value);
}
