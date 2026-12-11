import '../models/metal_price.dart';

abstract class MetalStates {}

class MetalInitialState extends MetalStates {}

class MetalLoadingState extends MetalStates {}

class MetalSuccessState extends MetalStates {
  MetalSuccessState({required this.gold, required this.silver});

  final MetalPrice gold;
  final MetalPrice silver;
}

class MetalErrorState extends MetalStates {
  MetalErrorState(this.message);

  final String message;
}
