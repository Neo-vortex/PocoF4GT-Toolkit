import 'dart:convert';

import '../../core/led/aw22xxx_effects.dart';
import '../../core/led/led_paths.dart';
import '../../core/led/led_script_builder.dart';
import '../../core/root/root_shell.dart';
import '../models/daemon_status.dart';
import '../models/led_profile.dart';

/// Everything that touches root / the LED hardware / the background daemon
/// lives behind this repository. BLoCs never call [RootShell] directly.
class LedRepository {
  final RootShell _shell;
  final LedScriptBuilder _builder;

  LedRepository({
    RootShell shell = const RootShell(),
    LedScriptBuilder builder = const LedScriptBuilder(),
  })  : _shell = shell,
        _builder = builder;

  Future<bool> hasRoot() => _shell.hasRoot();

  // ---------------------------------------------------------------------
  // One-off manual tests, independent of the daemon.
  // ---------------------------------------------------------------------

  /// `cfg=1` replays an effect's own baked-in bytes verbatim; the kernel
  /// driver only substitutes `rgb`/`frq` when `cfg` is anything else.
  /// Verified against the actual firmware blobs: effects 1/2/3/4/5 all
  /// read back `rgb` (3/4/5 — Collision/Skyline/Flower — are baked fully
  /// black there, so they're invisible without this), only effect 2
  /// (Breathe) has real bytes in the `frq` range, and 8-18 bake their own
  /// genuine colour that `rgb` must not override. Matches
  /// [LedScriptBuilder]'s `led_apply_effect` so the preview is accurate.
  Future<bool> testEffect(
    int effect, {
    int r = 0,
    int g = 255,
    int b = 0,
    int brightness = 200,
    int imaxIndex = 7,
    int pulseSpeedMs = 1024,
  }) async {
    final colorizable = AwEffects.colorizableIndices.contains(effect);
    final breathing = AwEffects.breathingIndices.contains(effect);
    String rgbBlock = '';
    if (colorizable) {
      final sr = (r * brightness / 255).round();
      final sg = (g * brightness / 255).round();
      final sb = (b * brightness / 255).round();
      // Chip's rgb slot is byte-ordered B,R,G, not R,G,B — see
      // LedScriptBuilder.led_apply_effect for the full explanation.
      final hex = '${sb.toRadixString(16).padLeft(2, '0')}'
          '${sr.toRadixString(16).padLeft(2, '0')}'
          '${sg.toRadixString(16).padLeft(2, '0')}';
      rgbBlock = '''
${breathing ? 'echo $pulseSpeedMs > "\$LED/frq" 2>/dev/null' : ''}
for i in 0 1 2 3 4 5 6 7 8; do
    echo "\$i $hex" > "\$LED/rgb" 2>/dev/null
done
''';
    }
    final cmd = '''
LED="${LedPaths.ledDir}"
echo 0 > "\$LED/hwen" 2>/dev/null
echo 1 > "\$LED/hwen" 2>/dev/null
echo $imaxIndex > "\$LED/imax" 2>/dev/null
$rgbBlock
echo $effect > "\$LED/effect" 2>/dev/null
echo ${colorizable ? 2 : 1} > "\$LED/cfg" 2>/dev/null
''';
    return (await _shell.run(cmd)).ok;
  }

  /// Previews a custom colour by seeding the driver's `rgb` parameter
  /// table and (re)loading effect 1 ("Solid") with `cfg=2` — the only
  /// sysfs path that accepts an arbitrary 24-bit colour. `cfg=1` (used
  /// here originally) instead replays effect 1's own baked-in colour
  /// (white) regardless of `rgb`. See [LedScriptBuilder]'s
  /// `led_apply_color` for the full explanation, including why this
  /// replaced a direct `task0` write in the first place.
  Future<bool> testColor(
    int r,
    int g,
    int b,
    int brightness, {
    int imaxIndex = 7,
  }) async {
    final sr = (r * brightness / 255).round();
    final sg = (g * brightness / 255).round();
    final sb = (b * brightness / 255).round();
    // Chip's rgb slot is byte-ordered B,R,G, not R,G,B — see
    // LedScriptBuilder.led_apply_effect for the full explanation.
    final hex = '${sb.toRadixString(16).padLeft(2, '0')}'
        '${sr.toRadixString(16).padLeft(2, '0')}'
        '${sg.toRadixString(16).padLeft(2, '0')}';
    final cmd = '''
LED="${LedPaths.ledDir}"
echo 0 > "\$LED/hwen" 2>/dev/null
echo 1 > "\$LED/hwen" 2>/dev/null
echo $imaxIndex > "\$LED/imax" 2>/dev/null
for i in 0 1 2 3 4 5 6 7 8; do
    echo "\$i $hex" > "\$LED/rgb" 2>/dev/null
done
echo 1 > "\$LED/effect" 2>/dev/null
echo 2 > "\$LED/cfg" 2>/dev/null
''';
    return (await _shell.run(cmd)).ok;
  }

  Future<bool> turnOffNow() async {
    final cmd = '''
LED="${LedPaths.ledDir}"
echo 0 > "\$LED/brightness" 2>/dev/null
echo 0 > "\$LED/hwen" 2>/dev/null
''';
    return (await _shell.run(cmd)).ok;
  }

  // ---------------------------------------------------------------------
  // Background daemon lifecycle.
  // ---------------------------------------------------------------------

  Future<bool> start(LedProfile profile) async {
    final script = _builder.build(profile);
    final b64 = base64Encode(utf8.encode(script));
    final cmd = '''
mkdir -p ${LedPaths.baseDir}
if [ -f ${LedPaths.pidFile} ]; then
  OLDPID=\$(cat ${LedPaths.pidFile} 2>/dev/null)
  [ -n "\$OLDPID" ] && kill "\$OLDPID" 2>/dev/null
fi
echo "$b64" | base64 -d > ${LedPaths.scriptFile}
chmod 755 ${LedPaths.scriptFile}
touch ${LedPaths.enabledMarker}
rm -f ${LedPaths.statusFile}
nohup sh ${LedPaths.scriptFile} > ${LedPaths.logFile} 2>&1 &
sleep 1
[ -f ${LedPaths.pidFile} ] && kill -0 \$(cat ${LedPaths.pidFile}) 2>/dev/null && echo OK
''';
    final result = await _shell.run(cmd, timeout: const Duration(seconds: 20));
    return result.ok && result.stdout.contains('OK');
  }

  Future<bool> stop() async {
    final cmd = '''
if [ -f ${LedPaths.pidFile} ]; then
  PID=\$(cat ${LedPaths.pidFile} 2>/dev/null)
  [ -n "\$PID" ] && kill "\$PID" 2>/dev/null
fi
rm -f ${LedPaths.enabledMarker} ${LedPaths.pidFile}
LED="${LedPaths.ledDir}"
echo 0 > "\$LED/brightness" 2>/dev/null
echo 0 > "\$LED/hwen" 2>/dev/null
''';
    return (await _shell.run(cmd, timeout: const Duration(seconds: 15))).ok;
  }

  Future<DaemonStatus> pollStatus() async {
    final cmd = '''
RUNNING=0
if [ -f ${LedPaths.pidFile} ]; then
  PID=\$(cat ${LedPaths.pidFile} 2>/dev/null)
  [ -n "\$PID" ] && kill -0 "\$PID" 2>/dev/null && RUNNING=1
fi
echo "RUNNING=\$RUNNING"
cat ${LedPaths.statusFile} 2>/dev/null
''';
    final result = await _shell.run(cmd, timeout: const Duration(seconds: 10));
    if (!result.ok) return DaemonStatus.stopped;

    final lines = result.stdout.split('\n');
    final running = lines.isNotEmpty && lines.first.trim() == 'RUNNING=1';
    final statusLine = lines.length > 1 ? lines.sublist(1).join('\n') : '';
    if (statusLine.trim().isEmpty) {
      return DaemonStatus(running: running);
    }
    return DaemonStatus.parse(statusLine, running: running);
  }
}
