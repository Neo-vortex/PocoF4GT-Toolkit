import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/led_repository.dart';

enum LedTestStatus { idle, running, success, failure }

class LedTestState {
  final LedTestStatus status;
  final String? label;

  const LedTestState({this.status = LedTestStatus.idle, this.label});
}

/// Drives one-off, immediate LED preview commands (used by "Test" buttons
/// throughout the UI) independent of the persistent background daemon.
class LedTestCubit extends Cubit<LedTestState> {
  final LedRepository _repository;

  LedTestCubit({required LedRepository repository})
      : _repository = repository,
        super(const LedTestState());

  Future<void> testEffect(
    int effect, {
    String? label,
    int r = 0,
    int g = 255,
    int b = 0,
    int brightness = 200,
    int imaxIndex = 7,
    int pulseSpeedMs = 1024,
  }) async {
    emit(LedTestState(status: LedTestStatus.running, label: label));
    final ok = await _repository.testEffect(
      effect,
      r: r,
      g: g,
      b: b,
      brightness: brightness,
      imaxIndex: imaxIndex,
      pulseSpeedMs: pulseSpeedMs,
    );
    emit(LedTestState(
      status: ok ? LedTestStatus.success : LedTestStatus.failure,
      label: label,
    ));
  }

  Future<void> testColor(
    int r,
    int g,
    int b,
    int brightness, {
    String? label,
    int imaxIndex = 7,
  }) async {
    emit(LedTestState(status: LedTestStatus.running, label: label));
    final ok =
        await _repository.testColor(r, g, b, brightness, imaxIndex: imaxIndex);
    emit(LedTestState(
      status: ok ? LedTestStatus.success : LedTestStatus.failure,
      label: label,
    ));
  }

  Future<void> turnOff() async {
    emit(const LedTestState(status: LedTestStatus.running, label: 'Off'));
    final ok = await _repository.turnOffNow();
    emit(LedTestState(
      status: ok ? LedTestStatus.success : LedTestStatus.failure,
      label: 'Off',
    ));
  }
}
