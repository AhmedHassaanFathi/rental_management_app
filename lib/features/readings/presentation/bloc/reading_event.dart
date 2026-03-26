import 'package:equatable/equatable.dart';
import '../../../readings/domain/entities/meter_reading.dart';

abstract class ReadingEvent extends Equatable {
  const ReadingEvent();

  @override
  List<Object> get props => [];
}

class LoadReadingsByMeter extends ReadingEvent {
  final String meterId;

  const LoadReadingsByMeter(this.meterId);

  @override
  List<Object> get props => [meterId];
}

class LoadReadingsByMonth extends ReadingEvent {
  final int month;
  final int year;

  const LoadReadingsByMonth(this.month, this.year);

  @override
  List<Object> get props => [month, year];
}

class AddReading extends ReadingEvent {
  final MeterReading reading;

  const AddReading(this.reading);

  @override
  List<Object> get props => [reading];
}

class UpdateReading extends ReadingEvent {
  final MeterReading reading;

  const UpdateReading(this.reading);

  @override
  List<Object> get props => [reading];
}

class DeleteReading extends ReadingEvent {
  final String readingId;

  const DeleteReading(this.readingId);

  @override
  List<Object> get props => [readingId];
}
