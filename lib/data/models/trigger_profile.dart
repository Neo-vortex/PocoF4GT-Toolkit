import 'dart:convert';

import 'package:equatable/equatable.dart';

/// Configuration for the physical shoulder-trigger-to-touch daemon.
///
/// The F4 GT's `xm_gamekey` kernel input device reports its two pop-up
/// shoulder triggers as KEY_F1/KEY_F2 press/release events (see
/// `gamekeys/xm_gamekeys.c` and `gamekeyd`'s `daemon/src/gamekey/mod.rs`
/// in Ingres-Centre/android_kernel_xiaomi_sm8450-modules and
/// android_vendor_xiaomi_gamekey — the kernel/daemon code calls them
/// "upper"/"lower" since that's their order along the edge in portrait,
/// but held in the landscape gaming grip they sit on your left and right
/// hand sides, which is how this app labels them). The stock `gamekeyd`
/// daemon already does this exact job through a VINTF binder HAL
/// (`org.ingres.gamekeys.ISettingsService`), but that service only grants
/// the privileged system `gamekeys_app` SELinux domain permission to call
/// it — a normal app, even rooted, can't reach it without weakening
/// SELinux. So this reimplements the same idea independently: a root
/// shell daemon watches the same kernel device with `getevent` and fires
/// `input motionevent DOWN/UP` at the configured coordinates — no binder,
/// no SELinux exception needed, just the same root access the LED daemon
/// already uses.
///
/// Coordinates are in physical screen pixels (the same space the OS
/// `input` command and Flutter's `MediaQuery` after `devicePixelRatio`
/// scaling both use), calibrated by tapping directly in-app.
class TriggerProfile extends Equatable {
  final bool leftEnabled;
  final double leftX;
  final double leftY;

  final bool rightEnabled;
  final double rightX;
  final double rightY;

  final bool startOnBoot;

  const TriggerProfile({
    this.leftEnabled = true,
    this.leftX = 950,
    this.leftY = 650,
    this.rightEnabled = true,
    this.rightX = 950,
    this.rightY = 1850,
    this.startOnBoot = true,
  });

  static const TriggerProfile defaults = TriggerProfile();

  TriggerProfile copyWith({
    bool? leftEnabled,
    double? leftX,
    double? leftY,
    bool? rightEnabled,
    double? rightX,
    double? rightY,
    bool? startOnBoot,
  }) {
    return TriggerProfile(
      leftEnabled: leftEnabled ?? this.leftEnabled,
      leftX: leftX ?? this.leftX,
      leftY: leftY ?? this.leftY,
      rightEnabled: rightEnabled ?? this.rightEnabled,
      rightX: rightX ?? this.rightX,
      rightY: rightY ?? this.rightY,
      startOnBoot: startOnBoot ?? this.startOnBoot,
    );
  }

  Map<String, dynamic> toJson() => {
        'leftEnabled': leftEnabled,
        'leftX': leftX,
        'leftY': leftY,
        'rightEnabled': rightEnabled,
        'rightX': rightX,
        'rightY': rightY,
        'startOnBoot': startOnBoot,
      };

  factory TriggerProfile.fromJson(Map<String, dynamic> json) {
    const d = TriggerProfile.defaults;
    return TriggerProfile(
      leftEnabled: json['leftEnabled'] as bool? ?? d.leftEnabled,
      leftX: (json['leftX'] as num?)?.toDouble() ?? d.leftX,
      leftY: (json['leftY'] as num?)?.toDouble() ?? d.leftY,
      rightEnabled: json['rightEnabled'] as bool? ?? d.rightEnabled,
      rightX: (json['rightX'] as num?)?.toDouble() ?? d.rightX,
      rightY: (json['rightY'] as num?)?.toDouble() ?? d.rightY,
      startOnBoot: json['startOnBoot'] as bool? ?? d.startOnBoot,
    );
  }

  String encode() => jsonEncode(toJson());

  factory TriggerProfile.decode(String source) =>
      TriggerProfile.fromJson(jsonDecode(source) as Map<String, dynamic>);

  @override
  List<Object?> get props => [
        leftEnabled,
        leftX,
        leftY,
        rightEnabled,
        rightX,
        rightY,
        startOnBoot,
      ];
}
