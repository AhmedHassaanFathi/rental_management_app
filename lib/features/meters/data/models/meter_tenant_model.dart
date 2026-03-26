import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/meter_tenant.dart';

class MeterTenantModel extends MeterTenant {
  const MeterTenantModel({
    required super.id,
    required super.meterId,
    required super.tenantId,
    super.percentage = 100.0,
  });

  factory MeterTenantModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return MeterTenantModel(
      id: doc.id,
      meterId: data['meterId'] ?? '',
      tenantId: data['tenantId'] ?? '',
      percentage: (data['percentage'] ?? 100.0).toDouble(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'meterId': meterId,
      'tenantId': tenantId,
      'percentage': percentage,
    };
  }

  factory MeterTenantModel.fromEntity(MeterTenant mt) {
    return MeterTenantModel(
      id: mt.id,
      meterId: mt.meterId,
      tenantId: mt.tenantId,
      percentage: mt.percentage,
    );
  }
}
