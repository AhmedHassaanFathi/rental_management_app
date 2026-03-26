import 'package:equatable/equatable.dart';

class Meter extends Equatable {
  final String meterId;
  final String meterName;
  final String meterType; // e.g., 'water', 'electricity', 'gas'
  final bool isSubMeter;
  final String? parentMeterId; // Null if not a sub-meter
  final String? tenantId;
  final Map<String, double> sharedPercentages;
  final DateTime createdAt;
  final String? accountNumber;

  const Meter({
    required this.meterId,
    required this.meterName,
    required this.meterType,
    this.isSubMeter = false,
    this.parentMeterId,
    this.tenantId,
    this.sharedPercentages = const {},
    required this.createdAt,
    this.accountNumber,
  });

  @override
  List<Object?> get props => [
        meterId,
        meterName,
        meterType,
        isSubMeter,
        parentMeterId,
        tenantId,
        sharedPercentages,
        createdAt,
        accountNumber,
      ];
}
