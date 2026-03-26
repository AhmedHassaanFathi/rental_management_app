import '../entities/meter.dart';
import '../entities/meter_tenant.dart';

abstract class MeterRepository {
  Future<void> addMeter(Meter meter);
  Future<void> updateMeter(Meter meter);
  Future<void> deleteMeter(String meterId);
  Stream<List<Meter>> getMeters();
  Future<Meter?> getMeterById(String meterId);
  
  // Meter Tenant Relationships
  Future<void> assignMeterToTenant(MeterTenant meterTenant);
  Future<void> removeMeterFromTenant(String id);
  Stream<List<MeterTenant>> getMeterTenantsByMeter(String meterId);
  Stream<List<MeterTenant>> getMeterTenantsByTenant(String tenantId);
}
