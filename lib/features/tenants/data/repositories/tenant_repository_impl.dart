import '../../../tenants/domain/entities/tenant.dart';
import '../../../tenants/domain/repositories/tenant_repository.dart';
import '../datasources/tenant_remote_data_source.dart';
import '../models/tenant_model.dart';

class TenantRepositoryImpl implements TenantRepository {
  final TenantRemoteDataSource remoteDataSource;

  TenantRepositoryImpl({required this.remoteDataSource});

  @override
  Future<void> addTenant(Tenant tenant) async {
    final tenantModel = TenantModel.fromEntity(tenant);
    await remoteDataSource.addTenant(tenantModel);
  }

  @override
  Future<void> updateTenant(Tenant tenant) async {
    final tenantModel = TenantModel.fromEntity(tenant);
    await remoteDataSource.updateTenant(tenantModel);
  }

  @override
  Future<void> deleteTenant(String tenantId) async {
    await remoteDataSource.deleteTenant(tenantId);
  }

  @override
  Stream<List<Tenant>> getTenants() {
    return remoteDataSource.getTenants();
  }

  @override
  Future<Tenant?> getTenantById(String tenantId) async {
    return await remoteDataSource.getTenantById(tenantId);
  }
}
