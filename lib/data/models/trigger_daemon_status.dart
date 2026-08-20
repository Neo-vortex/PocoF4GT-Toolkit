import 'package:equatable/equatable.dart';

enum TriggerLastEvent {
  none,
  leftDown,
  leftUp,
  leftTap,
  leftLong,
  leftDouble,
  rightDown,
  rightUp,
  rightTap,
  rightLong,
  rightDouble,
}

TriggerLastEvent _parseLastEvent(String raw) {
  switch (raw.trim()) {
    case 'left_down':
      return TriggerLastEvent.leftDown;
    case 'left_up':
      return TriggerLastEvent.leftUp;
    case 'left_tap':
      return TriggerLastEvent.leftTap;
    case 'left_long':
      return TriggerLastEvent.leftLong;
    case 'left_double':
      return TriggerLastEvent.leftDouble;
    case 'right_down':
      return TriggerLastEvent.rightDown;
    case 'right_up':
      return TriggerLastEvent.rightUp;
    case 'right_tap':
      return TriggerLastEvent.rightTap;
    case 'right_long':
      return TriggerLastEvent.rightLong;
    case 'right_double':
      return TriggerLastEvent.rightDouble;
    default:
      return TriggerLastEvent.none;
  }
}

/// Parsed snapshot of the trigger daemon's `status.txt` heartbeat, plus
/// whether the daemon process itself is alive.
class TriggerDaemonStatus extends Equatable {
  final bool running;
  final String? timestamp;
  final bool deviceFound;
  final String? errorMessage;
  final TriggerLastEvent lastEvent;

  const TriggerDaemonStatus({
    required this.running,
    this.timestamp,
    this.deviceFound = true,
    this.errorMessage,
    this.lastEvent = TriggerLastEvent.none,
  });

  static const stopped = TriggerDaemonStatus(running: false);

  /// Parses a line like:
  /// `TS=14:32:10 STATE=watching DEV=/dev/input/event5 LAST=left_tap`
  /// or the error form `TS=14:32:10 STATE=error MSG=xm_gamekey_not_found`.
  factory TriggerDaemonStatus.parse(String line, {required bool running}) {
    final fields = <String, String>{};
    for (final token in line.trim().split(RegExp(r'\s+'))) {
      final idx = token.indexOf('=');
      if (idx <= 0) continue;
      fields[token.substring(0, idx)] = token.substring(idx + 1);
    }
    final state = fields['STATE'];
    return TriggerDaemonStatus(
      running: running,
      timestamp: fields['TS'],
      deviceFound: state != 'error',
      errorMessage: state == 'error' ? fields['MSG'] : null,
      lastEvent: _parseLastEvent(fields['LAST'] ?? ''),
    );
  }

  @override
  List<Object?> get props =>
      [running, timestamp, deviceFound, errorMessage, lastEvent];
}
