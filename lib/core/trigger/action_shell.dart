import 'dart:math' as math;

import '../../data/models/trigger_action.dart';

/// Turns one [TriggerAction] into the shell it takes to actually do it.
/// Shared by [TriggerScriptBuilder] (baking it into the daemon) and
/// [TriggerRepository] (running it once for the "Test" button), so a
/// preview always matches what really fires.
String oneShotActionShell(TriggerAction a) {
  switch (a.type) {
    case TriggerActionType.none:
      return ':';
    case TriggerActionType.tap:
    case TriggerActionType.hold:
      // hold shouldn't reach here in gesture slots (the UI only offers it
      // for Direct mode) — fall back to a plain tap rather than no-op.
      return 'input tap ${a.x.round()} ${a.y.round()} 2>/dev/null';
    case TriggerActionType.macro:
      return macroActionShell(a.macro);
    case TriggerActionType.lock:
      return 'input keyevent 26 2>/dev/null';
    case TriggerActionType.volumeUp:
      return 'input keyevent 24 2>/dev/null';
    case TriggerActionType.volumeDown:
      return 'input keyevent 25 2>/dev/null';
    case TriggerActionType.back:
      return 'input keyevent 4 2>/dev/null';
    case TriggerActionType.home:
      return 'input keyevent 3 2>/dev/null';
    case TriggerActionType.recents:
      return 'input keyevent 187 2>/dev/null';
    case TriggerActionType.screenshot:
      return 'mkdir -p /sdcard/Pictures/Screenshots 2>/dev/null\n'
          '    screencap -p "/sdcard/Pictures/Screenshots/Screenshot_\$(date +%Y%m%d_%H%M%S).png" 2>/dev/null';
    case TriggerActionType.launchApp:
      return 'monkey -p ${shellQuote(a.packageName)} '
          '-c android.intent.category.LAUNCHER 1 >/dev/null 2>&1';
  }
}

String directDownActionShell(TriggerAction a) {
  if (a.type == TriggerActionType.hold) {
    return 'input motionevent DOWN ${a.x.round()} ${a.y.round()} 2>/dev/null';
  }
  return oneShotActionShell(a);
}

String directUpActionShell(TriggerAction a) {
  if (a.type == TriggerActionType.hold) {
    return 'input motionevent UP ${a.x.round()} ${a.y.round()} 2>/dev/null';
  }
  return ':';
}

// The touch panel's raw device-unit range, as reported by its ABS_MT_
// POSITION_X/Y absinfo — 10x the pixel resolution, a fixed property of
// the "fts" controller itself (unlike screen resolution, which a user
// could change via display settings), so it's safe to hardcode.
const int _rawMaxX = 10799;
const int _rawMaxY = 23999;

// This app is already tailored to one specific phone (see xm_gamekey in
// TriggerScriptBuilder) — its panel resolution is fixed here too.
const int _screenW = 1080;
const int _screenH = 2400;

int _toScreenX(int raw) => (raw * _screenW / _rawMaxX).round();
int _toScreenY(int raw) => (raw * _screenH / _rawMaxY).round();

class _TouchPoint {
  final int tMs;
  final int x;
  final int y;
  const _TouchPoint(this.tMs, this.x, this.y);
}

/// One continuous finger-down-to-finger-up segment of a recording.
class _Stroke {
  final List<_TouchPoint> points;
  const _Stroke(this.points);
}

/// Replaying the raw captured event stream verbatim through `sendevent`
/// doesn't work on this phone: its ROM rejects synthetic writes to the
/// real touch panel and its readable mirror alike — confirmed on-device
/// by replaying an exact, real, physically-captured tap to both and
/// seeing no effect from either, while Android's own `input` command
/// (already used for [TriggerActionType.hold]) reliably does. So a
/// recording is reconstructed into gesture-level `input tap`/`input
/// swipe` calls instead — coarser than a byte-exact replay (multi-touch
/// isn't representable this way either, since `input` only drives one
/// pointer), but it's the only mechanism that's actually observed to
/// register a touch here, and it's what the shoulder-trigger use case
/// (single-finger taps and swipes) needs.
String macroActionShell(List<MacroEvent> events) {
  final strokes = _extractStrokes(events);
  if (strokes.isEmpty) return ':';
  final buffer = StringBuffer();
  int? lastEndMs;
  for (final stroke in strokes) {
    final first = stroke.points.first;
    final last = stroke.points.last;
    if (lastEndMs != null) {
      final gapMs = first.tMs - lastEndMs;
      if (gapMs >= 8) {
        buffer.writeln('    sleep ${(gapMs / 1000).toStringAsFixed(3)}');
      }
    }
    final dx = (last.x - first.x).abs();
    final dy = (last.y - first.y).abs();
    if (stroke.points.length <= 1 || (dx < 24 && dy < 24)) {
      buffer.writeln('    input tap ${first.x} ${first.y} 2>/dev/null');
    } else {
      final durationMs = math.max(50, last.tMs - first.tMs);
      buffer.writeln(
          '    input swipe ${first.x} ${first.y} ${last.x} ${last.y} $durationMs 2>/dev/null');
    }
    lastEndMs = last.tMs;
  }
  return buffer.toString().trimRight();
}

/// Walks the raw event list, tracking the live ABS_MT_POSITION_X/Y and
/// BTN_TOUCH state, and collapses each down-to-up segment into a list of
/// screen-pixel waypoints (deduped, one per SYN_REPORT while the finger
/// is down). Points are only sampled on SYN_REPORT — not on the BTN_TOUCH
/// event itself — because on this panel BTN_TOUCH arrives *before* that
/// frame's position update, so sampling any earlier would read stale
/// coordinates left over from the previous stroke.
List<_Stroke> _extractStrokes(List<MacroEvent> events) {
  final strokes = <_Stroke>[];
  var points = <_TouchPoint>[];
  int? curXRaw;
  int? curYRaw;
  var down = false;
  for (final e in events) {
    if (e.type == '0003') {
      final value = int.parse(e.value, radix: 16);
      if (e.code == '0035') curXRaw = value; // ABS_MT_POSITION_X
      if (e.code == '0036') curYRaw = value; // ABS_MT_POSITION_Y
    } else if (e.type == '0001' && e.code == '014a') {
      // BTN_TOUCH
      final pressed = e.value != '00000000';
      if (pressed && !down) {
        down = true;
        points = [];
      } else if (!pressed && down) {
        down = false;
        if (points.isNotEmpty) strokes.add(_Stroke(points));
        points = [];
      }
    } else if (e.type == '0000' && e.code == '0000') {
      // SYN_REPORT
      if (down && curXRaw != null && curYRaw != null) {
        final sx = _toScreenX(curXRaw);
        final sy = _toScreenY(curYRaw);
        if (points.isEmpty || points.last.x != sx || points.last.y != sy) {
          points.add(_TouchPoint(e.tMs, sx, sy));
        }
      }
    }
  }
  return strokes;
}

String shellQuote(String s) => "'${s.replaceAll("'", "'\\''")}'";
