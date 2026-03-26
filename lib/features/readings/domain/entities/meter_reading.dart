import 'package:equatable/equatable.dart';

class MeterReading extends Equatable {
  final String readingId;
  final String meterId;
  final double oldReading;
  final double newReading;
  final double consumption;
  final int month;
  final int year;
  final DateTime createdAt;

  const MeterReading({
    required this.readingId,
    required this.meterId,
    required this.oldReading,
    required this.newReading,
    required this.consumption,
    required this.month,
    required this.year,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        readingId,
        meterId,
        oldReading,
        newReading,
        consumption,
        month,
        year,
        createdAt,
      ];
}
