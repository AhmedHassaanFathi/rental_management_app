import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/utility_prices.dart';

class UtilityPricesModel extends UtilityPrices {
  const UtilityPricesModel({
    required super.electricityPrice,
    required super.waterPrice,
    required super.gasPrice,
    required super.updatedAt,
  });

  factory UtilityPricesModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return UtilityPricesModel(
      electricityPrice: (data['electricityPrice'] ?? 0.0).toDouble(),
      waterPrice: (data['waterPrice'] ?? 0.0).toDouble(),
      gasPrice: (data['gasPrice'] ?? 0.0).toDouble(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'electricityPrice': electricityPrice,
      'waterPrice': waterPrice,
      'gasPrice': gasPrice,
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory UtilityPricesModel.fromEntity(UtilityPrices prices) {
    return UtilityPricesModel(
      electricityPrice: prices.electricityPrice,
      waterPrice: prices.waterPrice,
      gasPrice: prices.gasPrice,
      updatedAt: prices.updatedAt,
    );
  }
}
