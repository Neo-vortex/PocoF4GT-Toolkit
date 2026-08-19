import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/trigger_repository.dart';

enum TriggerTestStatus { idle, running, success, failure }

class TriggerTestState {
  final TriggerTestStatus status;
  final String? label;

  const TriggerTestState({this.status = TriggerTestStatus.idle, this.label});
}

/// Drives one-off "Test" taps used while calibrating a trigger's on-screen
/// position, independent of the persistent background daemon.
class TriggerTestCubit extends Cubit<TriggerTestState> {
  final TriggerRepository _repository;

  TriggerTestCubit({required TriggerRepository repository})
      : _repository = repository,
        super(const TriggerTestState());

  Future<void> testTap(double x, double y, {String? label}) async {
    emit(TriggerTestState(status: TriggerTestStatus.running, label: label));
    final ok = await _repository.testTap(x, y);
    emit(TriggerTestState(
      status: ok ? TriggerTestStatus.success : TriggerTestStatus.failure,
      label: label,
    ));
  }
}
