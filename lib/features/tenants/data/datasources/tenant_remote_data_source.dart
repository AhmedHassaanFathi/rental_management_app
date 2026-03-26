import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/tenant_model.dart';

abstract class TenantRemoteDataSource {
  Future<void> addTenant(TenantModel tenant);
  Future<void> updateTenant(TenantModel tenant);
  Future<void> deleteTenant(String tenantId);
  Stream<List<TenantModel>> getTenants();
  Future<TenantModel?> getTenantById(String tenantId);
}

class TenantRemoteDataSourceImpl implements TenantRemoteDataSource {
  final FirebaseFirestore firestore;

  TenantRemoteDataSourceImpl({required this.firestore});

  CollectionReference get _tenantsCollection =>
      firestore.collection(AppConstants.collectionTenants);

  @override
  Future<void> addTenant(TenantModel tenant) async {
    await _tenantsCollection.doc(tenant.tenantId).set(tenant.toFirestore());
  }

  @override
  Future<void> updateTenant(TenantModel tenant) async {
    await _tenantsCollection.doc(tenant.tenantId).update(tenant.toFirestore());
  }

  @override
  Future<void> deleteTenant(String tenantId) async {
    await _tenantsCollection.doc(tenantId).delete();
  }

  @override
  Stream<List<TenantModel>> getTenants() {
    return _tenantsCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => TenantModel.fromFirestore(doc))
          .toList();
    });
  }

  @override
  Future<TenantModel?> getTenantById(String tenantId) async {
    final doc = await _tenantsCollection.doc(tenantId).get();
    if (doc.exists) {
      return TenantModel.fromFirestore(doc);
    }
    return null;
  }
}
