import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/meter.dart';

class MeterModel extends Meter {
  const MeterModel({
    required super.meterId,
    required super.meterName,
    required super.meterType,
    super.isSubMeter = false,
    super.parentMeterId,
    super.tenantId,
    super.sharedPercentages = const {},
    required super.createdAt,
    super.accountNumber,
  });

  factory MeterModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return MeterModel(
      meterId: doc.id,
      meterName: data['meterName'] ?? '',
      meterType: data['meterType'] ?? 'water',
      isSubMeter: data['isSubMeter'] ?? false,
      parentMeterId: data['parentMeterId'],
      tenantId: data['tenantId'],
      sharedPercentages: data['sharedPercentages'] != null
          ? Map<String, num>.from(data['sharedPercentages'])
              .map((k, v) => MapEntry(k, v.toDouble()))
          : const {},
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      accountNumber: data['accountNumber'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'meterName': meterName,
      'meterType': meterType,
      'isSubMeter': isSubMeter,
      'parentMeterId': parentMeterId,
      'tenantId': tenantId,
      'sharedPercentages': sharedPercentages,
      'createdAt': Timestamp.fromDate(createdAt),
      'accountNumber': accountNumber,
    };
  }

  factory MeterModel.fromEntity(Meter meter) {
    return MeterModel(
      meterId: meter.meterId,
      meterName: meter.meterName,
      meterType: meter.meterType,
      isSubMeter: meter.isSubMeter,
      parentMeterId: meter.parentMeterId,
      tenantId: meter.tenantId,
      sharedPercentages: meter.sharedPercentages,
      createdAt: meter.createdAt,
      accountNumber: meter.accountNumber,
    );
  }
}
