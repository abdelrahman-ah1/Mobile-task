import 'package:dio/dio.dart';

import '../constants/api_constants.dart';
import '../models/metal_price.dart';

class PriceApiException implements Exception {
  const PriceApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Reads gold and silver prices from the API.
class PriceApi {
  PriceApi({Dio? dio, Dio? fallbackDio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: ApiConstants.baseUrl,
                receiveDataWhenStatusError: true,
                connectTimeout: ApiConstants.timeout,
                receiveTimeout: ApiConstants.timeout,
              ),
            ),
        _fallbackDio = fallbackDio ??
            Dio(
              BaseOptions(
                baseUrl: ApiConstants.fallbackBaseUrl,
                connectTimeout: ApiConstants.timeout,
                receiveTimeout: ApiConstants.timeout,
              ),
            );

  final Dio _dio;
  final Dio _fallbackDio;

  Future<MetalPrice> fetchGold() => _fetch(ApiConstants.gold);

  Future<MetalPrice> fetchSilver() => _fetch(ApiConstants.silver);

  Future<MetalPrice> _fetch(String metal) async {
    if (!ApiConstants.hasGoldApiToken) {
      final fallback = await _fetchFallback(metal);
      if (fallback != null) return fallback;
      throw const PriceApiException(
        'No API token configured and the free price source did not answer. '
        'Add your free GoldAPI token with '
        '--dart-define=GOLDAPI_TOKEN=... (see README).',
      );
    }
    try {
      final response = await _dio.get<dynamic>(
        '$metal/${ApiConstants.currency}/',
        options: Options(
          headers: {'x-access-token': ApiConstants.goldApiToken},
        ),
      );
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return MetalPrice.fromGoldApi(data);
      }
      throw const FormatException('Unexpected response body.');
    } on DioException catch (error) {
      final fallback = await _fetchFallback(metal);
      if (fallback != null) return fallback;
      throw PriceApiException(_describe(error));
    } on FormatException catch (error) {
      final fallback = await _fetchFallback(metal);
      if (fallback != null) return fallback;
      throw PriceApiException(
        'Unexpected answer from the price API: ${error.message}',
      );
    }
  }

  Future<MetalPrice?> _fetchFallback(String metal) async {
    try {
      final response = await _fallbackDio.get<dynamic>(metal);
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return MetalPrice.fromGoldApiCom(metal, data);
      }
    } catch (_) {
      // Both sources failed; the caller shows the GoldAPI error instead.
    }
    return null;
  }

  String _describe(DioException error) {
    final status = error.response?.statusCode;
    final data = error.response?.data;
    if (data is Map<String, dynamic>) {
      final message = data['message'] ?? data['error'];
      if (message is String && message.isNotEmpty) return message;
    }
    if (status == 401 || status == 403) {
      return 'The API rejected the token. Check GOLDAPI_TOKEN.';
    }
    if (status == 429) {
      return 'Monthly API quota reached. Try again later or use your own token.';
    }
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return 'The price server took too long to answer.';
      case DioExceptionType.connectionError:
        return 'No internet connection.';
      default:
        return 'Could not load the price'
            '${status == null ? '' : ' (HTTP $status)'}.';
    }
  }
}
