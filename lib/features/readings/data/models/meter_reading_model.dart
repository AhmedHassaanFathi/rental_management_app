import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/meter_reading.dart';

class MeterReadingModel extends MeterReading {
  const MeterReadingModel({
    required super.readingId,
    required super.meterId,
    required super.oldReading,
    required super.newReading,
    required super.consumption,
    required super.month,
    required super.year,
    required super.createdAt,
  });

  factory MeterReadingModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return MeterReadingModel(
      readingId: doc.id,
      meterId: data['meterId'] ?? '',
      oldReading: (data['oldReading'] ?? 0.0).toDouble(),
      newReading: (data['newReading'] ?? 0.0).toDouble(),
      consumption: (data['consumption'] ?? 0.0).toDouble(),
      month: data['month'] ?? 1,
      year: data['year'] ?? DateTime.now().year,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'meterId': meterId,
      'oldReading': oldReading,
      'newReading': newReading,
      'consumption': consumption,
      'month': month,
      'year': year,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory MeterReadingModel.fromEntity(MeterReading reading) {
    return MeterReadingModel(
      readingId: reading.readingId,
      meterId: reading.meterId,
      oldReading: reading.oldReading,
      newReading: reading.newReading,
      consumption: reading.consumption,
      month: reading.month,
      year: reading.year,
      createdAt: reading.createdAt,
    );
  }
}
