import 'package:flutter/foundation.dart';

import '../../../core/json/json_read.dart';
import 'paper.dart';

/// The demo wallet resets of the current paid period (`ResetQuotaResponse`,
/// D-86 Q-T5 revised: PRO 5, PREMIUM 10, none on FREE).
@immutable
class ResetQuota {
  const ResetQuota({
    required this.tier,
    required this.allowed,
    required this.used,
    required this.remaining,
    this.periodStart,
  });

  /// FREE, PRO or PREMIUM, as sent.
  final String tier;
  final int allowed;
  final int used;
  final int remaining;

  /// When the paid period began; null on FREE.
  final DateTime? periodStart;

  bool get free => tier == 'FREE';

  /// A paid tier granted without a payment: no period to count resets in.
  bool get noPaidPeriod => !free && allowed == 0;

  bool get usedUp => allowed > 0 && remaining == 0;

  bool get canReset => !free && !noPaidPeriod && !usedUp;
}

/// Both wallets back at their opening grants, and the resets left.
@immutable
class WalletReset {
  const WalletReset({
    required this.spot,
    required this.futures,
    required this.quota,
  });

  final Wallet spot;
  final Wallet futures;
  final ResetQuota quota;
}

/// The wallets an analysis covers (`market`; absent asks for both).
enum PnlScope {
  all(null),
  spot('SPOT'),
  futures('FUTURES');

  const PnlScope(this.wire);

  /// The query value; null for both wallets.
  final String? wire;

  static PnlScope decode(String value) => switch (value) {
    'ALL' => all,
    'SPOT' => spot,
    'FUTURES' => futures,
    _ => throw DecodeException('market $value is unknown'),
  };
}

/// The periods of the analysis (the backend takes 7, 30 or 90 days).
const pnlPeriods = [7, 30, 90];

/// One UTC day of the analysis.
@immutable
class PnlDay {
  const PnlDay({
    required this.date,
    required this.pnl,
    required this.cumulativePnl,
  });

  final DateTime date;
  final String pnl;
  final String cumulativePnl;
}

/// The trades closed in the period, each by its net result.
@immutable
class PnlTrades {
  const PnlTrades({
    required this.closed,
    required this.wins,
    required this.losses,
    required this.totalPnl,
    this.winRate,
    this.averageWin,
    this.averageLoss,
    this.profitFactor,
  });

  final int closed;
  final int wins;
  final int losses;
  final String totalPnl;
  final String? winRate;
  final String? averageWin;
  final String? averageLoss;
  final String? profitFactor;
}

/// `PnlAnalysisResponse` (TR-28): the PnL of a period ending today, in USDT.
@immutable
class PnlAnalysis {
  const PnlAnalysis({
    required this.scope,
    required this.days,
    required this.cumulativePnl,
    required this.maxDrawdown,
    required this.complete,
    required this.daily,
    required this.trades,
    this.todayPnl,
    this.maxDrawdownPercent,
  });

  final PnlScope scope;
  final int days;
  final String? todayPnl;
  final String cumulativePnl;
  final String maxDrawdown;
  final String? maxDrawdownPercent;

  /// False when a coin has no current price: today is left out.
  final bool complete;

  /// Oldest first; a day without its snapshots is left out.
  final List<PnlDay> daily;
  final PnlTrades trades;
}

// ---- decoders ------------------------------------------------------------

String _decimal(Map<String, Object?> json, String key) {
  final text = readString(json, key);
  if (num.tryParse(text) == null) {
    throw DecodeException('$key is not a decimal');
  }
  return text;
}

String? _optionalDecimal(Map<String, Object?> json, String key) =>
    json[key] == null ? null : _decimal(json, key);

int _count(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is int && value >= 0) return value;
  throw DecodeException('$key is not a count');
}

ResetQuota decodeResetQuota(Object? body) {
  final json = asJsonObject(body, 'reset quota');
  final tier = readString(json, 'tier');
  if (!const {'FREE', 'PRO', 'PREMIUM'}.contains(tier)) {
    throw DecodeException('tier $tier is unknown');
  }
  return ResetQuota(
    tier: tier,
    allowed: _count(json, 'allowed'),
    used: _count(json, 'used'),
    remaining: _count(json, 'remaining'),
    periodStart: json['periodStart'] == null
        ? null
        : readInstant(json, 'periodStart'),
  );
}

WalletReset decodeWalletReset(Object? body) {
  final json = asJsonObject(body, 'wallet reset');
  return WalletReset(
    spot: decodeWallet(json['spot']),
    futures: decodeWallet(json['futures']),
    quota: decodeResetQuota(json['quota']),
  );
}

PnlAnalysis decodePnlAnalysis(Object? body) {
  final json = asJsonObject(body, 'pnl analysis');
  final daily = json['daily'];
  if (daily is! List) throw const DecodeException('daily is not a list');
  final trades = asJsonObject(json['trades'], 'trades');
  return PnlAnalysis(
    scope: PnlScope.decode(readString(json, 'market')),
    days: _count(json, 'days'),
    todayPnl: _optionalDecimal(json, 'todayPnl'),
    cumulativePnl: _decimal(json, 'cumulativePnl'),
    maxDrawdown: _decimal(json, 'maxDrawdown'),
    maxDrawdownPercent: _optionalDecimal(json, 'maxDrawdownPercent'),
    complete: readBool(json, 'complete'),
    daily: [
      for (final item in daily)
        () {
          final day = asJsonObject(item, 'day');
          final date = DateTime.tryParse(readString(day, 'date'));
          if (date == null) throw const DecodeException('date');
          return PnlDay(
            date: DateTime.utc(date.year, date.month, date.day),
            pnl: _decimal(day, 'pnl'),
            cumulativePnl: _decimal(day, 'cumulativePnl'),
          );
        }(),
    ],
    trades: PnlTrades(
      closed: _count(trades, 'closed'),
      wins: _count(trades, 'wins'),
      losses: _count(trades, 'losses'),
      totalPnl: _decimal(trades, 'totalPnl'),
      winRate: _optionalDecimal(trades, 'winRate'),
      averageWin: _optionalDecimal(trades, 'averageWin'),
      averageLoss: _optionalDecimal(trades, 'averageLoss'),
      profitFactor: _optionalDecimal(trades, 'profitFactor'),
    ),
  );
}
