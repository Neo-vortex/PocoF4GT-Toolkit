import 'dart:convert';

import 'package:equatable/equatable.dart';

import 'trigger_action.dart';

enum TriggerSideMode { direct, gestures }

/// Which slot on a trigger side an action is bound to. [direct] is used
/// when the side is in [TriggerSideMode.direct]; the other three are used
/// in [TriggerSideMode.gestures].
enum TriggerSlot { direct, tap, longPress, doublePress }

/// One physical shoulder trigger's full configuration.
///
/// Direct mode reproduces the original behaviour: whatever [direct] is
/// bound to fires the instant the button is pressed (and, for
/// [TriggerActionType.hold], releases when the button does — true analog
/// hold, zero added latency). Gestures mode instead classifies each press
/// as a tap, long-press, or double-press (see [TriggerScriptBuilder] for
/// how — it needs to wait briefly after release to tell a tap from the
/// first half of a double-press), and fires whichever action is bound to
/// that slot. That wait is the trade-off for getting three actions out of
/// one button instead of one.
class TriggerSideConfig extends Equatable {
  final bool enabled;
  final TriggerSideMode mode;
  final TriggerAction direct;
  final TriggerAction onTap;
  final TriggerAction onLongPress;
  final TriggerAction onDoublePress;

  const TriggerSideConfig({
    this.enabled = true,
    this.mode = TriggerSideMode.direct,
    this.direct = TriggerAction.none,
    this.onTap = TriggerAction.none,
    this.onLongPress = TriggerAction.none,
    this.onDoublePress = TriggerAction.none,
  });

  static const defaultLeft = TriggerSideConfig(
    direct: TriggerAction(type: TriggerActionType.hold, x: 950, y: 650),
  );

  static const defaultRight = TriggerSideConfig(
    direct: TriggerAction(type: TriggerActionType.hold, x: 950, y: 1850),
  );

  TriggerAction action(TriggerSlot slot) {
    switch (slot) {
      case TriggerSlot.direct:
        return direct;
      case TriggerSlot.tap:
        return onTap;
      case TriggerSlot.longPress:
        return onLongPress;
      case TriggerSlot.doublePress:
        return onDoublePress;
    }
  }

  TriggerSideConfig withAction(TriggerSlot slot, TriggerAction value) {
    switch (slot) {
      case TriggerSlot.direct:
        return copyWith(direct: value);
      case TriggerSlot.tap:
        return copyWith(onTap: value);
      case TriggerSlot.longPress:
        return copyWith(onLongPress: value);
      case TriggerSlot.doublePress:
        return copyWith(onDoublePress: value);
    }
  }

  TriggerSideConfig copyWith({
    bool? enabled,
    TriggerSideMode? mode,
    TriggerAction? direct,
    TriggerAction? onTap,
    TriggerAction? onLongPress,
    TriggerAction? onDoublePress,
  }) {
    return TriggerSideConfig(
      enabled: enabled ?? this.enabled,
      mode: mode ?? this.mode,
      direct: direct ?? this.direct,
      onTap: onTap ?? this.onTap,
      onLongPress: onLongPress ?? this.onLongPress,
      onDoublePress: onDoublePress ?? this.onDoublePress,
    );
  }

  Map<String, dynamic> toJson() => {
        'enabled': enabled,
        'mode': mode.name,
        'direct': direct.toJson(),
        'onTap': onTap.toJson(),
        'onLongPress': onLongPress.toJson(),
        'onDoublePress': onDoublePress.toJson(),
      };

  factory TriggerSideConfig.fromJson(
    Map<String, dynamic>? json,
    TriggerSideConfig fallback,
  ) {
    if (json == null) return fallback;
    TriggerAction actionOf(String key, TriggerAction dflt) {
      final raw = json[key];
      return raw is Map<String, dynamic>
          ? TriggerAction.fromJson(raw)
          : dflt;
    }

    return TriggerSideConfig(
      enabled: json['enabled'] as bool? ?? fallback.enabled,
      mode: TriggerSideMode.values.firstWhere(
        (m) => m.name == json['mode'],
        orElse: () => fallback.mode,
      ),
      direct: actionOf('direct', fallback.direct),
      onTap: actionOf('onTap', fallback.onTap),
      onLongPress: actionOf('onLongPress', fallback.onLongPress),
      onDoublePress: actionOf('onDoublePress', fallback.onDoublePress),
    );
  }

  @override
  List<Object?> get props =>
      [enabled, mode, direct, onTap, onLongPress, onDoublePress];
}

/// Configuration for the physical shoulder-trigger daemon.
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
/// shell daemon watches the same kernel device with `getevent` — no
/// binder, no SELinux exception needed, just the same root access the LED
/// daemon already uses.
///
/// Coordinates are in physical screen pixels (the same space the OS
/// `input`/`sendevent` commands and Flutter's `MediaQuery` after
/// `devicePixelRatio` scaling both use), calibrated by tapping directly
/// in-app.
class TriggerProfile extends Equatable {
  final TriggerSideConfig left;
  final TriggerSideConfig right;
  final bool startOnBoot;

  const TriggerProfile({
    this.left = TriggerSideConfig.defaultLeft,
    this.right = TriggerSideConfig.defaultRight,
    this.startOnBoot = true,
  });

  static const TriggerProfile defaults = TriggerProfile();

  TriggerSideConfig side(bool isLeft) => isLeft ? left : right;

  TriggerProfile withSide(
    bool isLeft,
    TriggerSideConfig Function(TriggerSideConfig current) transform,
  ) {
    return isLeft
        ? copyWith(left: transform(left))
        : copyWith(right: transform(right));
  }

  TriggerProfile copyWith({
    TriggerSideConfig? left,
    TriggerSideConfig? right,
    bool? startOnBoot,
  }) {
    return TriggerProfile(
      left: left ?? this.left,
      right: right ?? this.right,
      startOnBoot: startOnBoot ?? this.startOnBoot,
    );
  }

  Map<String, dynamic> toJson() => {
        'left': left.toJson(),
        'right': right.toJson(),
        'startOnBoot': startOnBoot,
      };

  factory TriggerProfile.fromJson(Map<String, dynamic> json) {
    const d = TriggerProfile.defaults;
    return TriggerProfile(
      left: TriggerSideConfig.fromJson(
          json['left'] as Map<String, dynamic>?, d.left),
      right: TriggerSideConfig.fromJson(
          json['right'] as Map<String, dynamic>?, d.right),
      startOnBoot: json['startOnBoot'] as bool? ?? d.startOnBoot,
    );
  }

  String encode() => jsonEncode(toJson());

  factory TriggerProfile.decode(String source) =>
      TriggerProfile.fromJson(jsonDecode(source) as Map<String, dynamic>);

  @override
  List<Object?> get props => [left, right, startOnBoot];
}
