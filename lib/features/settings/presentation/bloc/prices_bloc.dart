import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../settings/domain/entities/utility_prices.dart';
import '../../../settings/domain/repositories/utility_prices_repository.dart';
import 'prices_event.dart';
import 'prices_state.dart';

class PricesBloc extends Bloc<PricesEvent, PricesState> {
  final UtilityPricesRepository repository;
  StreamSubscription? _pricesSubscription;

  PricesBloc({required this.repository}) : super(PricesInitial()) {
    on<LoadPrices>(_onLoadPrices);
    on<UpdatePrices>(_onUpdatePrices);
    on<_PricesUpdated>((event, emit) => emit(PricesLoaded(event.prices)));
    on<_PricesError>((event, emit) => emit(PricesError(event.error)));
  }

  void _onLoadPrices(LoadPrices event, Emitter<PricesState> emit) async {
    emit(PricesLoading());
    try {
      await _pricesSubscription?.cancel();
      _pricesSubscription = repository.getPrices().listen(
        (prices) {
          add(_PricesUpdated(prices));
        },
        onError: (error) {
          add(_PricesError(error.toString()));
        },
      );
    } catch (e) {
      emit(PricesError(e.toString()));
    }
  }

  void _onUpdatePrices(UpdatePrices event, Emitter<PricesState> emit) async {
    try {
      await repository.updatePrices(event.prices);
    } catch (e) {
      emit(PricesError(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _pricesSubscription?.cancel();
    return super.close();
  }
}

class _PricesUpdated extends PricesEvent {
  final UtilityPrices prices;
  const _PricesUpdated(this.prices);
}

class _PricesError extends PricesEvent {
  final String error;
  const _PricesError(this.error);
}
