import 'package:equatable/equatable.dart';
import '../../../readings/domain/entities/meter_reading.dart';

abstract class ReadingState extends Equatable {
  const ReadingState();

  @override
  List<Object> get props => [];
}

class ReadingInitial extends ReadingState {}

class ReadingLoading extends ReadingState {}

class ReadingLoaded extends ReadingState {
  final List<MeterReading> readings;

  const ReadingLoaded(this.readings);

  @override
  List<Object> get props => [readings];
}

class ReadingError extends ReadingState {
  final String message;

  const ReadingError(this.message);

  @override
  List<Object> get props => [message];
}
