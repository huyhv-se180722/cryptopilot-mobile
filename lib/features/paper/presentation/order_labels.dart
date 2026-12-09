import 'package:decimal/decimal.dart';

import '../../../core/format/decimal_format.dart';
import '../../../core/i18n/app_localizations.dart';
import '../domain/paper.dart';

/// An order's status in words (web R1-11), Spot and Futures alike.
String orderStatusText(AppLocalizations l, OrderStatus status) =>
    switch (status) {
      OrderStatus.newOrder => l.orderStatusNew,
      OrderStatus.pendingNew => l.orderStatusPendingNew,
      OrderStatus.partiallyFilled => l.orderStatusPartiallyFilled,
      OrderStatus.filled => l.orderStatusFilled,
      OrderStatus.canceled => l.orderStatusCanceled,
      OrderStatus.expired => l.orderStatusExpired,
      OrderStatus.rejected => l.orderStatusRejected,
    };

/// Why an order ended other than by filling, in words; null without a
/// reason or for one this build does not know (the backend sends a short
/// code, not an enum: never the code itself, as the web).
String? orderReasonText(AppLocalizations l, String? reason) => switch (reason) {
  'OCO_OTHER_EXECUTED' => l.orderReasonOcoOtherExecuted,
  'PAIR_NOT_TRADING' => l.orderReasonPairNotTrading,
  'NOT_FILLABLE_ON_ARRIVAL' => l.orderReasonNotFillableOnArrival,
  'POST_ONLY_WOULD_TAKE' => l.orderReasonPostOnlyWouldTake,
  'INSUFFICIENT_BALANCE' => l.orderReasonInsufficientBalance,
  'DEPTH_EXHAUSTED' => l.orderReasonDepthExhausted,
  _ => null,
};

/// A ledger entry type in words, as the web's wallet history (release
/// check 2026-12-08).
String ledgerTypeText(AppLocalizations l, LedgerType type) => switch (type) {
  LedgerType.initialGrant => l.historyLedgerInitialGrant,
  LedgerType.trade => l.historyLedgerTrade,
  LedgerType.fee => l.historyLedgerFee,
  LedgerType.realizedPnl => l.historyLedgerRealizedPnl,
  LedgerType.fundingFee => l.historyLedgerFundingFee,
  LedgerType.transfer => l.historyLedgerTransfer,
  LedgerType.liquidationFee => l.historyLedgerLiquidationFee,
  LedgerType.insuranceCover => l.historyLedgerInsuranceCover,
  LedgerType.reset => l.historyLedgerReset,
};

/// A wallet by its name, as the web: Spot or Futures.
String walletText(AppLocalizations l, PaperWallet wallet) => switch (wallet) {
  PaperWallet.spot => l.tradeSpot,
  PaperWallet.futures => l.tradeFutures,
};

/// A Spot order type in words; an unknown one as the backend spells it.
String spotTypeText(AppLocalizations l, SpotOrderType type) => switch (type) {
  SpotOrderType.market => l.tradeKindMarket,
  SpotOrderType.limit => l.tradeKindLimit,
  SpotOrderType.limitMaker => l.orderTypeLimitMaker,
  SpotOrderType.stopLoss => l.orderTypeStopLoss,
  SpotOrderType.stopLossLimit => l.orderTypeStopLossLimit,
  SpotOrderType.takeProfit => l.orderTypeTakeProfit,
  SpotOrderType.takeProfitLimit => l.orderTypeTakeProfitLimit,
  _ => futuresTypeText(l, type.wire),
};

/// A Futures order type (`FuturesOrderResponse.type`) in words.
String futuresTypeText(AppLocalizations l, String type) => switch (type) {
  'MARKET' => l.futKindMarket,
  'LIMIT' => l.futKindLimit,
  'STOP' => l.futKindStopLimit,
  'STOP_MARKET' => l.futKindStopMarket,
  'TAKE_PROFIT' => l.futKindTakeProfitLimit,
  'TAKE_PROFIT_MARKET' => l.futKindTakeProfitMarket,
  'TRAILING_STOP_MARKET' => l.futKindTrailingStop,
  _ => type,
};

bool _positive(String? value) {
  final number = value == null ? null : Decimal.tryParse(value);
  return number != null && number > Decimal.zero;
}

/// The price of an order in a history row (web R1-11): its own when it has
/// one; otherwise what it filled at on average; otherwise "Market" for an
/// order without a price of its own ([market]: the backend sends 0 or
/// nothing), else `--`. Never a 0 price.
String orderPriceText(
  AppLocalizations l, {
  required String? price,
  required String? avgPrice,
  required bool market,
}) {
  if (_positive(price)) return formatTrimmed(price);
  if (_positive(avgPrice)) return formatTrimmed(avgPrice);
  return market ? l.tradeKindMarket : '--';
}

/// Order types that carry no price of their own.
bool isMarketType(String type) =>
    type == 'MARKET' ||
    type == 'STOP_MARKET' ||
    type == 'TAKE_PROFIT_MARKET' ||
    type == 'TRAILING_STOP_MARKET' ||
    type == 'STOP_LOSS' ||
    type == 'TAKE_PROFIT';
