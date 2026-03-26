import 'package:equatable/equatable.dart';
import '../../../meters/domain/entities/meter.dart';
import '../../../meters/domain/entities/meter_tenant.dart';

abstract class MeterEvent extends Equatable {
  const MeterEvent();

  @override
  List<Object?> get props => [];
}

class LoadMeters extends MeterEvent {}

class AddMeter extends MeterEvent {
  final Meter meter;

  const AddMeter(this.meter);

  @override
  List<Object?> get props => [meter];
}

class UpdateMeter extends MeterEvent {
  final Meter meter;

  const UpdateMeter(this.meter);

  @override
  List<Object?> get props => [meter];
}

class DeleteMeter extends MeterEvent {
  final String meterId;

  const DeleteMeter(this.meterId);

  @override
  List<Object?> get props => [meterId];
}

class AssignMeterToTenant extends MeterEvent {
  final MeterTenant meterTenant;

  const AssignMeterToTenant(this.meterTenant);

  @override
  List<Object?> get props => [meterTenant];
}

class RemoveMeterFromTenant extends MeterEvent {
  final String id;

  const RemoveMeterFromTenant(this.id);

  @override
  List<Object?> get props => [id];
}
