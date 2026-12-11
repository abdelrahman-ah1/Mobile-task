import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metal_prices/cubit/metal_cubit.dart';
import 'package:metal_prices/models/metal_price.dart';
import 'package:metal_prices/network/price_api.dart';
import 'package:metal_prices/screens/main_screen.dart';

class _FakeApi extends PriceApi {
  _FakeApi({this.fail = false});

  final bool fail;

  @override
  Future<MetalPrice> fetchGold() async {
    if (fail) throw const PriceApiException('No internet connection.');
    return const MetalPrice(
      metal: 'XAU',
      currency: 'USD',
      price: 3725.2,
      changePercent: 1.15,
      gramPrices: {'24K': 119.77, '21K': 104.80, '18K': 89.83},
    );
  }

  @override
  Future<MetalPrice> fetchSilver() async {
    if (fail) throw const PriceApiException('No internet connection.');
    return const MetalPrice(
      metal: 'XAG',
      currency: 'USD',
      price: 43.94,
      changePercent: -0.42,
      gramPrices: {'24K': 1.41},
    );
  }
}

void main() {
  testWidgets('shows the gold and silver prices from the API', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: MainScreen(cubit: MetalCubit(api: _FakeApi()))),
    );
    await tester.pumpAndSettle();

    expect(find.text('TODAY PRICE'), findsOneWidget);
    expect(find.text('GOLD'), findsOneWidget);
    expect(find.text('SILVER'), findsOneWidget);
    expect(find.text('3,725.20'), findsOneWidget);
    expect(find.text('43.94'), findsOneWidget);
    expect(find.text('+1.15%'), findsOneWidget);
    expect(find.text('-0.42%'), findsOneWidget);
    expect(find.text('Gold 24K · gram'), findsOneWidget);
    expect(find.text('119.77 USD'), findsOneWidget);
  });

  testWidgets('shows the error message and a retry button', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MainScreen(cubit: MetalCubit(api: _FakeApi(fail: true))),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No internet connection.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });
}
