import '../../data/models/trigger_action.dart';
import '../../data/models/trigger_profile.dart';

abstract class TriggerEvent {
  const TriggerEvent();
}

class TriggerLoadRequested extends TriggerEvent {
  const TriggerLoadRequested();
}

class TriggerResetRequested extends TriggerEvent {
  const TriggerResetRequested();
}

class TriggerSideEnabledChanged extends TriggerEvent {
  final bool isLeft;
  final bool value;
  const TriggerSideEnabledChanged(this.isLeft, this.value);
}

class TriggerSideModeChanged extends TriggerEvent {
  final bool isLeft;
  final TriggerSideMode mode;
  const TriggerSideModeChanged(this.isLeft, this.mode);
}

/// Binds [action] to one slot (direct, tap, long-press or double-press)
/// on one side.
class TriggerActionSet extends TriggerEvent {
  final bool isLeft;
  final TriggerSlot slot;
  final TriggerAction action;
  const TriggerActionSet(this.isLeft, this.slot, this.action);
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
