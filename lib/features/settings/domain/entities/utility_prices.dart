import 'package:equatable/equatable.dart';

class UtilityPrices extends Equatable {
  final double electricityPrice;
  final double waterPrice;
  final double gasPrice;
  final DateTime updatedAt;

  const UtilityPrices({
    required this.electricityPrice,
    required this.waterPrice,
    required this.gasPrice,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
        electricityPrice,
        waterPrice,
        gasPrice,
        updatedAt,
      ];
}
