abstract class TriggerEvent {
  const TriggerEvent();
}

class TriggerLoadRequested extends TriggerEvent {
  const TriggerLoadRequested();
}

class TriggerResetRequested extends TriggerEvent {
  const TriggerResetRequested();
}

class TriggerLeftEnabledChanged extends TriggerEvent {
  final bool value;
  const TriggerLeftEnabledChanged(this.value);
}

class TriggerLeftPositionChanged extends TriggerEvent {
  final double x;
  final double y;
  const TriggerLeftPositionChanged(this.x, this.y);
}

class TriggerRightEnabledChanged extends TriggerEvent {
  final bool value;
  const TriggerRightEnabledChanged(this.value);
}

class TriggerRightPositionChanged extends TriggerEvent {
  final double x;
  final double y;
  const TriggerRightPositionChanged(this.x, this.y);
}

class TriggerStartOnBootChanged extends TriggerEvent {
  final bool value;
  const TriggerStartOnBootChanged(this.value);
}

class TriggerStartRequested extends TriggerEvent {
  const TriggerStartRequested();
}

class TriggerStopRequested extends TriggerEvent {
  const TriggerStopRequested();
}

/// Internal: fired by the polling timer.
class TriggerStatusPolled extends TriggerEvent {
  const TriggerStatusPolled();
}
