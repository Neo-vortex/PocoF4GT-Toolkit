import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/led_repository.dart';
import 'root_access_event.dart';
import 'root_access_state.dart';

class RootAccessBloc extends Bloc<RootAccessEvent, RootAccessState> {
  final LedRepository _repository;

  RootAccessBloc({required LedRepository repository})
      : _repository = repository,
        super(const RootAccessState.unknown()) {
    on<RootAccessCheckRequested>(_onCheckRequested);
  }

  Future<void> _onCheckRequested(
    RootAccessCheckRequested event,
    Emitter<RootAccessState> emit,
  ) async {
    emit(const RootAccessState(RootAccessStatus.checking));
    final granted = await _repository.hasRoot();
    emit(RootAccessState(
      granted ? RootAccessStatus.granted : RootAccessStatus.denied,
    ));
  }
}
