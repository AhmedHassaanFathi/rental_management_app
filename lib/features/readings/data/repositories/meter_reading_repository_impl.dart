import '../../../readings/domain/entities/meter_reading.dart';
import '../../../readings/domain/repositories/meter_reading_repository.dart';
import '../datasources/meter_reading_remote_data_source.dart';
import '../models/meter_reading_model.dart';

class MeterReadingRepositoryImpl implements MeterReadingRepository {
  final MeterReadingRemoteDataSource remoteDataSource;

  MeterReadingRepositoryImpl({required this.remoteDataSource});

  @override
  Future<void> addReading(MeterReading reading) async {
    final readingModel = MeterReadingModel.fromEntity(reading);
    await remoteDataSource.addReading(readingModel);
  }

  @override
  Future<void> updateReading(MeterReading reading) async {
    final readingModel = MeterReadingModel.fromEntity(reading);
    await remoteDataSource.updateReading(readingModel);
  }

  @override
  Future<void> deleteReading(String readingId) async {
    await remoteDataSource.deleteReading(readingId);
  }

  @override
  Stream<List<MeterReading>> getReadingsByMeter(String meterId) {
    return remoteDataSource.getReadingsByMeter(meterId);
  }

  @override
  Stream<List<MeterReading>> getReadingsByMonthAndYear(int month, int year) {
    return remoteDataSource.getReadingsByMonthAndYear(month, year);
  }

  @override
  Future<MeterReading?> getLatestReading(String meterId) async {
    return await remoteDataSource.getLatestReading(meterId);
  }
}
