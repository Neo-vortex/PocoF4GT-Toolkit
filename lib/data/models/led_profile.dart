import 'dart:convert';

import 'package:equatable/equatable.dart';

/// All user-tunable parameters that drive the LED daemon.
///
/// Defaults mirror the original `service.sh` behaviour exactly (effect 15
/// for full charge, 2 for notifications, 8 for low battery, a 15% low
/// battery threshold, a 2s poll interval and a green 0,255,0 charging
/// color at brightness 200) so a fresh install behaves like the stock
/// Magisk module until the user starts customizing.
class LedProfile extends Equatable {
  final int fullEffect;
  final int notifEffect;
  final int lowBattEffect;

  final bool fullEnabled;
  final bool notifEnabled;
  final bool lowBattEnabled;
  final bool chargingEnabled;

  final int lowBattThreshold;
  final int senseDelaySeconds;
  final bool notifOnlyWhenScreenOff;

  final int chargingR;
  final int chargingG;
  final int chargingB;
  final int chargingBrightness;

  // When true, the trigger drives the LED's raw RGB mode (same mechanism
  // as charging) instead of a firmware effect index — lets full charge,
  // notification and low battery use any custom colour, not just the
  // device's preset effect table.
  final bool fullUseCustomColor;
  final int fullR;
  final int fullG;
  final int fullB;
  final int fullBrightness;

  final bool notifUseCustomColor;
  final int notifR;
  final int notifG;
  final int notifB;
  final int notifBrightness;

  final bool lowBattUseCustomColor;
  final int lowBattR;
  final int lowBattG;
  final int lowBattB;
  final int lowBattBrightness;

  final bool applyPerformanceTweaks;
  final bool startOnBoot;

  // Chip-wide hardware settings (single register each — not per-trigger).
  //
  // maxCurrentIndex: index into the driver's AW22XXX_IMAX table (0=2mA .. 7
  // =20mA). The kernel driver hard-clamps anything above 7 back down to 7
  // (AW22XXX_IMAX_LIMIT), so 7 is both the default and the practical
  // ceiling. The chip itself boots at index 0 (2mA, barely visible) until
  // something writes `imax`, so every LED-touching command applies this.
  final int maxCurrentIndex;

  // pulseSpeedMs: the `frq` register — rise/hold/fall/off time in ms for
  // breathing-style effects (Breathe, Music · Skyline, Music · Flower).
  // Ignored by every other effect. Range 0-4032ms, driver quantizes to the
  // nearest ~64ms step.
  final int pulseSpeedMs;

  const LedProfile({
    this.fullEffect = 15,
    this.notifEffect = 2,
    this.lowBattEffect = 8,
    this.fullEnabled = true,
    this.notifEnabled = true,
    this.lowBattEnabled = true,
    this.chargingEnabled = true,
    this.lowBattThreshold = 15,
    this.senseDelaySeconds = 2,
    this.notifOnlyWhenScreenOff = true,
    this.chargingR = 0,
    this.chargingG = 255,
    this.chargingB = 0,
    this.chargingBrightness = 200,
    this.fullUseCustomColor = false,
    this.fullR = 0,
    this.fullG = 255,
    this.fullB = 0,
    this.fullBrightness = 200,
    this.notifUseCustomColor = false,
    this.notifR = 0,
    this.notifG = 120,
    this.notifB = 255,
    this.notifBrightness = 200,
    this.lowBattUseCustomColor = false,
    this.lowBattR = 255,
    this.lowBattG = 0,
    this.lowBattB = 0,
    this.lowBattBrightness = 200,
    this.applyPerformanceTweaks = true,
    this.startOnBoot = true,
    this.maxCurrentIndex = 7,
    this.pulseSpeedMs = 1024,
  });

  static const LedProfile defaults = LedProfile();

  LedProfile copyWith({
    int? fullEffect,
    int? notifEffect,
    int? lowBattEffect,
    bool? fullEnabled,
    bool? notifEnabled,
    bool? lowBattEnabled,
    bool? chargingEnabled,
    int? lowBattThreshold,
    int? senseDelaySeconds,
    bool? notifOnlyWhenScreenOff,
    int? chargingR,
    int? chargingG,
    int? chargingB,
    int? chargingBrightness,
    bool? fullUseCustomColor,
    int? fullR,
    int? fullG,
    int? fullB,
    int? fullBrightness,
    bool? notifUseCustomColor,
    int? notifR,
    int? notifG,
    int? notifB,
    int? notifBrightness,
    bool? lowBattUseCustomColor,
    int? lowBattR,
    int? lowBattG,
    int? lowBattB,
    int? lowBattBrightness,
    bool? applyPerformanceTweaks,
    bool? startOnBoot,
    int? maxCurrentIndex,
    int? pulseSpeedMs,
  }) {
    return LedProfile(
      fullEffect: fullEffect ?? this.fullEffect,
      notifEffect: notifEffect ?? this.notifEffect,
      lowBattEffect: lowBattEffect ?? this.lowBattEffect,
      fullEnabled: fullEnabled ?? this.fullEnabled,
      notifEnabled: notifEnabled ?? this.notifEnabled,
      lowBattEnabled: lowBattEnabled ?? this.lowBattEnabled,
      chargingEnabled: chargingEnabled ?? this.chargingEnabled,
      lowBattThreshold: lowBattThreshold ?? this.lowBattThreshold,
      senseDelaySeconds: senseDelaySeconds ?? this.senseDelaySeconds,
      notifOnlyWhenScreenOff:
          notifOnlyWhenScreenOff ?? this.notifOnlyWhenScreenOff,
      chargingR: chargingR ?? this.chargingR,
      chargingG: chargingG ?? this.chargingG,
      chargingB: chargingB ?? this.chargingB,
      chargingBrightness: chargingBrightness ?? this.chargingBrightness,
      fullUseCustomColor: fullUseCustomColor ?? this.fullUseCustomColor,
      fullR: fullR ?? this.fullR,
      fullG: fullG ?? this.fullG,
      fullB: fullB ?? this.fullB,
      fullBrightness: fullBrightness ?? this.fullBrightness,
      notifUseCustomColor: notifUseCustomColor ?? this.notifUseCustomColor,
      notifR: notifR ?? this.notifR,
      notifG: notifG ?? this.notifG,
      notifB: notifB ?? this.notifB,
      notifBrightness: notifBrightness ?? this.notifBrightness,
      lowBattUseCustomColor:
          lowBattUseCustomColor ?? this.lowBattUseCustomColor,
      lowBattR: lowBattR ?? this.lowBattR,
      lowBattG: lowBattG ?? this.lowBattG,
      lowBattB: lowBattB ?? this.lowBattB,
      lowBattBrightness: lowBattBrightness ?? this.lowBattBrightness,
      applyPerformanceTweaks:
          applyPerformanceTweaks ?? this.applyPerformanceTweaks,
      startOnBoot: startOnBoot ?? this.startOnBoot,
      maxCurrentIndex: maxCurrentIndex ?? this.maxCurrentIndex,
      pulseSpeedMs: pulseSpeedMs ?? this.pulseSpeedMs,
    );
  }

  Map<String, dynamic> toJson() => {
        'fullEffect': fullEffect,
        'notifEffect': notifEffect,
        'lowBattEffect': lowBattEffect,
        'fullEnabled': fullEnabled,
        'notifEnabled': notifEnabled,
        'lowBattEnabled': lowBattEnabled,
        'chargingEnabled': chargingEnabled,
        'lowBattThreshold': lowBattThreshold,
        'senseDelaySeconds': senseDelaySeconds,
        'notifOnlyWhenScreenOff': notifOnlyWhenScreenOff,
        'chargingR': chargingR,
        'chargingG': chargingG,
        'chargingB': chargingB,
        'chargingBrightness': chargingBrightness,
        'fullUseCustomColor': fullUseCustomColor,
        'fullR': fullR,
        'fullG': fullG,
        'fullB': fullB,
        'fullBrightness': fullBrightness,
        'notifUseCustomColor': notifUseCustomColor,
        'notifR': notifR,
        'notifG': notifG,
        'notifB': notifB,
        'notifBrightness': notifBrightness,
        'lowBattUseCustomColor': lowBattUseCustomColor,
        'lowBattR': lowBattR,
        'lowBattG': lowBattG,
        'lowBattB': lowBattB,
        'lowBattBrightness': lowBattBrightness,
        'applyPerformanceTweaks': applyPerformanceTweaks,
        'startOnBoot': startOnBoot,
        'maxCurrentIndex': maxCurrentIndex,
        'pulseSpeedMs': pulseSpeedMs,
      };

  factory LedProfile.fromJson(Map<String, dynamic> json) {
    const d = LedProfile.defaults;
    return LedProfile(
      fullEffect: json['fullEffect'] as int? ?? d.fullEffect,
      notifEffect: json['notifEffect'] as int? ?? d.notifEffect,
      lowBattEffect: json['lowBattEffect'] as int? ?? d.lowBattEffect,
      fullEnabled: json['fullEnabled'] as bool? ?? d.fullEnabled,
      notifEnabled: json['notifEnabled'] as bool? ?? d.notifEnabled,
      lowBattEnabled: json['lowBattEnabled'] as bool? ?? d.lowBattEnabled,
      chargingEnabled: json['chargingEnabled'] as bool? ?? d.chargingEnabled,
      lowBattThreshold: json['lowBattThreshold'] as int? ?? d.lowBattThreshold,
      senseDelaySeconds:
          json['senseDelaySeconds'] as int? ?? d.senseDelaySeconds,
      notifOnlyWhenScreenOff:
          json['notifOnlyWhenScreenOff'] as bool? ?? d.notifOnlyWhenScreenOff,
      chargingR: json['chargingR'] as int? ?? d.chargingR,
      chargingG: json['chargingG'] as int? ?? d.chargingG,
      chargingB: json['chargingB'] as int? ?? d.chargingB,
      chargingBrightness:
          json['chargingBrightness'] as int? ?? d.chargingBrightness,
      fullUseCustomColor:
          json['fullUseCustomColor'] as bool? ?? d.fullUseCustomColor,
      fullR: json['fullR'] as int? ?? d.fullR,
      fullG: json['fullG'] as int? ?? d.fullG,
      fullB: json['fullB'] as int? ?? d.fullB,
      fullBrightness: json['fullBrightness'] as int? ?? d.fullBrightness,
      notifUseCustomColor:
          json['notifUseCustomColor'] as bool? ?? d.notifUseCustomColor,
      notifR: json['notifR'] as int? ?? d.notifR,
      notifG: json['notifG'] as int? ?? d.notifG,
      notifB: json['notifB'] as int? ?? d.notifB,
      notifBrightness: json['notifBrightness'] as int? ?? d.notifBrightness,
      lowBattUseCustomColor:
          json['lowBattUseCustomColor'] as bool? ?? d.lowBattUseCustomColor,
      lowBattR: json['lowBattR'] as int? ?? d.lowBattR,
      lowBattG: json['lowBattG'] as int? ?? d.lowBattG,
      lowBattB: json['lowBattB'] as int? ?? d.lowBattB,
      lowBattBrightness:
          json['lowBattBrightness'] as int? ?? d.lowBattBrightness,
      applyPerformanceTweaks:
          json['applyPerformanceTweaks'] as bool? ?? d.applyPerformanceTweaks,
      startOnBoot: json['startOnBoot'] as bool? ?? d.startOnBoot,
      maxCurrentIndex: json['maxCurrentIndex'] as int? ?? d.maxCurrentIndex,
      pulseSpeedMs: json['pulseSpeedMs'] as int? ?? d.pulseSpeedMs,
    );
  }

  String encode() => jsonEncode(toJson());

  factory LedProfile.decode(String source) =>
      LedProfile.fromJson(jsonDecode(source) as Map<String, dynamic>);

  @override
  List<Object?> get props => [
        fullEffect,
        notifEffect,
        lowBattEffect,
        fullEnabled,
        notifEnabled,
        lowBattEnabled,
        chargingEnabled,
        lowBattThreshold,
        senseDelaySeconds,
        notifOnlyWhenScreenOff,
        chargingR,
        chargingG,
        chargingB,
        chargingBrightness,
        fullUseCustomColor,
        fullR,
        fullG,
        fullB,
        fullBrightness,
        notifUseCustomColor,
        notifR,
        notifG,
        notifB,
        notifBrightness,
        lowBattUseCustomColor,
        lowBattR,
        lowBattG,
        lowBattB,
        lowBattBrightness,
        applyPerformanceTweaks,
        startOnBoot,
        maxCurrentIndex,
        pulseSpeedMs,
      ];
}
