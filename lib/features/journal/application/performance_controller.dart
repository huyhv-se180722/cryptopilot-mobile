import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/session_controller.dart';
import '../../../core/errors/api_failure.dart';
import '../../../core/state/load_after_build.dart';
import '../../market/domain/market.dart';
import '../data/performance_api.dart';
import '../domain/performance.dart';

/// The periods of SCR-23, as the web offers them.
enum PerformancePeriod {
  days7(7),
  days30(30),
  days90(90),
  year(365),
  all(null),
  custom(null);

  const PerformancePeriod(this.days);

  final int? days;
}

/// The day of [at] in UTC+7, the zone of the backend's days (`yyyy-MM-dd`).
DateTime businessDay(DateTime at) {
  final local = at.toUtc().add(const Duration(hours: 7));
  return DateTime(local.year, local.month, local.day);
}

String dayText(DateTime day) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${day.year}-${two(day.month)}-${two(day.day)}';
}

/// The filters of SCR-23 as the Trader sees them.
@immutable
class PerformanceView {
  const PerformanceView({
    this.period = PerformancePeriod.all,
    this.from,
    this.to,
    this.market,
    this.source = PerformanceSource.simulated,
    this.pairId,
    this.strategyId,
  });

  final PerformancePeriod period;

  /// Custom period: the first and last day shown, both included.
  final DateTime? from;
  final DateTime? to;

  /// Null for both markets.
  final Market? market;
  final PerformanceSource source;
  final String? pairId;
  final String? strategyId;

  /// The request: a preset counts today, so it sends `from` alone; the
  /// API's `to` is the first day not counted, one after the last shown.
  PerformanceFilter filter(DateTime today, {required bool withStrategy}) {
    final days = period.days;
    final custom = period == PerformancePeriod.custom;
    return PerformanceFilter(
      from: custom
          ? (from == null ? null : dayText(from!))
          : days == null
          ? null
          : dayText(today.subtract(Duration(days: days - 1))),
      to: custom && to != null
          ? dayText(to!.add(const Duration(days: 1)))
          : null,
      market: market,
      source: source,
      pairId: pairId,
      strategyId: withStrategy ? strategyId : null,
    );
  }

  PerformanceView copyWith({
    PerformancePeriod? period,
    DateTime? from,
    bool clearFrom = false,
    DateTime? to,
    bool clearTo = false,
    Market? market,
    bool allMarkets = false,
    PerformanceSource? source,
    String? pairId,
    bool clearPair = false,
    String? strategyId,
    bool clearStrategy = false,
  }) => PerformanceView(
    period: period ?? this.period,
    from: clearFrom ? null : from ?? this.from,
    to: clearTo ? null : to ?? this.to,
    market: allMarkets ? null : market ?? this.market,
    source: source ?? this.source,
    pairId: clearPair ? null : pairId ?? this.pairId,
    strategyId: clearStrategy ? null : strategyId ?? this.strategyId,
  );
}

@immutable
class PerformanceState {
  const PerformanceState({
    this.view = const PerformanceView(),
    this.group = PerformanceGroup.coin,
    this.summary,
    this.failure,
    this.loading = true,
    this.curve,
    this.curveFailure,
    this.rows,
    this.rowsFailure,
    this.strategies = const [],
    this.refused = false,
  });

  final PerformanceView view;
  final PerformanceGroup group;
  final PerformanceSummary? summary;

  /// The summary was refused; a filter error carries its fields.
  final ApiFailure? failure;
  final bool loading;
  final List<EquityPoint>? curve;
  final ApiFailure? curveFailure;
  final List<PerformanceRow>? rows;
  final ApiFailure? rowsFailure;

  /// The strategies with trades in the period, for the strategy filter.
  final List<PerformanceRow> strategies;

  /// An advanced read answered 403 MSG29 although the summary had them.
  final bool refused;

  /// The plan has the full metrics: the server sent them (BR-62).
  bool get advancedOn => summary?.advanced != null && !refused;

  /// The filter fields the server refused (`from`, `to`, …).
  Map<String, String> get filterErrors => switch (failure) {
    ProblemFailure(:final problem) => problem.fieldErrors,
    _ => const {},
  };

  PerformanceState copyWith({
    PerformanceView? view,
    PerformanceGroup? group,
    PerformanceSummary? summary,
    bool clearSummary = false,
    ApiFailure? failure,
    bool clearFailure = false,
    bool? loading,
    List<EquityPoint>? curve,
    bool clearCurve = false,
    ApiFailure? curveFailure,
    bool clearCurveFailure = false,
    List<PerformanceRow>? rows,
    bool clearRows = false,
    ApiFailure? rowsFailure,
    bool clearRowsFailure = false,
    List<PerformanceRow>? strategies,
    bool? refused,
  }) => PerformanceState(
    view: view ?? this.view,
    group: group ?? this.group,
    summary: clearSummary ? null : summary ?? this.summary,
    failure: clearFailure ? null : failure ?? this.failure,
    loading: loading ?? this.loading,
    curve: clearCurve ? null : curve ?? this.curve,
    curveFailure: clearCurveFailure ? null : curveFailure ?? this.curveFailure,
    rows: clearRows ? null : rows ?? this.rows,
    rowsFailure: clearRowsFailure ? null : rowsFailure ?? this.rowsFailure,
    strategies: strategies ?? this.strategies,
    refused: refused ?? this.refused,
  );
}

final performanceControllerProvider =
    NotifierProvider.autoDispose<PerformanceController, PerformanceState>(
      PerformanceController.new,
    );

/// SCR-23 (SRS 3.6.3, UC-25, BR-41, BR-42, BR-62): the summary every plan
/// gets, then the equity curve, the breakdowns and the strategy list only
/// when the server sent the full metrics (FREE never calls them, as on the
/// web). A newer filter drops the answers of the one before.
class PerformanceController extends Notifier<PerformanceState> {
  int _generation = 0;

  @override
  PerformanceState build() {
    ref.loadAfterBuild(load);
    return const PerformanceState();
  }

  PerformanceApi get _api => ref.read(performanceApiProvider);

  DateTime get _today => businessDay(ref.read(clockProvider)());

  Future<void> load() async {
    final generation = ++_generation;
    final view = state.view;
    state = state.copyWith(loading: true, clearFailure: true);
    try {
      final summary = await _api.summary(
        view.filter(_today, withStrategy: true),
      );
      if (!ref.mounted || generation != _generation) return;
      state = state.copyWith(
        summary: summary,
        loading: false,
        refused: false,
        clearCurve: true,
        clearRows: true,
        clearCurveFailure: true,
        clearRowsFailure: true,
      );
      if (summary.advanced != null && summary.trades > 0) {
        unawaited(_advanced(generation));
      }
    } on ApiFailure catch (failure) {
      if (!ref.mounted || generation != _generation) return;
      state = state.copyWith(
        failure: failure,
        loading: false,
        clearSummary: true,
      );
    }
  }

  Future<void> _advanced(int generation) async {
    final filter = state.view.filter(_today, withStrategy: true);
    final options = state.view.filter(_today, withStrategy: false);
    await Future.wait([
      _curve(generation, filter),
      _rows(generation, state.group, filter),
      _strategies(generation, options),
    ]);
  }

  bool _locked(ApiFailure failure) =>
      failure is ProblemFailure && failure.code == 'PLAN_FEATURE_NOT_INCLUDED';

  Future<void> _curve(int generation, PerformanceFilter filter) async {
    try {
      final curve = await _api.equityCurve(filter);
      if (ref.mounted && generation == _generation) {
        state = state.copyWith(curve: curve, clearCurveFailure: true);
      }
    } on ApiFailure catch (failure) {
      if (ref.mounted && generation == _generation) {
        state = _locked(failure)
            ? state.copyWith(refused: true)
            : state.copyWith(curveFailure: failure);
      }
    }
  }

  Future<void> _rows(
    int generation,
    PerformanceGroup group,
    PerformanceFilter filter,
  ) async {
    try {
      final rows = await _api.breakdown(group, filter);
      if (ref.mounted && generation == _generation && group == state.group) {
        state = state.copyWith(rows: rows, clearRowsFailure: true);
      }
    } on ApiFailure catch (failure) {
      if (ref.mounted && generation == _generation && group == state.group) {
        state = _locked(failure)
            ? state.copyWith(refused: true)
            : state.copyWith(rowsFailure: failure);
      }
    }
  }

  Future<void> _strategies(int generation, PerformanceFilter filter) async {
    try {
      final rows = await _api.breakdown(PerformanceGroup.strategy, filter);
      if (ref.mounted && generation == _generation) {
        state = state.copyWith(
          strategies: [
            for (final row in rows)
              if (row.key != null) row,
          ],
        );
      }
    } on ApiFailure {
      // The filter then offers no strategy; the page is complete without.
    }
  }

  /// New filters: everything is read again.
  void setView(PerformanceView view) {
    final market = state.view.market;
    // Another market may not list the chosen pair.
    state = state.copyWith(
      view: view.market != market ? view.copyWith(clearPair: true) : view,
    );
    unawaited(load());
  }

  void selectGroup(PerformanceGroup group) {
    if (group == state.group) return;
    state = state.copyWith(
      group: group,
      clearRows: true,
      clearRowsFailure: true,
    );
    if (state.advancedOn) {
      unawaited(
        _rows(
          _generation,
          group,
          state.view.filter(_today, withStrategy: true),
        ),
      );
    }
  }

  void retryAdvanced() {
    if (!state.advancedOn) return;
    state = state.copyWith(clearCurveFailure: true, clearRowsFailure: true);
    unawaited(_advanced(_generation));
  }
}
