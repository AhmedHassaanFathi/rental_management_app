import 'package:equatable/equatable.dart';
import '../../../meters/domain/entities/meter.dart';

abstract class MeterState extends Equatable {
  const MeterState();

  @override
  List<Object?> get props => [];
}

class MeterInitial extends MeterState {}

class MeterLoading extends MeterState {}

class MeterLoaded extends MeterState {
  final List<Meter> meters;

  const MeterLoaded(this.meters);

  @override
  List<Object?> get props => [meters];
}

class MeterError extends MeterState {
  final String message;

  const MeterError(this.message);

  @override
  List<Object?> get props => [message];
}
