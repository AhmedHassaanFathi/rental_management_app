import '../../../settings/domain/entities/utility_prices.dart';
import '../../../settings/domain/repositories/utility_prices_repository.dart';
import '../datasources/utility_prices_remote_data_source.dart';
import '../models/utility_prices_model.dart';

class UtilityPricesRepositoryImpl implements UtilityPricesRepository {
  final UtilityPricesRemoteDataSource remoteDataSource;

  UtilityPricesRepositoryImpl({required this.remoteDataSource});

  @override
  Future<void> updatePrices(UtilityPrices prices) async {
    final pricesModel = UtilityPricesModel.fromEntity(prices);
    await remoteDataSource.updatePrices(pricesModel);
  }

  @override
  Stream<UtilityPrices> getPrices() {
    return remoteDataSource.getPrices();
  }
}
