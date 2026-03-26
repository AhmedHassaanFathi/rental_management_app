import 'package:equatable/equatable.dart';

class MeterTenant extends Equatable {
  final String id;
  final String meterId;
  final String tenantId;
  final double percentage; // Used for shared meters

  const MeterTenant({
    required this.id,
    required this.meterId,
    required this.tenantId,
    this.percentage = 100.0,
  });

  @override
  List<Object?> get props => [
        id,
        meterId,
        tenantId,
        percentage,
      ];
}
