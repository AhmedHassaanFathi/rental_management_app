import '../../../meters/domain/entities/meter.dart';
import '../../../meters/domain/entities/meter_tenant.dart';
import '../../../meters/domain/repositories/meter_repository.dart';
import '../datasources/meter_remote_data_source.dart';
import '../models/meter_model.dart';
import '../models/meter_tenant_model.dart';

class MeterRepositoryImpl implements MeterRepository {
  final MeterRemoteDataSource remoteDataSource;

  MeterRepositoryImpl({required this.remoteDataSource});

  @override
  Future<void> addMeter(Meter meter) async {
    final meterModel = MeterModel.fromEntity(meter);
    await remoteDataSource.addMeter(meterModel);
  }

  @override
  Future<void> updateMeter(Meter meter) async {
    final meterModel = MeterModel.fromEntity(meter);
    await remoteDataSource.updateMeter(meterModel);
  }

  @override
  Future<void> deleteMeter(String meterId) async {
    await remoteDataSource.deleteMeter(meterId);
  }

  @override
  Stream<List<Meter>> getMeters() {
    return remoteDataSource.getMeters();
  }

  @override
  Future<Meter?> getMeterById(String meterId) async {
    return await remoteDataSource.getMeterById(meterId);
  }

  @override
  Future<void> assignMeterToTenant(MeterTenant meterTenant) async {
    final meterTenantModel = MeterTenantModel.fromEntity(meterTenant);
    await remoteDataSource.assignMeterToTenant(meterTenantModel);
  }

  @override
  Future<void> removeMeterFromTenant(String id) async {
    await remoteDataSource.removeMeterFromTenant(id);
  }

  @override
  Stream<List<MeterTenant>> getMeterTenantsByMeter(String meterId) {
    return remoteDataSource.getMeterTenantsByMeter(meterId);
  }

  @override
  Stream<List<MeterTenant>> getMeterTenantsByTenant(String tenantId) {
    return remoteDataSource.getMeterTenantsByTenant(tenantId);
  }
}
