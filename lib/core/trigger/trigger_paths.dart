/// Filesystem constants for the trigger-to-touch daemon, mirroring
/// [LedPaths]'s pattern so the app and the generated shell script always
/// agree on where things live.
class TriggerPaths {
  TriggerPaths._();

  static const String baseDir = '/data/local/tmp/f4gt_triggers';
  static const String scriptFile = '$baseDir/daemon.sh';
  static const String pidFile = '$baseDir/daemon.pid';
  static const String statusFile = '$baseDir/status.txt';
  static const String enabledMarker = '$baseDir/enabled';
  static const String logFile = '$baseDir/daemon.log';
}
