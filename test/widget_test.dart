import 'package:f4gt_toolkit/data/models/trigger_action.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:f4gt_toolkit/core/led/led_script_builder.dart';
import 'package:f4gt_toolkit/core/trigger/trigger_script_builder.dart';
import 'package:f4gt_toolkit/data/models/daemon_status.dart';
import 'package:f4gt_toolkit/data/models/led_profile.dart';
import 'package:f4gt_toolkit/data/models/trigger_profile.dart';

void main() {
  group('LedProfile', () {
    test('round-trips through JSON with defaults intact', () {
      const profile = LedProfile.defaults;
      final decoded = LedProfile.decode(profile.encode());
      expect(decoded, profile);
      expect(decoded.fullEffect, 15);
      expect(decoded.notifEffect, 2);
      expect(decoded.lowBattEffect, 8);
      expect(decoded.lowBattThreshold, 15);
      expect(decoded.senseDelaySeconds, 2);
    });

    test('preserves edited values through JSON', () {
      const profile = LedProfile(
        fullEffect: 20,
        chargingR: 10,
        chargingG: 20,
        chargingB: 30,
        lowBattThreshold: 25,
        startOnBoot: false,
      );
      final decoded = LedProfile.decode(profile.encode());
      expect(decoded, profile);
    });
  });

  group('LedScriptBuilder', () {
    test('embeds every tunable parameter into the generated daemon script', () {
      const profile = LedProfile(
        fullEffect: 20,
        notifEffect: 3,
        lowBattEffect: 9,
        lowBattThreshold: 25,
        senseDelaySeconds: 5,
        chargingR: 10,
        chargingG: 20,
        chargingB: 30,
        chargingBrightness: 180,
        notifEnabled: false,
        applyPerformanceTweaks: false,
      );
      final script = const LedScriptBuilder().build(profile);

      expect(script, contains('FULL_EFFECT=20'));
      expect(script, contains('NOTIF_EFFECT=3'));
      expect(script, contains('LOWBATT_EFFECT=9'));
      expect(script, contains('LOW_BATT_THRESHOLD=25'));
      expect(script, contains('SENSE_DELAY=5'));
      expect(script, contains('CHG_R=10'));
      expect(script, contains('CHG_G=20'));
      expect(script, contains('CHG_B=30'));
      expect(script, contains('CHG_BRIGHTNESS=180'));
      expect(script, contains('NOTIF_ENABLED=0'));
      expect(script, contains('performance tweaks disabled by user'));
      expect(script, contains('/sys/class/leds/aw22xxx_led'));
    });

    test('custom colour path uses rgb+effect, never the broken task0 write',
        () {
      const profile = LedProfile(maxCurrentIndex: 5, pulseSpeedMs: 512);
      final script = const LedScriptBuilder().build(profile);

      // Regression guard for the original bug: writing "R G B" into
      // task0 (a raw on-chip animation index, parsed as a single hex
      // value) then immediately clobbered by writing brightness, which
      // unconditionally forces task0 back to a fixed built-in pattern.
      // `led_off` legitimately still zeroes brightness to power down —
      // only a *non-zero* scaled-brightness write would resurrect the bug.
      expect(script, isNot(contains('\$LED/task0')));
      expect(script, isNot(contains('"\$4" > "\$LED/brightness"')));

      expect(script, contains('MAX_CURRENT=5'));
      expect(script, contains('PULSE_SPEED=512'));
      expect(script, contains('"\$LED/rgb"'));
      expect(script, contains('echo 1 > "\$LED/effect"'));
      // imax must be re-applied after every hwen reset, not just once.
      expect(script, contains('"\$MAX_CURRENT" > "\$LED/imax"'));

      // Regression guard for a second bug: the kernel driver only reads
      // `rgb`/`frq` back when `cfg` is written as anything OTHER than 1 —
      // `cfg=1` replays the effect file's own baked-in colour (white for
      // effect 1) regardless of what `rgb` holds. led_apply_color must
      // use cfg=2, not cfg=1, right after setting effect=1.
      expect(
        script,
        contains('echo 1 > "\$LED/effect" 2>/dev/null\n'
            '    echo 2 > "\$LED/cfg"    2>/dev/null\n'
            '}'),
      );
    });

    test(
        'colorizable effects (1,2,3,4,5) seed rgb via cfg=2; others stay cfg=1',
        () {
      final script = const LedScriptBuilder().build(LedProfile.defaults);

      // Verified against the real firmware blobs: 1/2/3/4/5 all read rgb
      // back (3/4/5 are baked fully black without it); 6/7/8-18 don't.
      expect(script, contains('1|2|3|4|5)'));
      // Only effect 2 (Breathe) has real bytes in the frq range.
      expect(script, contains('2) echo "\$PULSE_SPEED"'));
      expect(
        script,
        contains('echo "\$1" > "\$LED/effect" 2>/dev/null\n'
            '            echo 2    > "\$LED/cfg"    2>/dev/null'),
      );
      // The default branch (0, 6, 7, 8-18) must stay on cfg=1 — the fixed
      // presets bake their own genuine colour that rgb must not override,
      // and this matches the original stock module's validated behaviour.
      expect(
        script,
        contains('echo "\$1" > "\$LED/effect" 2>/dev/null\n'
            '            echo 1    > "\$LED/cfg"    2>/dev/null'),
      );
    });
  });

  group('DaemonStatus', () {
    test('parses a heartbeat line from the daemon', () {
      final status = DaemonStatus.parse(
        'TS=14:32:10 BATT=Charging CAP=54 CNT=2 SCR=0 TARGET=charging',
        running: true,
      );
      expect(status.running, isTrue);
      expect(status.timestamp, '14:32:10');
      expect(status.battStatus, 'Charging');
      expect(status.capacity, 54);
      expect(status.notifCount, 2);
      expect(status.screenOff, isFalse);
      expect(status.target, LedTarget.charging);
    });

    test('reports stopped when no daemon is running', () {
      expect(DaemonStatus.stopped.running, isFalse);
    });
  });

  group('TriggerProfile', () {
    test('round-trips through JSON with defaults intact', () {
      const profile = TriggerProfile.defaults;
      final decoded = TriggerProfile.decode(profile.encode());
      expect(decoded, profile);
      expect(decoded.left.direct.type, TriggerActionType.hold);
      expect(decoded.left.direct.x, 950);
      expect(decoded.right.direct.y, 1850);
    });

    test('preserves edited values through JSON, including a macro', () {
      const profile = TriggerProfile(
        left: TriggerSideConfig(
          enabled: false,
          mode: TriggerSideMode.gestures,
          onTap: TriggerAction(type: TriggerActionType.lock),
          onLongPress: TriggerAction(type: TriggerActionType.screenshot),
          onDoublePress: TriggerAction(
            type: TriggerActionType.macro,
            macro: [
              MacroEvent(tMs: 0, type: '0003', code: '0035', value: '000001a4'),
              MacroEvent(tMs: 16, type: '0000', code: '0000', value: '00000000'),
            ],
          ),
        ),
        right: TriggerSideConfig(
          direct: TriggerAction(
            type: TriggerActionType.launchApp,
            packageName: 'com.example.app',
            appLabel: 'Example',
          ),
        ),
        startOnBoot: false,
      );
      final decoded = TriggerProfile.decode(profile.encode());
      expect(decoded, profile);
      expect(decoded.left.onDoublePress.macro.length, 2);
      expect(decoded.right.direct.packageName, 'com.example.app');
    });
  });

  group('TriggerScriptBuilder', () {
    test('direct-mode hold fires motionevent DOWN/UP at the configured point',
        () {
      const profile = TriggerProfile(
        left: TriggerSideConfig(
          direct: TriggerAction(type: TriggerActionType.hold, x: 900, y: 600),
        ),
        right: TriggerSideConfig(
          direct: TriggerAction(type: TriggerActionType.hold, x: 900, y: 1900),
        ),
      );
      final script = const TriggerScriptBuilder().build(profile);

      expect(script, contains('xm_gamekey'));
      expect(script, contains('KEY_F1'));
      expect(script, contains('KEY_F2'));
      expect(script, contains('input motionevent DOWN 900 600'));
      expect(script, contains('input motionevent UP 900 600'));
      expect(script, contains('input motionevent DOWN 900 1900'));
      expect(script, contains('input motionevent UP 900 1900'));
      expect(script, contains('LEFT_MODE=direct'));
    });

    test('disabled trigger is not fired', () {
      const profile = TriggerProfile(
        left: TriggerSideConfig(enabled: false),
      );
      final script = const TriggerScriptBuilder().build(profile);
      expect(script, contains('LEFT_ENABLED=0'));
    });

    test('gestures mode classifies tap vs long-press vs double-press', () {
      const profile = TriggerProfile(
        left: TriggerSideConfig(
          mode: TriggerSideMode.gestures,
          onTap: TriggerAction(type: TriggerActionType.lock),
          onLongPress: TriggerAction(type: TriggerActionType.screenshot),
          onDoublePress: TriggerAction(type: TriggerActionType.home),
        ),
      );
      final script = const TriggerScriptBuilder().build(profile);

      expect(script, contains('LEFT_MODE=gestures'));
      // Tap only fires after the double-press window passes, so a second
      // press within it can still upgrade it to a double-press instead.
      expect(script, contains('DOUBLE_WINDOW_S=0.28'));
      expect(script, contains('run_left_tap() {\n    input keyevent 26'));
      expect(script,
          contains('run_left_long() {\n    mkdir -p /sdcard/Pictures/Screenshots'));
      expect(script, contains('run_left_double() {\n    input keyevent 3'));
    });

    test('a stationary macro reconstructs a tap via input tap, not sendevent', () {
      // BTN_TOUCH arrives before that frame's position update, matching
      // the real "fts" panel's event order.
      const profile = TriggerProfile(
        left: TriggerSideConfig(
          direct: TriggerAction(
            type: TriggerActionType.macro,
            macro: [
              MacroEvent(tMs: 0, type: '0001', code: '014a', value: '00000001'),
              MacroEvent(tMs: 0, type: '0003', code: '0035', value: '000001a4'),
              MacroEvent(tMs: 0, type: '0003', code: '0036', value: '00000fa0'),
              MacroEvent(tMs: 0, type: '0000', code: '0000', value: '00000000'),
              MacroEvent(tMs: 90, type: '0001', code: '014a', value: '00000000'),
              MacroEvent(tMs: 90, type: '0000', code: '0000', value: '00000000'),
            ],
          ),
        ),
      );
      final script = const TriggerScriptBuilder().build(profile);

      // Raw (420, 4000) on the panel's 10799x23999 range maps to screen
      // pixel (42, 400) on this phone's 1080x2400 display.
      expect(script, contains('input tap 42 400'));
      expect(script, isNot(contains('sendevent')));
      expect(script, isNot(contains('find_touch_device')));
      expect(script, isNot(contains('TOUCH_DEV')));
    });

    test('a moving macro reconstructs a swipe, and gaps between strokes '
        'still sleep', () {
      const profile = TriggerProfile(
        left: TriggerSideConfig(
          direct: TriggerAction(
            type: TriggerActionType.macro,
            macro: [
              MacroEvent(tMs: 0, type: '0001', code: '014a', value: '00000001'),
              MacroEvent(tMs: 0, type: '0003', code: '0035', value: '00000064'),
              MacroEvent(tMs: 0, type: '0003', code: '0036', value: '00000064'),
              MacroEvent(tMs: 0, type: '0000', code: '0000', value: '00000000'),
              MacroEvent(tMs: 150, type: '0003', code: '0035', value: '000012c0'),
              MacroEvent(tMs: 150, type: '0003', code: '0036', value: '000012c0'),
              MacroEvent(tMs: 150, type: '0000', code: '0000', value: '00000000'),
              MacroEvent(tMs: 150, type: '0001', code: '014a', value: '00000000'),
              MacroEvent(tMs: 150, type: '0000', code: '0000', value: '00000000'),
            ],
          ),
        ),
      );
      final script = const TriggerScriptBuilder().build(profile);

      expect(script, contains('input swipe 10 10 480 480 150'));
      expect(script, isNot(contains('sendevent')));
    });
  });
}
