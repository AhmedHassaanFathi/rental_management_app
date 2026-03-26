import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/tenant.dart';

class TenantModel extends Tenant {
  const TenantModel({
    required super.tenantId,
    required super.name,
    required super.phoneNumber,
    required super.rentStartDate,
    required super.initialRent,
    required super.currentRent,
    super.previousRent = 0.0,
    super.rentIncreasePercentage = 0.0,
    required super.createdAt,
  });

  factory TenantModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return TenantModel(
      tenantId: doc.id,
      name: data['name'] ?? '',
      phoneNumber: data['phoneNumber'] ?? '',
      rentStartDate: (data['rentStartDate'] as Timestamp).toDate(),
      initialRent: (data['initialRent'] ?? 0.0).toDouble(),
      currentRent: (data['currentRent'] ?? 0.0).toDouble(),
      previousRent: (data['previousRent'] ?? 0.0).toDouble(),
      rentIncreasePercentage: (data['rentIncreasePercentage'] ?? 0.0).toDouble(),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'phoneNumber': phoneNumber,
      'rentStartDate': Timestamp.fromDate(rentStartDate),
      'initialRent': initialRent,
      'currentRent': currentRent,
      'previousRent': previousRent,
      'rentIncreasePercentage': rentIncreasePercentage,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory TenantModel.fromEntity(Tenant tenant) {
    return TenantModel(
      tenantId: tenant.tenantId,
      name: tenant.name,
      phoneNumber: tenant.phoneNumber,
      rentStartDate: tenant.rentStartDate,
      initialRent: tenant.initialRent,
      currentRent: tenant.currentRent,
      previousRent: tenant.previousRent,
      rentIncreasePercentage: tenant.rentIncreasePercentage,
      createdAt: tenant.createdAt,
    );
  }
}
