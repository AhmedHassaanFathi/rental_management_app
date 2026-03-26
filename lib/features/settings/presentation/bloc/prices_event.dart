import 'package:equatable/equatable.dart';
import '../../../settings/domain/entities/utility_prices.dart';

abstract class PricesEvent extends Equatable {
  const PricesEvent();

  @override
  List<Object> get props => [];
}

class LoadPrices extends PricesEvent {}

class UpdatePrices extends PricesEvent {
  final UtilityPrices prices;

  const UpdatePrices(this.prices);

  @override
  List<Object> get props => [prices];
}
