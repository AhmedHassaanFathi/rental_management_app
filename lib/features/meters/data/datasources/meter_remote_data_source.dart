import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/meter_model.dart';
import '../models/meter_tenant_model.dart';

abstract class MeterRemoteDataSource {
  Future<void> addMeter(MeterModel meter);
  Future<void> updateMeter(MeterModel meter);
  Future<void> deleteMeter(String meterId);
  Stream<List<MeterModel>> getMeters();
  Future<MeterModel?> getMeterById(String meterId);
  
  // Meter Tenant Relationships
  Future<void> assignMeterToTenant(MeterTenantModel meterTenant);
  Future<void> removeMeterFromTenant(String id);
  Stream<List<MeterTenantModel>> getMeterTenantsByMeter(String meterId);
  Stream<List<MeterTenantModel>> getMeterTenantsByTenant(String tenantId);
}

class MeterRemoteDataSourceImpl implements MeterRemoteDataSource {
  final FirebaseFirestore firestore;

  MeterRemoteDataSourceImpl({required this.firestore});

  CollectionReference get _metersCollection =>
      firestore.collection(AppConstants.collectionMeters);

  CollectionReference get _meterTenantsCollection =>
      firestore.collection(AppConstants.collectionMeterTenants);

  @override
  Future<void> addMeter(MeterModel meter) async {
    await _metersCollection.doc(meter.meterId).set(meter.toFirestore());
  }

  @override
  Future<void> updateMeter(MeterModel meter) async {
    await _metersCollection.doc(meter.meterId).update(meter.toFirestore());
  }

  @override
  Future<void> deleteMeter(String meterId) async {
    await _metersCollection.doc(meterId).delete();
  }

  @override
  Stream<List<MeterModel>> getMeters() {
    return _metersCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => MeterModel.fromFirestore(doc))
          .toList();
    });
  }

  @override
  Future<MeterModel?> getMeterById(String meterId) async {
    final doc = await _metersCollection.doc(meterId).get();
    if (doc.exists) {
      return MeterModel.fromFirestore(doc);
    }
    return null;
  }

  @override
  Future<void> assignMeterToTenant(MeterTenantModel meterTenant) async {
    await _meterTenantsCollection.doc(meterTenant.id).set(meterTenant.toFirestore());
  }

  @override
  Future<void> removeMeterFromTenant(String id) async {
    await _meterTenantsCollection.doc(id).delete();
  }

  @override
  Stream<List<MeterTenantModel>> getMeterTenantsByMeter(String meterId) {
    return _meterTenantsCollection
        .where('meterId', isEqualTo: meterId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => MeterTenantModel.fromFirestore(doc))
          .toList();
    });
  }

  @override
  Stream<List<MeterTenantModel>> getMeterTenantsByTenant(String tenantId) {
    return _meterTenantsCollection
        .where('tenantId', isEqualTo: tenantId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => MeterTenantModel.fromFirestore(doc))
          .toList();
    });
  }
}
