/// One metal quote, in USD per troy ounce.
class MetalPrice {
  const MetalPrice({
    required this.metal,
    required this.currency,
    required this.price,
    this.changePercent,
    this.updatedAt,
    this.gramPrices = const {},
  });

  static const double gramsPerOunce = 31.1034768;

  final String metal;
  final String currency;
  final double price;
  final double? changePercent;
  final DateTime? updatedAt;

  /// Price of one gram by purity, e.g. {'24K': 119.7, '21K': 104.8}.
  /// GoldAPI returns these; from the fallback they are computed from the ounce price.
  final Map<String, double> gramPrices;

  /// GoldAPI.io payload, e.g.
  /// {"metal":"XAU","currency":"USD","price":3725.2,"chp":1.15,
  ///  "price_gram_24k":119.7,"price_gram_21k":104.8,"timestamp":1796995400}
  factory MetalPrice.fromGoldApi(Map<String, dynamic> json) {
    final rawPrice = json['price'];
    if (rawPrice is! num) {
      throw const FormatException('GoldAPI response has no numeric "price".');
    }
    final grams = <String, double>{};
    for (final purity in const ['24K', '22K', '21K', '18K']) {
      final value = json['price_gram_${purity.toLowerCase()}'];
      if (value is num) grams[purity] = value.toDouble();
    }
    final timestamp = json['timestamp'];
    return MetalPrice(
      metal: (json['metal'] as String?) ?? '',
      currency: (json['currency'] as String?) ?? 'USD',
      price: rawPrice.toDouble(),
      changePercent: (json['chp'] as num?)?.toDouble(),
      gramPrices: grams,
      updatedAt: timestamp is num
          ? DateTime.fromMillisecondsSinceEpoch(
              (timestamp * 1000).toInt(),
              isUtc: true,
            ).toLocal()
          : null,
    );
  }

  /// api.gold-api.com payload, e.g.
  /// {"currency":"USD","price":3726.18,"symbol":"XAU","updatedAt":"2026-12-11T13:19:54Z"}
  factory MetalPrice.fromGoldApiCom(String metal, Map<String, dynamic> json) {
    final rawPrice = json['price'];
    if (rawPrice is! num) {
      throw const FormatException('Fallback response has no numeric "price".');
    }
    final price = rawPrice.toDouble();
    final updated = json['updatedAt'];
    return MetalPrice(
      metal: metal,
      currency: (json['currency'] as String?) ?? 'USD',
      price: price,
      gramPrices: {
        '24K': price / gramsPerOunce,
        '21K': price / gramsPerOunce * 21 / 24,
        '18K': price / gramsPerOunce * 18 / 24,
      },
      updatedAt: updated is String ? DateTime.tryParse(updated)?.toLocal() : null,
    );
  }

  /// 3725.2 -> "3,725.20"
  String get priceLabel => formatMoney(price);

  /// 3725.2 -> "+1.15%" / "-0.40%"
  String get changeLabel {
    final change = changePercent;
    if (change == null) return '';
    final sign = change >= 0 ? '+' : '';
    return '$sign${change.toStringAsFixed(2)}%';
  }
}

/// 1234.5 -> "1,234.50"
String formatMoney(double value, {int decimals = 2}) {
  final fixed = value.toStringAsFixed(decimals);
  final parts = fixed.split('.');
  final whole = parts.first;
  final buffer = StringBuffer();
  for (var i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0) buffer.write(',');
    buffer.write(whole[i]);
  }
  return decimals == 0 ? buffer.toString() : '$buffer.${parts.last}';
}
