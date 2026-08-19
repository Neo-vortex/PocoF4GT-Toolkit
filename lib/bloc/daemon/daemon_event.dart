import '../../data/models/led_profile.dart';

abstract class DaemonEvent {
  const DaemonEvent();
}

/// Start (or restart, to hot-apply new settings) the background daemon.
class DaemonStartRequested extends DaemonEvent {
  final LedProfile profile;
  const DaemonStartRequested(this.profile);
}

class DaemonStopRequested extends DaemonEvent {
  const DaemonStopRequested();
}

/// Internal: fired by the polling timer and on-demand refreshes.
class DaemonStatusPolled extends DaemonEvent {
  const DaemonStatusPolled();
}
