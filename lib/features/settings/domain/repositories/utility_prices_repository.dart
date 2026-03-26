import '../entities/utility_prices.dart';

abstract class UtilityPricesRepository {
  Future<void> updatePrices(UtilityPrices prices);
  Stream<UtilityPrices> getPrices();
}
