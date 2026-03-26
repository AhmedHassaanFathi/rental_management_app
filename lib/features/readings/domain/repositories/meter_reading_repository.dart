import '../entities/meter_reading.dart';

abstract class MeterReadingRepository {
  Future<void> addReading(MeterReading reading);
  Future<void> updateReading(MeterReading reading);
  Future<void> deleteReading(String readingId);
  Stream<List<MeterReading>> getReadingsByMeter(String meterId);
  Stream<List<MeterReading>> getReadingsByMonthAndYear(int month, int year);
  Future<MeterReading?> getLatestReading(String meterId);
}
