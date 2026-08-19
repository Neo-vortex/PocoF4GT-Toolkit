import 'package:equatable/equatable.dart';

enum RootAccessStatus { unknown, checking, granted, denied }

class RootAccessState extends Equatable {
  final RootAccessStatus status;

  const RootAccessState(this.status);

  const RootAccessState.unknown() : status = RootAccessStatus.unknown;

  bool get isGranted => status == RootAccessStatus.granted;

  @override
  List<Object?> get props => [status];
}
