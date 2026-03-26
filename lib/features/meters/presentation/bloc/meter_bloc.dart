import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../meters/domain/entities/meter.dart';
import '../../../meters/domain/repositories/meter_repository.dart';
import 'meter_event.dart';
import 'meter_state.dart';

class MeterBloc extends Bloc<MeterEvent, MeterState> {
  final MeterRepository repository;
  StreamSubscription? _metersSubscription;

  MeterBloc({required this.repository}) : super(MeterInitial()) {
    on<LoadMeters>(_onLoadMeters);
    on<AddMeter>(_onAddMeter);
    on<UpdateMeter>(_onUpdateMeter);
    on<DeleteMeter>(_onDeleteMeter);
    on<AssignMeterToTenant>(_onAssignMeterToTenant);
    on<RemoveMeterFromTenant>(_onRemoveMeterFromTenant);
    on<_MetersUpdated>((event, emit) => emit(MeterLoaded(event.meters)));
    on<_MetersError>((event, emit) => emit(MeterError(event.error)));
  }

  void _onLoadMeters(LoadMeters event, Emitter<MeterState> emit) async {
    emit(MeterLoading());
    try {
      await _metersSubscription?.cancel();
      _metersSubscription = repository.getMeters().listen(
        (meters) {
          add(_MetersUpdated(meters));
        },
        onError: (error) {
          add(_MetersError(error.toString()));
        },
      );
    } catch (e) {
      emit(MeterError(e.toString()));
    }
  }

  void _onAddMeter(AddMeter event, Emitter<MeterState> emit) async {
    try {
      await repository.addMeter(event.meter);
    } catch (e) {
      emit(MeterError(e.toString()));
    }
  }

  void _onUpdateMeter(UpdateMeter event, Emitter<MeterState> emit) async {
    try {
      await repository.updateMeter(event.meter);
    } catch (e) {
      emit(MeterError(e.toString()));
    }
  }

  void _onDeleteMeter(DeleteMeter event, Emitter<MeterState> emit) async {
    try {
      await repository.deleteMeter(event.meterId);
    } catch (e) {
      emit(MeterError(e.toString()));
    }
  }

  void _onAssignMeterToTenant(AssignMeterToTenant event, Emitter<MeterState> emit) async {
    try {
      await repository.assignMeterToTenant(event.meterTenant);
    } catch (e) {
      emit(MeterError(e.toString()));
    }
  }

  void _onRemoveMeterFromTenant(RemoveMeterFromTenant event, Emitter<MeterState> emit) async {
    try {
      await repository.removeMeterFromTenant(event.id);
    } catch (e) {
      emit(MeterError(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _metersSubscription?.cancel();
    return super.close();
  }
}

class _MetersUpdated extends MeterEvent {
  final List<Meter> meters;
  const _MetersUpdated(this.meters);
}

class _MetersError extends MeterEvent {
  final String error;
  const _MetersError(this.error);
}
