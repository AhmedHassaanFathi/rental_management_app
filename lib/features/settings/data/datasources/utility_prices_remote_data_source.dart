import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/utility_prices_model.dart';

abstract class UtilityPricesRemoteDataSource {
  Future<void> updatePrices(UtilityPricesModel prices);
  Stream<UtilityPricesModel> getPrices();
}

class UtilityPricesRemoteDataSourceImpl implements UtilityPricesRemoteDataSource {
  final FirebaseFirestore firestore;

  UtilityPricesRemoteDataSourceImpl({required this.firestore});

  DocumentReference get _pricesDocument =>
      firestore.collection(AppConstants.collectionUtilityPrices).doc('current');

  @override
  Future<void> updatePrices(UtilityPricesModel prices) async {
    await _pricesDocument.set(prices.toFirestore());
  }

  @override
  Stream<UtilityPricesModel> getPrices() {
    return _pricesDocument.snapshots().map((snapshot) {
      if (snapshot.exists) {
        return UtilityPricesModel.fromFirestore(snapshot);
      } else {
        // Return default values if doc doesn't exist
        return UtilityPricesModel(
          electricityPrice: 0.0,
          waterPrice: 0.0,
          gasPrice: 0.0,
          updatedAt: DateTime.now(),
        );
      }
    });
  }
}
