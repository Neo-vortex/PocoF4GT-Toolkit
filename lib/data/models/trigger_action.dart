import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// What a trigger does when it fires. Covers a fixed touch point, a
/// recorded macro, a handful of system shortcuts, or launching an app.
enum TriggerActionType {
  none,
  tap,
  hold,
  macro,
  lock,
  volumeUp,
  volumeDown,
  back,
  home,
  recents,
  screenshot,
  launchApp,
}

/// True for the handful of types that fire once with no notion of
/// "held down" — used to decide which types are offered for a gesture
/// slot (tap/long-press/double-press), where classification only happens
/// after the physical button is released, so a real analog hold isn't
/// possible there. [TriggerActionType.hold] is reserved for Direct mode.
const _oneShotTypes = {
  TriggerActionType.tap,
  TriggerActionType.macro,
  TriggerActionType.lock,
  TriggerActionType.volumeUp,
  TriggerActionType.volumeDown,
  TriggerActionType.back,
  TriggerActionType.home,
  TriggerActionType.recents,
  TriggerActionType.screenshot,
  TriggerActionType.launchApp,
};

/// One event captured while recording a macro, straight from `getevent`'s
/// raw numeric output (type/code/value as hex strings, no `0x` prefix —
/// that's how `getevent -t` prints them and how `sendevent` expects them
/// back, once prefixed). [tMs] is the offset from the first event in the
/// recording, used to reproduce the original timing on replay.
class MacroEvent extends Equatable {
  final int tMs;
  final String type;
  final String code;
  final String value;

  const MacroEvent({
    required this.tMs,
    required this.type,
    required this.code,
    required this.value,
  });

  Map<String, dynamic> toJson() =>
      {'t': tMs, 'ty': type, 'c': code, 'v': value};

  factory MacroEvent.fromJson(Map<String, dynamic> json) => MacroEvent(
        tMs: (json['t'] as num?)?.toInt() ?? 0,
        type: json['ty'] as String? ?? '0000',
        code: json['c'] as String? ?? '0000',
        value: json['v'] as String? ?? '00000000',
      );

  @override
  List<Object?> get props => [tMs, type, code, value];
}

class TriggerAction extends Equatable {
  final TriggerActionType type;
  final double x;
  final double y;
  final String packageName;
  final String appLabel;
  final List<MacroEvent> macro;

  const TriggerAction({
    this.type = TriggerActionType.none,
    this.x = 0,
    this.y = 0,
    this.packageName = '',
    this.appLabel = '',
    this.macro = const [],
  });

  static const none = TriggerAction();

  factory TriggerAction.tap(double x, double y) =>
      TriggerAction(type: TriggerActionType.tap, x: x, y: y);

  factory TriggerAction.hold(double x, double y) =>
      TriggerAction(type: TriggerActionType.hold, x: x, y: y);

  factory TriggerAction.macroAction(List<MacroEvent> events) =>
      TriggerAction(type: TriggerActionType.macro, macro: events);

  factory TriggerAction.system(TriggerActionType type) {
    assert(type != TriggerActionType.launchApp &&
        type != TriggerActionType.tap &&
        type != TriggerActionType.hold &&
        type != TriggerActionType.macro &&
        type != TriggerActionType.none);
    return TriggerAction(type: type);
  }

  factory TriggerAction.launchApp(String packageName, String appLabel) =>
      TriggerAction(
        type: TriggerActionType.launchApp,
        packageName: packageName,
        appLabel: appLabel,
      );

  bool get isSet => type != TriggerActionType.none;

  /// Whether this type can be bound to a tap/long-press/double-press
  /// gesture slot. [TriggerActionType.hold] is Direct-mode only, since
  /// gestures are only classified once the button is released.
  bool get worksAsGesture => _oneShotTypes.contains(type);

  String get label {
    switch (type) {
      case TriggerActionType.none:
        return 'Not set';
      case TriggerActionType.tap:
        return 'Tap at (${x.round()}, ${y.round()})';
      case TriggerActionType.hold:
        return 'Hold at (${x.round()}, ${y.round()})';
      case TriggerActionType.macro:
        return 'Macro · ${macro.length} events';
      case TriggerActionType.lock:
        return 'Lock the screen';
      case TriggerActionType.volumeUp:
        return 'Volume up';
      case TriggerActionType.volumeDown:
        return 'Volume down';
      case TriggerActionType.back:
        return 'Back';
      case TriggerActionType.home:
        return 'Home';
      case TriggerActionType.recents:
        return 'Recent apps';
      case TriggerActionType.screenshot:
        return 'Take a screenshot';
      case TriggerActionType.launchApp:
        return appLabel.isNotEmpty
            ? 'Open $appLabel'
            : (packageName.isNotEmpty ? 'Open $packageName' : 'Launch an app');
    }
  }

  IconData get icon {
    switch (type) {
      case TriggerActionType.none:
        return Icons.block_rounded;
      case TriggerActionType.tap:
        return Icons.touch_app_rounded;
      case TriggerActionType.hold:
        return Icons.pan_tool_rounded;
      case TriggerActionType.macro:
        return Icons.route_rounded;
      case TriggerActionType.lock:
        return Icons.lock_rounded;
      case TriggerActionType.volumeUp:
        return Icons.volume_up_rounded;
      case TriggerActionType.volumeDown:
        return Icons.volume_down_rounded;
      case TriggerActionType.back:
        return Icons.arrow_back_rounded;
      case TriggerActionType.home:
        return Icons.home_rounded;
      case TriggerActionType.recents:
        return Icons.apps_rounded;
      case TriggerActionType.screenshot:
        return Icons.screenshot_rounded;
      case TriggerActionType.launchApp:
        return Icons.rocket_launch_rounded;
    }
  }

  Map<String, dynamic> toJson() => {
        'type': type.name,
        'x': x,
        'y': y,
        'pkg': packageName,
        'label': appLabel,
        'macro': macro.map((e) => e.toJson()).toList(),
      };

  factory TriggerAction.fromJson(Map<String, dynamic> json) {
    final typeName = json['type'] as String?;
    final type = TriggerActionType.values.firstWhere(
      (t) => t.name == typeName,
      orElse: () => TriggerActionType.none,
    );
    final rawMacro = json['macro'] as List<dynamic>?;
    return TriggerAction(
      type: type,
      x: (json['x'] as num?)?.toDouble() ?? 0,
      y: (json['y'] as num?)?.toDouble() ?? 0,
      packageName: json['pkg'] as String? ?? '',
      appLabel: json['label'] as String? ?? '',
      macro: rawMacro
              ?.map((e) => MacroEvent.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }

  @override
  List<Object?> get props => [type, x, y, packageName, appLabel, macro];
}
