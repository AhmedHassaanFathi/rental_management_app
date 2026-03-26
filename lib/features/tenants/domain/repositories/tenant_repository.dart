import '../entities/tenant.dart';

abstract class TenantRepository {
  Future<void> addTenant(Tenant tenant);
  Future<void> updateTenant(Tenant tenant);
  Future<void> deleteTenant(String tenantId);
  Stream<List<Tenant>> getTenants();
  Future<Tenant?> getTenantById(String tenantId);
}
