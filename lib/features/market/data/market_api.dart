import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/api_failure.dart';
import '../../../core/http/http_providers.dart';
import '../../../core/json/json_read.dart';
import '../domain/candle.dart';
import '../domain/coin_market.dart';
import '../domain/market.dart';
import '../domain/order_book.dart';

/// Public market data (`/market/**`, fe-guide market module; checked on
/// backend develop 6d8a3d9).
abstract interface class MarketApi {
  /// Enabled pairs of [market] in the administrator's display order.
  Future<List<MarketPair>> pairs(Market market);

  /// The whole market's figures above the lists (`GET /market/coins`,
  /// A-65); a figure not known is absent.
  Future<MarketOverview> overview();

  /// One pair's REST snapshot, for the Delayed fallback (Q-65).
  Future<Ticker> stats(Market market, String symbol);

  /// Closed candles, oldest first: the latest [limit] (1–1000) before [to]
  /// (default now). 404 MSG41 for a pair not enabled on [market].
  Future<List<Candle>> candles(
    Market market,
    String symbol,
    Timeframe tf, {
    int limit = 500,
    DateTime? to,
  });

  /// The candles of a timeframe the backend does not store (TR-35): read
  /// from the exchange, oldest first, the latest [limit] (1–1000) opened
  /// before [to] (default now); with [forming] the one still forming comes
  /// last (`closed` false). 400 MSG01 for an unknown timeframe (1s on
  /// Futures), 404 MSG41, 503 MSG43 when the exchange cannot be read.
  Future<List<Candle>> chartCandles(
    Market market,
    String symbol,
    ChartTimeframe tf, {
    int limit = 500,
    DateTime? to,
    bool forming = true,
  });

  /// The latest top levels (TR-03); empty before the first depth arrives.
  Future<DepthSnapshot> depth(Market market, String symbol);

  /// The latest trades, newest first (1–50).
  Future<List<MarketTrade>> trades(
    Market market,
    String symbol, {
    int limit = 50,
  });
}

class DioMarketApi implements MarketApi {
  const DioMarketApi(this._dio);

  final Dio _dio;

  @override
  Future<MarketOverview> overview() =>
      apiCall(() => _dio.get<Object?>('market/coins'), decodeMarketOverview);

  @override
  Future<List<MarketPair>> pairs(Market market) => apiCall(
    () => _dio.get<Object?>(
      'market/pairs',
      queryParameters: {'market': market.path, 'pageSize': 100},
    ),
    (body) {
      final json = asJsonObject(body, 'pairs page');
      final items = json['items'];
      if (items is! List) throw const DecodeException('items is not a list');
      return [for (final item in items) decodePair(item)]
        ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
    },
  );

  @override
  Future<Ticker> stats(Market market, String symbol) => apiCall(
    () => _dio.get<Object?>('market/${market.path}/$symbol/stats'),
    market == Market.spot ? decodeSpotStats : decodeFuturesStats,
  );

  @override
  Future<List<Candle>> candles(
    Market market,
    String symbol,
    Timeframe tf, {
    int limit = 500,
    DateTime? to,
  }) => apiCall(
    () => _dio.get<Object?>(
      'market/${market.path}/$symbol/candles',
      queryParameters: {
        'tf': tf.wire,
        'limit': limit,
        if (to != null) 'to': to.toUtc().toIso8601String(),
      },
    ),
    decodeCandles,
  );

  @override
  Future<List<Candle>> chartCandles(
    Market market,
    String symbol,
    ChartTimeframe tf, {
    int limit = 500,
    DateTime? to,
    bool forming = true,
  }) => apiCall(
    () => _dio.get<Object?>(
      'market/${market.path}/$symbol/chart-candles',
      queryParameters: {
        'tf': tf.wire,
        'limit': limit,
        if (to != null) 'to': to.toUtc().toIso8601String(),
        'forming': forming,
      },
    ),
    decodeCandles,
  );

  @override
  Future<DepthSnapshot> depth(Market market, String symbol) => apiCall(
    () => _dio.get<Object?>('market/${market.path}/$symbol/depth'),
    decodeDepth,
  );

  @override
  Future<List<MarketTrade>> trades(
    Market market,
    String symbol, {
    int limit = 50,
  }) => apiCall(
    () => _dio.get<Object?>(
      'market/${market.path}/$symbol/trades',
      queryParameters: {'limit': limit},
    ),
    decodeMarketTrades,
  );
}

final marketApiProvider = Provider<MarketApi>(
  (ref) => DioMarketApi(ref.watch(apiDioProvider)),
);
