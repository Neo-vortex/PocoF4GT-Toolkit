/// Filesystem constants shared between the Dart app and the generated
/// daemon shell script. Keeping every path in one place means the app and
/// the boot receiver (Kotlin) always agree on where things live.
class LedPaths {
  LedPaths._();

  static const String ledDir = '/sys/class/leds/aw22xxx_led';
  static const String battStatus = '/sys/class/power_supply/battery/status';
  static const String battCapacity = '/sys/class/power_supply/battery/capacity';

  static const String baseDir = '/data/local/tmp/f4gt_led';
  static const String scriptFile = '$baseDir/daemon.sh';
  static const String pidFile = '$baseDir/daemon.pid';
  static const String statusFile = '$baseDir/status.txt';
  static const String enabledMarker = '$baseDir/enabled';
  static const String logFile = '$baseDir/daemon.log';
}
