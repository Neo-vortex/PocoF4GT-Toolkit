import 'dart:convert';

import '../../core/root/root_shell.dart';
import '../../core/trigger/trigger_paths.dart';
import '../../core/trigger/trigger_script_builder.dart';
import '../models/trigger_daemon_status.dart';
import '../models/trigger_profile.dart';

/// Everything that touches root / the trigger-watcher daemon lives behind
/// this repository, mirroring [LedRepository]'s shape.
class TriggerRepository {
  final RootShell _shell;
  final TriggerScriptBuilder _builder;

  TriggerRepository({
    RootShell shell = const RootShell(),
    TriggerScriptBuilder builder = const TriggerScriptBuilder(),
  })  : _shell = shell,
        _builder = builder;

  /// Fires one immediate synthetic tap-and-release at (x, y) — used by the
  /// "Test" button when calibrating a trigger's position, independent of
  /// whether the daemon is running.
  ///
  /// Uses `input tap`, not `input motionevent DOWN`/`UP` split across two
  /// separate `su -c` invocations: `tap` is a single atomic DOWN+UP the OS
  /// guarantees lands at exactly (x, y), whereas motionevent's DOWN/UP
  /// pairing depends on both calls being tied to the same injection
  /// session — two independent process launches aren't guaranteed to be.
  /// The real daemon still uses motionevent DOWN/UP (see
  /// [TriggerScriptBuilder]) because it genuinely needs to hold the touch
  /// open for a variable, unknown duration; a one-shot test doesn't.
  Future<bool> testTap(double x, double y) async {
    final ix = x.round();
    final iy = y.round();
    final cmd = 'input tap $ix $iy 2>/dev/null';
    return (await _shell.run(cmd)).ok;
  }

  Future<bool> start(TriggerProfile profile) async {
    final script = _builder.build(profile);
    final b64 = base64Encode(utf8.encode(script));
    final cmd = '''
mkdir -p ${TriggerPaths.baseDir}
if [ -f ${TriggerPaths.pidFile} ]; then
  OLDPID=\$(cat ${TriggerPaths.pidFile} 2>/dev/null)
  [ -n "\$OLDPID" ] && kill "\$OLDPID" 2>/dev/null
fi
echo "$b64" | base64 -d > ${TriggerPaths.scriptFile}
chmod 755 ${TriggerPaths.scriptFile}
touch ${TriggerPaths.enabledMarker}
rm -f ${TriggerPaths.statusFile}
nohup sh ${TriggerPaths.scriptFile} > ${TriggerPaths.logFile} 2>&1 &
sleep 1
[ -f ${TriggerPaths.pidFile} ] && kill -0 \$(cat ${TriggerPaths.pidFile}) 2>/dev/null && echo OK
''';
    final result = await _shell.run(cmd, timeout: const Duration(seconds: 20));
    return result.ok && result.stdout.contains('OK');
  }

  Future<bool> stop() async {
    final cmd = '''
if [ -f ${TriggerPaths.pidFile} ]; then
  PID=\$(cat ${TriggerPaths.pidFile} 2>/dev/null)
  [ -n "\$PID" ] && kill "\$PID" 2>/dev/null
fi
rm -f ${TriggerPaths.enabledMarker} ${TriggerPaths.pidFile}
''';
    return (await _shell.run(cmd, timeout: const Duration(seconds: 15))).ok;
  }

  Future<TriggerDaemonStatus> pollStatus() async {
    final cmd = '''
RUNNING=0
if [ -f ${TriggerPaths.pidFile} ]; then
  PID=\$(cat ${TriggerPaths.pidFile} 2>/dev/null)
  [ -n "\$PID" ] && kill -0 "\$PID" 2>/dev/null && RUNNING=1
fi
echo "RUNNING=\$RUNNING"
cat ${TriggerPaths.statusFile} 2>/dev/null
''';
    final result = await _shell.run(cmd, timeout: const Duration(seconds: 10));
    if (!result.ok) return TriggerDaemonStatus.stopped;

    final lines = result.stdout.split('\n');
    final running = lines.isNotEmpty && lines.first.trim() == 'RUNNING=1';
    final statusLine = lines.length > 1 ? lines.sublist(1).join('\n') : '';
    if (statusLine.trim().isEmpty) {
      return TriggerDaemonStatus(running: running);
    }
    return TriggerDaemonStatus.parse(statusLine, running: running);
  }
}
