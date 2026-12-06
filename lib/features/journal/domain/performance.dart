import 'package:decimal/decimal.dart';

import '../../../core/json/json_read.dart';
import '../../market/domain/market.dart';
import 'journal.dart';

/// The filters of SCR-23, the same on every `/journal/performance/*` read
/// (`PerformanceFilterRequest`). Days are UTC+7 `yyyy-MM-dd` on the exit
/// time; [to] is the first day no longer counted. Null is the server's
/// default: from the first trade, until tomorrow, both markets, SIMULATED.
class PerformanceFilter {
  const PerformanceFilter({
    this.from,
    this.to,
    this.market,
    this.source,
    this.pairId,
    this.strategyId,
  });

  final String? from;
  final String? to;
  final Market? market;

  /// Null on the server is SIMULATED (BR-41); `ALL` is every source.
  final PerformanceSource? source;
  final String? pairId;
  final String? strategyId;

  Map<String, Object?> get query => {
    'from': ?from,
    'to': ?to,
    'market': ?market?.wire,
    'source': ?source?.wire,
    'pairId': ?pairId,
    'strategyId': ?strategyId,
  };

  @override
  bool operator ==(Object other) =>
      other is PerformanceFilter && '${other.query}' == '$query';

  @override
  int get hashCode => '$query'.hashCode;
}

/// The source filter of SCR-23: a trade source (BR-41) or all of them.
enum PerformanceSource {
  simulated('SIMULATED'),
  demoOrder('DEMO_ORDER'),
  manual('MANUAL'),
  all('ALL');

  const PerformanceSource(this.wire);

  final String wire;

  static PerformanceSource of(TradeSource source) => switch (source) {
    TradeSource.simulated => simulated,
    TradeSource.demoOrder => demoOrder,
    TradeSource.manual => manual,
  };
}

/// The breakdowns of SCR-23.
enum PerformanceGroup {
  coin('by-coin'),
  strategy('by-strategy'),
  market('by-market');

  const PerformanceGroup(this.path);

  final String path;
}

/// `GET /journal/performance/summary` (UC-25, BR-42): what every plan
/// gets, and [advanced] for the plans with ADVANCED_PERFORMANCE (null
/// otherwise: the server decides, BR-62).
class PerformanceSummary {
  const PerformanceSummary({
    required this.trades,
    required this.wins,
    required this.losses,
    required this.totalNetPnl,
    this.winRate,
    this.breakeven = 0,
    this.provisionalTrades = 0,
    this.totalFees,
    this.totalFunding,
    this.from,
    this.to,
    this.advanced,
  });

  final int trades;
  final int wins;
  final int losses;
  final int breakeven;

  /// 0 to 1; null without a win or a loss.
  final String? winRate;
  final String totalNetPnl;

  /// Trades whose funding may still arrive (D-97).
  final int provisionalTrades;
  final String? totalFees;

  /// Positive when received.
  final String? totalFunding;

  /// The period the server counted (UTC+7 days).
  final DateTime? from;
  final DateTime? to;
  final PerformanceAdvanced? advanced;
}

/// The full metrics of SCR-23; amounts and R multiples are decimal texts,
/// null when the trades do not give one.
class PerformanceAdvanced {
  const PerformanceAdvanced({
    this.averageWin,
    this.averageLoss,
    this.profitFactor,
    this.averagePlannedRiskReward,
    this.averageRealizedR,
    this.tradesWithR = 0,
    this.largestWin,
    this.largestLoss,
    this.maxConsecutiveLosses = 0,
    this.maxDrawdown,
    this.averageEntryDeviationR,
    this.costOfLateEntryR,
    this.averageMaeR,
    this.averageMfeR,
  });

  final String? averageWin;
  final String? averageLoss;
  final String? profitFactor;
  final String? averagePlannedRiskReward;
  final String? averageRealizedR;
  final int tradesWithR;
  final String? largestWin;
  final String? largestLoss;
  final int maxConsecutiveLosses;
  final String? maxDrawdown;
  final String? averageEntryDeviationR;
  final String? costOfLateEntryR;
  final String? averageMaeR;
  final String? averageMfeR;
}

/// One row of a breakdown, the highest net P/L first. [key] is the pair,
/// strategy or market id; null for the trades without a strategy.
class PerformanceRow {
  const PerformanceRow({
    required this.label,
    required this.trades,
    required this.wins,
    required this.losses,
    required this.breakeven,
    required this.netPnl,
    this.key,
    this.winRate,
    this.profitFactor,
    this.averageRealizedR,
  });

  final String? key;
  final String label;
  final int trades;
  final int wins;
  final int losses;
  final int breakeven;
  final String? winRate;
  final String netPnl;
  final String? profitFactor;
  final String? averageRealizedR;
}

/// One day with an exit on the equity curve (UTC+7).
class EquityPoint {
  const EquityPoint({
    required this.day,
    required this.trades,
    required this.netPnl,
    required this.cumulativeNetPnl,
  });

  final DateTime day;
  final int trades;
  final String netPnl;
  final String cumulativeNetPnl;
}

int _count(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is int) return value;
  throw DecodeException('$key is not a whole number');
}

/// A count the server added later: 0 when absent, refused when not whole.
int _optionalCount(Map<String, Object?> json, String key) =>
    json[key] == null ? 0 : _count(json, key);

String _decimal(Object? value, String key) {
  final text = value is String ? value : (value is num ? '$value' : null);
  if (text == null || Decimal.tryParse(text) == null) {
    throw DecodeException('$key is not a decimal');
  }
  return text;
}

String? _optionalDecimal(Map<String, Object?> json, String key) =>
    json[key] == null ? null : _decimal(json[key], key);

final _day = RegExp(r'^\d{4}-\d{2}-\d{2}$');

DateTime _readDay(Object? value, String key) {
  if (value is String && _day.hasMatch(value)) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) return DateTime(parsed.year, parsed.month, parsed.day);
  }
  throw DecodeException('$key is not a day');
}

DateTime? _optionalDay(Map<String, Object?> json, String key) =>
    json[key] == null ? null : _readDay(json[key], key);

PerformanceSummary decodePerformanceSummary(Object? body) {
  final json = asJsonObject(body, 'performance summary');
  final advanced = json['advanced'];
  return PerformanceSummary(
    trades: _count(json, 'trades'),
    wins: _count(json, 'wins'),
    losses: _count(json, 'losses'),
    breakeven: _optionalCount(json, 'breakeven'),
    winRate: _optionalDecimal(json, 'winRate'),
    totalNetPnl: _decimal(json['totalNetPnl'], 'totalNetPnl'),
    provisionalTrades: _optionalCount(json, 'provisionalTrades'),
    totalFees: _optionalDecimal(json, 'totalFees'),
    totalFunding: _optionalDecimal(json, 'totalFunding'),
    from: _optionalDay(json, 'from'),
    to: _optionalDay(json, 'to'),
    advanced: advanced == null ? null : _decodeAdvanced(advanced),
  );
}

PerformanceAdvanced _decodeAdvanced(Object? body) {
  final json = asJsonObject(body, 'advanced performance');
  String? d(String key) => _optionalDecimal(json, key);
  return PerformanceAdvanced(
    averageWin: d('averageWin'),
    averageLoss: d('averageLoss'),
    profitFactor: d('profitFactor'),
    averagePlannedRiskReward: d('averagePlannedRiskReward'),
    averageRealizedR: d('averageRealizedR'),
    tradesWithR: _optionalCount(json, 'tradesWithR'),
    largestWin: d('largestWin'),
    largestLoss: d('largestLoss'),
    maxConsecutiveLosses: _optionalCount(json, 'maxConsecutiveLosses'),
    maxDrawdown: d('maxDrawdown'),
    averageEntryDeviationR: d('averageEntryDeviationR'),
    costOfLateEntryR: d('costOfLateEntryR'),
    averageMaeR: d('averageMaeR'),
    averageMfeR: d('averageMfeR'),
  );
}

List<Object?> _list(Object? body, String what) => switch (body) {
  final List<Object?> list => list,
  _ => throw DecodeException('$what is not a list'),
};

List<PerformanceRow> decodePerformanceRows(Object? body) => [
  for (final item in _list(body, 'breakdown'))
    () {
      final json = asJsonObject(item, 'breakdown row');
      return PerformanceRow(
        key: readOptionalString(json, 'key'),
        label: readString(json, 'label'),
        trades: _count(json, 'trades'),
        wins: _count(json, 'wins'),
        losses: _count(json, 'losses'),
        breakeven: _optionalCount(json, 'breakeven'),
        winRate: _optionalDecimal(json, 'winRate'),
        netPnl: _decimal(json['netPnl'], 'netPnl'),
        profitFactor: _optionalDecimal(json, 'profitFactor'),
        averageRealizedR: _optionalDecimal(json, 'averageRealizedR'),
      );
    }(),
];

List<EquityPoint> decodeEquityCurve(Object? body) => [
  for (final item in _list(body, 'equity curve'))
    () {
      final json = asJsonObject(item, 'equity point');
      return EquityPoint(
        day: _readDay(json['day'], 'day'),
        trades: _count(json, 'trades'),
        netPnl: _decimal(json['netPnl'], 'netPnl'),
        cumulativeNetPnl: _decimal(
          json['cumulativeNetPnl'],
          'cumulativeNetPnl',
        ),
      );
    }(),
];
