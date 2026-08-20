import '../../core/root/root_shell.dart';
import '../../core/trigger/touch_device.dart';
import '../../core/trigger/trigger_paths.dart';
import '../models/trigger_action.dart';

/// Records a tap/swipe sequence by snooping a touch input device with
/// `getevent` — the same trick the trigger daemon uses on `xm_gamekey`,
/// just pointed at the touch panel instead. Recording captures the
/// literal event stream (coordinates, multi-touch slots, and timing)
/// rather than reconstructing gestures from scratch, so swipes and
/// multi-finger input come along for free — replay just plays the same
/// stream back through `sendevent`.
///
/// Recording and replay deliberately use different device-finder
/// functions ([findRecordTouchDeviceFn] here vs [findTouchDeviceFn] in
/// the daemon/test-action code) — see that file's doc comment for why
/// the readable device and the writable one aren't the same node on this
/// phone.
class MacroRepository {
  final RootShell _shell;

  const MacroRepository({RootShell shell = const RootShell()})
      : _shell = shell;

  static const String _logFile = '${TriggerPaths.baseDir}/macro_rec.log';
  static const String _pidFile = '${TriggerPaths.baseDir}/macro_rec.pid';

  /// Starts capturing raw touch events in the background. Returns false
  /// if no touchscreen device could be found.
  Future<bool> startRecording() async {
    final cmd = '''
mkdir -p ${TriggerPaths.baseDir} 2>/dev/null
rm -f $_logFile $_pidFile 2>/dev/null
$findRecordTouchDeviceFn
DEV="\$(find_record_touch_device)"
if [ -z "\$DEV" ]; then
    echo NODEV
    exit 1
fi
nohup getevent -t "\$DEV" > $_logFile 2>/dev/null &
echo \$! > $_pidFile
echo OK
''';
    final result = await _shell.run(cmd, timeout: const Duration(seconds: 10));
    return result.ok && result.stdout.contains('OK');
  }

  /// Stops the capture and parses whatever was recorded into a replayable
  /// event list. The first captured event is treated as t=0.
  Future<List<MacroEvent>> stopRecording() async {
    final cmd = '''
if [ -f $_pidFile ]; then
    PID=\$(cat $_pidFile 2>/dev/null)
    [ -n "\$PID" ] && kill "\$PID" 2>/dev/null
fi
sleep 0.2
cat $_logFile 2>/dev/null
rm -f $_logFile $_pidFile 2>/dev/null
''';
    final result = await _shell.run(cmd, timeout: const Duration(seconds: 10));
    if (!result.ok) return const [];
    return _parse(result.stdout);
  }

  Future<void> cancelRecording() async {
    final cmd = '''
if [ -f $_pidFile ]; then
    PID=\$(cat $_pidFile 2>/dev/null)
    [ -n "\$PID" ] && kill "\$PID" 2>/dev/null
fi
rm -f $_logFile $_pidFile 2>/dev/null
''';
    await _shell.run(cmd);
  }

  // `getevent -t` (no -l) prints one line per raw event, e.g.
  // "[   68160.005148] 0003 0039 00000d91" — type/code/value all as hex.
  // Some builds prefix the device path first ("/dev/input/event5: ..."),
  // so that prefix is optional here rather than assumed either way.
  static final _lineRe = RegExp(
    r'^(?:\S+:\s+)?\[\s*(\d+)\.(\d+)\]\s+([0-9a-fA-F]+)\s+([0-9a-fA-F]+)\s+([0-9a-fA-F]+)\s*$',
  );

  List<MacroEvent> _parse(String raw) {
    final events = <MacroEvent>[];
    int? firstMs;
    for (final rawLine in raw.split('\n')) {
      final line = rawLine.trim();
      if (line.isEmpty) continue;
      final m = _lineRe.firstMatch(line);
      if (m == null) continue;
      final secs = int.parse(m.group(1)!);
      final fracDigits = m.group(2)!;
      final micros =
          int.parse(fracDigits.padRight(6, '0').substring(0, 6));
      final ms = secs * 1000 + micros ~/ 1000;
      firstMs ??= ms;
      events.add(MacroEvent(
        tMs: ms - firstMs,
        type: m.group(3)!.padLeft(4, '0'),
        code: m.group(4)!.padLeft(4, '0'),
        value: m.group(5)!.padLeft(8, '0'),
      ));
    }
    return events;
  }
}
