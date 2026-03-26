import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/meter_reading_model.dart';

abstract class MeterReadingRemoteDataSource {
  Future<void> addReading(MeterReadingModel reading);
  Future<void> updateReading(MeterReadingModel reading);
  Future<void> deleteReading(String readingId);
  Stream<List<MeterReadingModel>> getReadingsByMeter(String meterId);
  Stream<List<MeterReadingModel>> getReadingsByMonthAndYear(
    int month,
    int year,
  );
  Future<MeterReadingModel?> getLatestReading(String meterId);
}

class MeterReadingRemoteDataSourceImpl implements MeterReadingRemoteDataSource {
  final FirebaseFirestore firestore;

  MeterReadingRemoteDataSourceImpl({required this.firestore});

  CollectionReference get _readingsCollection =>
      firestore.collection(AppConstants.collectionMeterReadings);

  @override
  Future<void> addReading(MeterReadingModel reading) async {
    await _readingsCollection.doc(reading.readingId).set(reading.toFirestore());
  }

  @override
  Future<void> updateReading(MeterReadingModel reading) async {
    await _readingsCollection
        .doc(reading.readingId)
        .update(reading.toFirestore());
  }

  @override
  Future<void> deleteReading(String readingId) async {
    await _readingsCollection.doc(readingId).delete();
  }

  @override
  Stream<List<MeterReadingModel>> getReadingsByMeter(String meterId) {
    return _readingsCollection
        .where('meterId', isEqualTo: meterId)
        .snapshots()
        .map((snapshot) {
          final readings = snapshot.docs
              .map((doc) => MeterReadingModel.fromFirestore(doc))
              .toList();
          readings.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return readings;
        });
  }

  @override
  Stream<List<MeterReadingModel>> getReadingsByMonthAndYear(
    int month,
    int year,
  ) {
    return _readingsCollection
        .where('month', isEqualTo: month)
        .where('year', isEqualTo: year)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => MeterReadingModel.fromFirestore(doc))
              .toList();
        });
  }

  @override
  Future<MeterReadingModel?> getLatestReading(String meterId) async {
    final querySnapshot = await _readingsCollection
        .where('meterId', isEqualTo: meterId)
        .get();

    if (querySnapshot.docs.isNotEmpty) {
      final readings = querySnapshot.docs
          .map((doc) => MeterReadingModel.fromFirestore(doc))
          .toList();
      readings.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return readings.first;
    }
    return null;
  }
}
