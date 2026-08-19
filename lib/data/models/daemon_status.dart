import 'package:equatable/equatable.dart';

enum LedTarget { off, full, charging, lowBatt, notif, unknown }

LedTarget parseLedTarget(String raw) {
  switch (raw.trim()) {
    case 'full':
      return LedTarget.full;
    case 'charging':
      return LedTarget.charging;
    case 'lowbatt':
      return LedTarget.lowBatt;
    case 'notif':
      return LedTarget.notif;
    case 'off':
      return LedTarget.off;
    default:
      return LedTarget.unknown;
  }
}

/// Parsed snapshot of the daemon's `status.txt` heartbeat file, plus
/// whether the daemon process itself is alive.
class DaemonStatus extends Equatable {
  final bool running;
  final String? timestamp;
  final String? battStatus;
  final int? capacity;
  final int? notifCount;
  final bool? screenOff;
  final LedTarget target;

  const DaemonStatus({
    required this.running,
    this.timestamp,
    this.battStatus,
    this.capacity,
    this.notifCount,
    this.screenOff,
    this.target = LedTarget.unknown,
  });

  static const stopped = DaemonStatus(running: false);

  /// Parses a line like:
  /// `TS=14:32:10 BATT=Charging CAP=54 CNT=2 SCR=0 TARGET=charging`
  factory DaemonStatus.parse(String line, {required bool running}) {
    final fields = <String, String>{};
    for (final token in line.trim().split(RegExp(r'\s+'))) {
      final idx = token.indexOf('=');
      if (idx <= 0) continue;
      fields[token.substring(0, idx)] = token.substring(idx + 1);
    }
    return DaemonStatus(
      running: running,
      timestamp: fields['TS'],
      battStatus: fields['BATT'],
      capacity: int.tryParse(fields['CAP'] ?? ''),
      notifCount: int.tryParse(fields['CNT'] ?? ''),
      screenOff: fields['SCR'] == '1',
      target: parseLedTarget(fields['TARGET'] ?? ''),
    );
  }

  @override
  List<Object?> get props =>
      [running, timestamp, battStatus, capacity, notifCount, screenOff, target];
}
