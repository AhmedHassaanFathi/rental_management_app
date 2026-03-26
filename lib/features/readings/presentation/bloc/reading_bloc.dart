import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../readings/domain/entities/meter_reading.dart';
import '../../../readings/domain/repositories/meter_reading_repository.dart';
import 'reading_event.dart';
import 'reading_state.dart';

class ReadingBloc extends Bloc<ReadingEvent, ReadingState> {
  final MeterReadingRepository repository;
  StreamSubscription? _readingsSubscription;

  ReadingBloc({required this.repository}) : super(ReadingInitial()) {
    on<LoadReadingsByMeter>(_onLoadReadingsByMeter);
    on<LoadReadingsByMonth>(_onLoadReadingsByMonth);
    on<AddReading>(_onAddReading);
    on<UpdateReading>(_onUpdateReading);
    on<DeleteReading>(_onDeleteReading);
    on<_ReadingsUpdated>((event, emit) => emit(ReadingLoaded(event.readings)));
    on<_ReadingsError>((event, emit) => emit(ReadingError(event.error)));
  }

  void _onLoadReadingsByMeter(LoadReadingsByMeter event, Emitter<ReadingState> emit) async {
    emit(ReadingLoading());
    try {
      await _readingsSubscription?.cancel();
      _readingsSubscription = repository.getReadingsByMeter(event.meterId).listen(
        (readings) {
          add(_ReadingsUpdated(readings));
        },
        onError: (error) {
          add(_ReadingsError(error.toString()));
        },
      );
    } catch (e) {
      emit(ReadingError(e.toString()));
    }
  }

  void _onLoadReadingsByMonth(LoadReadingsByMonth event, Emitter<ReadingState> emit) async {
    emit(ReadingLoading());
    try {
      await _readingsSubscription?.cancel();
      _readingsSubscription = repository.getReadingsByMonthAndYear(event.month, event.year).listen(
        (readings) {
          add(_ReadingsUpdated(readings));
        },
        onError: (error) {
          add(_ReadingsError(error.toString()));
        },
      );
    } catch (e) {
      emit(ReadingError(e.toString()));
    }
  }

  void _onAddReading(AddReading event, Emitter<ReadingState> emit) async {
    try {
      await repository.addReading(event.reading);
    } catch (e) {
      emit(ReadingError(e.toString()));
    }
  }

  void _onUpdateReading(UpdateReading event, Emitter<ReadingState> emit) async {
    try {
      await repository.updateReading(event.reading);
    } catch (e) {
      emit(ReadingError(e.toString()));
    }
  }

  void _onDeleteReading(DeleteReading event, Emitter<ReadingState> emit) async {
    try {
      await repository.deleteReading(event.readingId);
    } catch (e) {
      emit(ReadingError(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _readingsSubscription?.cancel();
    return super.close();
  }
}

class _ReadingsUpdated extends ReadingEvent {
  final List<MeterReading> readings;
  const _ReadingsUpdated(this.readings);
}

class _ReadingsError extends ReadingEvent {
  final String error;
  const _ReadingsError(this.error);
}
