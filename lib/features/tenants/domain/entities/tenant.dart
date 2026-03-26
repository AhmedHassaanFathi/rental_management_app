import 'package:equatable/equatable.dart';

class Tenant extends Equatable {
  final String tenantId;
  final String name;
  final String phoneNumber;
  final DateTime rentStartDate;
  final double initialRent;
  final double currentRent;
  final double previousRent;
  final double rentIncreasePercentage;
  final DateTime createdAt;

  const Tenant({
    required this.tenantId,
    required this.name,
    required this.phoneNumber,
    required this.rentStartDate,
    required this.initialRent,
    required this.currentRent,
    this.previousRent = 0.0,
    this.rentIncreasePercentage = 0.0,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        tenantId,
        name,
        phoneNumber,
        rentStartDate,
        initialRent,
        currentRent,
        previousRent,
        rentIncreasePercentage,
        createdAt,
      ];
}
