import 'dart:convert';

import '../../core/root/root_shell.dart';
import '../../core/trigger/action_shell.dart';
import '../../core/trigger/kill_tree.dart';
import '../../core/trigger/trigger_paths.dart';
import '../../core/trigger/trigger_script_builder.dart';
import '../models/trigger_action.dart';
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

  /// Fires one [action] immediately — used by the "Test" button while
  /// editing a trigger, independent of whether the daemon is running.
  /// [TriggerActionType.hold] gets a brief DOWN/sleep/UP so it's visible
  /// on screen; everything else uses the exact shell the daemon would run
  /// for it, via [oneShotActionShell]/[directDownActionShell], so the
  /// preview always matches the real behaviour.
  Future<bool> testAction(TriggerAction action) async {
    final cmd = action.type == TriggerActionType.hold
        ? '${directDownActionShell(action)}\nsleep 0.3\n${directUpActionShell(action)}'
        : oneShotActionShell(action);
    return (await _shell.run(cmd, timeout: const Duration(seconds: 15))).ok;
  }

  Future<bool> start(TriggerProfile profile) async {
    final script = _builder.build(profile);
    final b64 = base64Encode(utf8.encode(script));
    final cmd = '''
$killTreeFn
mkdir -p ${TriggerPaths.baseDir}
if [ -f ${TriggerPaths.pidFile} ]; then
  OLDPID=\$(cat ${TriggerPaths.pidFile} 2>/dev/null)
  [ -n "\$OLDPID" ] && kill_tree "\$OLDPID"
fi
pkill -f "sh ${TriggerPaths.scriptFile}" 2>/dev/null
# Belt-and-braces cleanup for anything orphaned by a version of this app
# that had the kill_tree bug — a stray watcher from before this fix has
# no PID this app still remembers, so it can only be found by pattern.
pkill -f "getevent -l /dev/input" 2>/dev/null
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
$killTreeFn
PID=""
if [ -f ${TriggerPaths.pidFile} ]; then
  PID=\$(cat ${TriggerPaths.pidFile} 2>/dev/null)
  [ -n "\$PID" ] && kill_tree "\$PID"
fi
pkill -f "sh ${TriggerPaths.scriptFile}" 2>/dev/null
# Belt-and-braces cleanup for anything orphaned by a version of this app
# that had the kill_tree bug — a stray watcher from before this fix has
# no PID this app still remembers, so it can only be found by pattern.
pkill -f "getevent -l /dev/input" 2>/dev/null
rm -f ${TriggerPaths.enabledMarker} ${TriggerPaths.pidFile}
# Deleting the pidfile above means pollStatus can no longer tell whether
# the kill actually worked, so check it here, against the PID this
# command captured itself, and report the truth back before it's lost.
sleep 0.2
if [ -n "\$PID" ] && kill -0 "\$PID" 2>/dev/null; then
  echo STILL_ALIVE
else
  echo OK
fi
''';
    final result = await _shell.run(cmd, timeout: const Duration(seconds: 15));
    return result.ok && result.stdout.contains('OK') &&
        !result.stdout.contains('STILL_ALIVE');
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
