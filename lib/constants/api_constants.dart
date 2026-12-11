/// Where the metal prices come from.
///
/// The course (Flutter 102 - gold price app) uses GoldAPI.io:
///   GET https://www.goldapi.io/api/XAU/USD/   (gold, USD per ounce)
///   GET https://www.goldapi.io/api/XAG/USD/   (silver, USD per ounce)
/// with the header `x-access-token`.
///
/// No token is stored in this project: a shared key must not be committed to a
/// public repository. Create your own free token at
/// https://www.goldapi.io/dashboard and pass it at build time:
///   flutter run --dart-define=GOLDAPI_TOKEN=goldapi-xxxxxxxx
///
/// Without a token the app skips GoldAPI and reads the key-less fallback source
/// below, so it still shows live prices.
class ApiConstants {
  const ApiConstants._();

  static const String baseUrl = 'https://www.goldapi.io/api/';

  static const String goldApiToken = String.fromEnvironment(
    'GOLDAPI_TOKEN',
    defaultValue: '',
  );

  /// True when a GoldAPI token was passed with --dart-define.
  static bool get hasGoldApiToken => goldApiToken.trim().isNotEmpty;

  static const String gold = 'XAU';
  static const String silver = 'XAG';
  static const String currency = 'USD';

  /// Free, key-less source used only when GoldAPI is down or out of quota,
  /// so the screen still shows a price instead of an error.
  static const String fallbackBaseUrl = 'https://api.gold-api.com/price/';

  static const Duration timeout = Duration(seconds: 15);
}
