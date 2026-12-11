import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/metal_price.dart';
import '../network/price_api.dart';
import 'metal_states.dart';

/// Loads the gold and silver price and tells the screen what to show:
/// loading, the two prices, or an error with a retry.
class MetalCubit extends Cubit<MetalStates> {
  MetalCubit({PriceApi? api})
      : _api = api ?? PriceApi(),
        super(MetalInitialState());

  final PriceApi _api;

  MetalPrice? gold;
  MetalPrice? silver;

  Future<void> loadPrices({bool showSpinner = true}) async {
    if (showSpinner) emit(MetalLoadingState());
    try {
      final results = await Future.wait([
        _api.fetchGold(),
        _api.fetchSilver(),
      ]);
      gold = results[0];
      silver = results[1];
      emit(MetalSuccessState(gold: results[0], silver: results[1]));
    } on PriceApiException catch (error) {
      emit(MetalErrorState(error.message));
    } catch (error) {
      emit(MetalErrorState('Could not load the prices: $error'));
    }
  }
}
