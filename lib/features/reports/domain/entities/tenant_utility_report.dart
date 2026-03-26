import 'package:equatable/equatable.dart';

class TenantUtilityReport extends Equatable {
  final double baseRent;
  final double electricityCost;
  final double waterCost;
  final double gasCost;
  final double electricityUsage;
  final double waterUsage;
  final double gasUsage;
  final double totalAmount;

  const TenantUtilityReport({
    required this.baseRent,
    required this.electricityCost,
    required this.waterCost,
    required this.gasCost,
    required this.electricityUsage,
    required this.waterUsage,
    required this.gasUsage,
    required this.totalAmount,
  });

  factory TenantUtilityReport.empty(double baseRent) {
    return TenantUtilityReport(
      baseRent: baseRent,
      electricityCost: 0,
      waterCost: 0,
      gasCost: 0,
      electricityUsage: 0,
      waterUsage: 0,
      gasUsage: 0,
      totalAmount: baseRent,
    );
  }

  @override
  List<Object?> get props => [
        baseRent,
        electricityCost,
        waterCost,
        gasCost,
        electricityUsage,
        waterUsage,
        gasUsage,
        totalAmount,
      ];
}
