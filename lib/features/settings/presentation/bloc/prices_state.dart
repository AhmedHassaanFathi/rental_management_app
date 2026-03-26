import 'package:equatable/equatable.dart';
import '../../../settings/domain/entities/utility_prices.dart';

abstract class PricesState extends Equatable {
  const PricesState();

  @override
  List<Object> get props => [];
}

class PricesInitial extends PricesState {}

class PricesLoading extends PricesState {}

class PricesLoaded extends PricesState {
  final UtilityPrices prices;

  const PricesLoaded(this.prices);

  @override
  List<Object> get props => [prices];
}

class PricesError extends PricesState {
  final String message;

  const PricesError(this.message);

  @override
  List<Object> get props => [message];
}
