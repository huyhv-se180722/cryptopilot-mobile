import 'package:decimal/decimal.dart';

import '../../../core/json/json_read.dart';

/// Timeframes the backend stores and streams (BR-08); 1h is the default of
/// the analysis screens (SRS 3.3.2).
enum Timeframe {
  m15('15m', Duration(minutes: 15)),
  h1('1h', Duration(hours: 1)),
  h4('4h', Duration(hours: 4)),
  d1('1d', Duration(days: 1));

  const Timeframe(this.wire, this.step);
  final String wire;

  /// From one candle's open time to the next one's (UTC, no month frame).
  final Duration step;

  static Timeframe? fromWire(String? wire) =>
      values.where((tf) => tf.wire == wire).firstOrNull;
}

/// One candle of `GET /market/{m}/{s}/candles` (closed) or of
/// `/topic/kline.{M}.{S}.{tf}` ([closed] false while it is forming). Prices
/// and volume stay decimal strings (D-141).
class Candle {
  const Candle({
    required this.openTime,
    required this.open,
    required this.high,
    required this.low,
    required this.close,
    required this.quoteVolume,
    this.closed = true,
  });

  final DateTime openTime;
  final String open;
  final String high;
  final String low;
  final String close;
  final String quoteVolume;
  final bool closed;

  /// The shape the chart page and the device cache read.
  Map<String, Object?> toJson() => {
    'openTime': openTime.toIso8601String(),
    'open': open,
    'high': high,
    'low': low,
    'close': close,
    'quoteVolume': quoteVolume,
    'closed': closed,
  };
}

String _decimal(Map<String, Object?> json, String key) {
  final text = readString(json, key);
  if (Decimal.tryParse(text) == null) {
    throw DecodeException('$key is not a decimal');
  }
  return text;
}

/// A candle of the REST list, a kline push or the device cache.
Candle decodeCandle(Object? body) {
  final json = asJsonObject(body, 'candle');
  final closed = json['closed'];
  if (closed != null && closed is! bool) {
    throw const DecodeException('closed is not a boolean');
  }
  return Candle(
    openTime: readInstant(json, 'openTime'),
    open: _decimal(json, 'open'),
    high: _decimal(json, 'high'),
    low: _decimal(json, 'low'),
    close: _decimal(json, 'close'),
    quoteVolume: _decimal(json, 'quoteVolume'),
    closed: closed as bool? ?? true,
  );
}

/// `CandlesResponse`: `{symbol, market, timeframe, candles}`, oldest first.
List<Candle> decodeCandles(Object? body) {
  final json = asJsonObject(body, 'candles page');
  final items = json['candles'];
  if (items is! List) throw const DecodeException('candles is not a list');
  return [for (final item in items) decodeCandle(item)];
}

/// The sixteen candle intervals of the Chart screen (TR-35, TR-F2; the
/// web's `CHART_TIMEFRAMES`), 1s on Spot only. The four of [Timeframe] are
/// stored by the backend and streamed; the others are read from the
/// exchange through `GET /market/{m}/{s}/chart-candles`.
enum ChartTimeframe {
  s1('1s', Duration(seconds: 1)),
  m1('1m', Duration(minutes: 1)),
  m3('3m', Duration(minutes: 3)),
  m5('5m', Duration(minutes: 5)),
  m15('15m', Duration(minutes: 15)),
  m30('30m', Duration(minutes: 30)),
  h1('1h', Duration(hours: 1)),
  h2('2h', Duration(hours: 2)),
  h4('4h', Duration(hours: 4)),
  h6('6h', Duration(hours: 6)),
  h8('8h', Duration(hours: 8)),
  h12('12h', Duration(hours: 12)),
  d1('1d', Duration(days: 1)),
  d3('3d', Duration(days: 3)),
  w1('1w', Duration(days: 7)),
  mo1('1M', Duration(days: 30));

  const ChartTimeframe(this.wire, this.step);

  /// As the exchange spells it.
  final String wire;

  /// One candle's length; a month's is not fixed, so 30 days stands for it
  /// where only a width is needed (the web's `barSeconds`).
  final Duration step;

  /// The stored timeframe of the same interval (BR-08), or null.
  Timeframe? get stored => Timeframe.fromWire(wire);

  /// Days and longer open at 00:00 UTC, as the exchange builds them.
  bool get dailyOrLonger =>
      this == d1 || this == d3 || this == w1 || this == mo1;

  static ChartTimeframe? fromWire(String? wire) =>
      values.where((tf) => tf.wire == wire).firstOrNull;

  static ChartTimeframe ofStored(Timeframe tf) =>
      values.firstWhere((each) => each.wire == tf.wire);

  /// The intervals a market offers: no 1s on Futures.
  static List<ChartTimeframe> offeredOn({required bool spot}) => [
    for (final tf in values)
      if (spot || tf != s1) tf,
  ];

  /// 1970-01-05, the first Monday after the epoch: the exchange's weeks
  /// start on Monday.
  static final _firstMonday = DateTime.utc(1970, 1, 5);

  /// The open of the candle [at] falls in, in UTC: calendar months for 1M,
  /// Monday weeks for 1w, the candle length from the epoch otherwise (3d
  /// included), as the exchange (the web's `candleOpen`).
  DateTime openOf(DateTime at) {
    final utc = at.toUtc();
    if (this == mo1) return DateTime.utc(utc.year, utc.month);
    final span = step.inMilliseconds;
    final base = this == w1 ? _firstMonday.millisecondsSinceEpoch : 0;
    final since = utc.millisecondsSinceEpoch - base;
    // Dart's % is never negative for a positive span: a floor.
    return DateTime.fromMillisecondsSinceEpoch(
      since - since % span + base,
      isUtc: true,
    );
  }

  /// The open of the candle after the one opened at [open].
  DateTime nextOpen(DateTime open) =>
      this == mo1 ? DateTime.utc(open.year, open.month + 1) : open.add(step);
}

/// The market trades of a push (oldest first) folded into the candles of a
/// timeframe the backend does not stream (TR-35; the web's `foldTrades`): a
/// trade of the forming candle moves its high, low and close and adds its
/// quote volume; a trade of a later candle closes the forming one and opens
/// the next at its price; an older trade is left to the next page. Exact
/// decimals. Returns [candles] itself when nothing changed.
List<Candle> foldTrades(
  List<Candle> candles,
  List<({String price, String quantity, DateTime time})> trades,
  ChartTimeframe tf,
) {
  if (candles.isEmpty || trades.isEmpty) return candles;
  var list = candles;
  for (final trade in trades) {
    final price = Decimal.tryParse(trade.price);
    final quantity = Decimal.tryParse(trade.quantity);
    if (price == null || quantity == null) continue;
    final at = tf.openOf(trade.time);
    final last = list.last;
    if (at.isBefore(last.openTime)) continue;
    final quote = price * quantity;
    if (at.isAfter(last.openTime)) {
      list = [
        ...list.sublist(0, list.length - 1),
        if (!last.closed) _closedCopy(last) else last,
        Candle(
          openTime: at,
          open: trade.price,
          high: trade.price,
          low: trade.price,
          close: trade.price,
          quoteVolume: quote.toString(),
          closed: false,
        ),
      ];
      continue;
    }
    final high = Decimal.parse(last.high);
    final low = Decimal.parse(last.low);
    list = [
      ...list.sublist(0, list.length - 1),
      Candle(
        openTime: last.openTime,
        open: last.open,
        high: price > high ? trade.price : last.high,
        low: price < low ? trade.price : last.low,
        close: trade.price,
        quoteVolume: (Decimal.parse(last.quoteVolume) + quote).toString(),
        closed: false,
      ),
    ];
  }
  return list;
}

Candle _closedCopy(Candle c) => Candle(
  openTime: c.openTime,
  open: c.open,
  high: c.high,
  low: c.low,
  close: c.close,
  quoteVolume: c.quoteVolume,
);
