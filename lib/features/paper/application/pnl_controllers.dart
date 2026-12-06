import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/session_controller.dart';
import '../../../core/errors/api_failure.dart';
import '../../../core/state/load_after_build.dart';
import '../data/futures_api.dart';
import '../data/paper_api.dart';
import '../data/paper_repository.dart';
import '../domain/futures_history.dart';
import '../domain/paper.dart';
import '../domain/paper_pnl.dart';
import 'assets_controller.dart';

@immutable
class ResetState {
  const ResetState({
    this.quota,
    this.quotaFailure,
    this.resetting = false,
    this.failure,
  });

  /// Null until read.
  final ResetQuota? quota;
  final ApiFailure? quotaFailure;
  final bool resetting;

  /// The last reset was refused; neither wallet changed.
  final ApiFailure? failure;
}

final resetControllerProvider =
    NotifierProvider.autoDispose<ResetController, ResetState>(
      ResetController.new,
    );

/// Resetting both demo wallets to their opening grants (D-86 Q-T5
/// revised): the resets left in the paid period, then one reset. The server
/// refuses while either wallet has a working order or the Futures wallet an
/// open position, and neither wallet changes then.
class ResetController extends Notifier<ResetState> {
  @override
  ResetState build() {
    ref.loadAfterBuild(loadQuota);
    return const ResetState();
  }

  PaperApi get _api => ref.read(paperApiProvider);

  Future<void> loadQuota() async {
    state = ResetState(quota: state.quota);
    try {
      final quota = await _api.resetQuota();
      if (ref.mounted) state = ResetState(quota: quota);
    } on ApiFailure catch (failure) {
      if (ref.mounted) {
        state = ResetState(quota: state.quota, quotaFailure: failure);
      }
    }
  }

  /// True once both wallets are reset; the wallets and the PnL shown are
  /// read again.
  Future<bool> reset() async {
    if (state.resetting) return false;
    state = ResetState(quota: state.quota, resetting: true);
    try {
      final done = await _api.resetWallets();
      if (!ref.mounted) return true;
      state = ResetState(quota: done.quota);
      await Future.wait([
        if (ref.exists(assetsControllerProvider))
          ref.read(assetsControllerProvider.notifier).refresh()
        else
          ref.read(paperAccountProvider.notifier).load(),
        if (ref.exists(pnlPageProvider))
          ref.read(pnlPageProvider.notifier).load(),
      ]);
      return true;
    } on ApiFailure catch (failure) {
      if (ref.mounted) {
        state = ResetState(quota: state.quota, failure: failure);
      }
      return false;
    }
  }
}

/// What the Futures wallet's balance changes of a period add up to (as the
/// web's `sumIncome`): transfers and resets move funds, they are no PnL.
@immutable
class FuturesPeriodSums {
  const FuturesPeriodSums({
    required this.realized,
    required this.funding,
    required this.fees,
  });

  factory FuturesPeriodSums.of(List<FuturesIncome> rows) {
    var realized = Decimal.zero;
    var funding = Decimal.zero;
    var fees = Decimal.zero;
    for (final row in rows) {
      final amount = Decimal.tryParse(row.income);
      if (amount == null) continue;
      switch (row.type) {
        case IncomeType.realizedPnl:
          realized += amount;
        case IncomeType.fundingFee:
          funding += amount;
        case IncomeType.transfer || IncomeType.reset:
          break;
        case _:
          fees += amount;
      }
    }
    return FuturesPeriodSums(
      realized: realized.toString(),
      funding: funding.toString(),
      fees: fees.toString(),
    );
  }

  final String realized;
  final String funding;
  final String fees;

  String get net =>
      (Decimal.parse(realized) + Decimal.parse(funding) + Decimal.parse(fees))
          .toString();
}

@immutable
class PnlPageState {
  const PnlPageState({
    this.days = 30,
    this.scope = PnlScope.all,
    this.equity,
    this.equityFailure,
    this.spot,
    this.spotFailure,
    this.analysis,
    this.analysisFailure,
    this.futures,
    this.futuresFailure,
  });

  final int days;
  final PnlScope scope;
  final PaperEquity? equity;
  final ApiFailure? equityFailure;
  final SpotPnl? spot;
  final ApiFailure? spotFailure;

  /// Null while the analysis of [scope] and [days] is read.
  final PnlAnalysis? analysis;
  final ApiFailure? analysisFailure;
  final FuturesPeriodSums? futures;
  final ApiFailure? futuresFailure;

  PnlPageState copyWith({
    int? days,
    PnlScope? scope,
    PaperEquity? equity,
    bool clearEquity = false,
    ApiFailure? equityFailure,
    SpotPnl? spot,
    ApiFailure? spotFailure,
    PnlAnalysis? analysis,
    bool clearAnalysis = false,
    ApiFailure? analysisFailure,
    FuturesPeriodSums? futures,
    bool clearFutures = false,
    ApiFailure? futuresFailure,
  }) => PnlPageState(
    days: days ?? this.days,
    scope: scope ?? this.scope,
    equity: clearEquity ? null : equity ?? this.equity,
    equityFailure: equityFailure,
    spot: spot ?? this.spot,
    spotFailure: spotFailure,
    analysis: clearAnalysis ? null : analysis ?? this.analysis,
    analysisFailure: analysisFailure,
    futures: clearFutures ? null : futures ?? this.futures,
    futuresFailure: futuresFailure,
  );
}

final pnlPageProvider =
    NotifierProvider.autoDispose<PnlPageController, PnlPageState>(
      PnlPageController.new,
    );

/// The demo PnL page (TR-13, TR-28, as the web's `/trade/pnl`): the
/// account's worth over 7, 30 or 90 days, the Spot coins' unrealised PnL,
/// the analysis of one wallet or both, and what the Futures wallet's
/// balance changes added up to in the period. Every figure is the
/// backend's; an answer for a period or wallet no longer shown is dropped.
class PnlPageController extends Notifier<PnlPageState> {
  /// The most balance changes read for a period (the backend's limit).
  static const incomeLimit = 1000;

  int _equity = 0;
  int _analysis = 0;
  int _futures = 0;

  @override
  PnlPageState build() {
    ref.loadAfterBuild(load);
    return const PnlPageState();
  }

  PaperApi get _api => ref.read(paperApiProvider);

  Future<void> load() async {
    try {
      await ref.read(paperAccountProvider.notifier).opened;
    } on ApiFailure catch (failure) {
      if (ref.mounted) {
        state = state.copyWith(
          equityFailure: failure,
          spotFailure: failure,
          analysisFailure: failure,
          futuresFailure: failure,
        );
      }
      return;
    }
    if (!ref.mounted) return;
    await Future.wait([
      loadEquity(),
      loadSpot(),
      loadAnalysis(),
      loadFutures(),
    ]);
  }

  Future<void> loadEquity() async {
    final request = ++_equity;
    final days = state.days;
    try {
      final equity = await _api.equity(days: days);
      if (ref.mounted && request == _equity) {
        state = _keep(equity: equity);
      }
    } on ApiFailure catch (failure) {
      if (ref.mounted && request == _equity) {
        state = _keep(equityFailure: failure, clearEquity: true);
      }
    }
  }

  Future<void> loadSpot() async {
    try {
      final spot = await _api.spotPnl();
      if (ref.mounted) state = _keep(spot: spot);
    } on ApiFailure catch (failure) {
      if (ref.mounted) state = _keep(spotFailure: failure);
    }
  }

  Future<void> loadAnalysis() async {
    final request = ++_analysis;
    final (scope, days) = (state.scope, state.days);
    try {
      final analysis = await _api.pnlAnalysis(scope: scope, days: days);
      if (ref.mounted && request == _analysis) {
        state = _keep(analysis: analysis);
      }
    } on ApiFailure catch (failure) {
      if (ref.mounted && request == _analysis) {
        state = _keep(analysisFailure: failure, clearAnalysis: true);
      }
    }
  }

  Future<void> loadFutures() async {
    final request = ++_futures;
    final from = ref
        .read(clockProvider)()
        .toUtc()
        .subtract(Duration(days: state.days));
    try {
      final rows = await ref
          .read(futuresApiProvider)
          .income(from: from, limit: incomeLimit);
      if (ref.mounted && request == _futures) {
        state = _keep(futures: FuturesPeriodSums.of(rows));
      }
    } on ApiFailure catch (failure) {
      if (ref.mounted && request == _futures) {
        state = _keep(futuresFailure: failure, clearFutures: true);
      }
    }
  }

  void selectDays(int days) {
    if (days == state.days || !pnlPeriods.contains(days)) return;
    state = state.copyWith(
      days: days,
      clearEquity: true,
      clearAnalysis: true,
      clearFutures: true,
      spotFailure: state.spotFailure,
    );
    unawaited(loadEquity());
    unawaited(loadAnalysis());
    unawaited(loadFutures());
  }

  void selectScope(PnlScope scope) {
    if (scope == state.scope) return;
    state = _keep(scope: scope, clearAnalysis: true);
    unawaited(loadAnalysis());
  }

  /// [PnlPageState.copyWith] keeps every other part's failure as it is.
  PnlPageState _keep({
    PnlScope? scope,
    PaperEquity? equity,
    bool clearEquity = false,
    ApiFailure? equityFailure,
    SpotPnl? spot,
    ApiFailure? spotFailure,
    PnlAnalysis? analysis,
    bool clearAnalysis = false,
    ApiFailure? analysisFailure,
    FuturesPeriodSums? futures,
    bool clearFutures = false,
    ApiFailure? futuresFailure,
  }) => state.copyWith(
    scope: scope,
    equity: equity,
    clearEquity: clearEquity,
    equityFailure:
        equityFailure ?? (equity != null ? null : state.equityFailure),
    spot: spot,
    spotFailure: spotFailure ?? (spot != null ? null : state.spotFailure),
    analysis: analysis,
    clearAnalysis: clearAnalysis,
    analysisFailure:
        analysisFailure ??
        (analysis != null || clearAnalysis ? null : state.analysisFailure),
    futures: futures,
    clearFutures: clearFutures,
    futuresFailure:
        futuresFailure ?? (futures != null ? null : state.futuresFailure),
  );
}
