import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/session_controller.dart';
import '../../../core/errors/api_failure.dart';
import '../../../core/state/load_after_build.dart';
import '../../account/data/profile_api.dart';
import '../../market/domain/market.dart';
import '../data/plan_detail_api.dart';
import '../data/plan_form_api.dart';
import '../domain/plan.dart';
import '../domain/plan_detail.dart';
import '../domain/plan_form.dart';
import 'plan_detail_controller.dart';
import 'plan_lists.dart';

/// What SCR-17 works on: the DRAFT [planId], or a new plan, started on
/// [symbol] and [market] when it was opened from a pair (SCR-10, SCR-11).
typedef PlanFormTarget = ({String? planId, String? symbol, Market? market});

/// Pause after the last change before the panel is calculated again; with
/// a typical answer under 100 ms the panel follows within the 300 ms of
/// SRS 4.2, as on the web.
const planCalculationDelay = Duration(milliseconds: 200);

/// Answers after which the plan on screen is no longer the DRAFT it was.
const _stale = {'TRADING_PLAN_STATUS_TRANSITION_INVALID', 'DATA_CONFLICT'};

@immutable
class PlanFormState {
  const PlanFormState({
    required this.draft,
    required this.checked,
    this.loading = false,
    this.loadFailure,
    this.plan,
    this.pairId,
    this.wantedSymbol,
    this.touched = const {},
    this.accountCapital,
    this.capitalUnset = false,
    this.calculation,
    this.calcFailure,
    this.calculating = false,
    this.saving = false,
    this.saveFailure,
  });

  /// Edit: the DRAFT is being read.
  final bool loading;
  final ApiFailure? loadFailure;

  /// The plan being edited; null for a new plan.
  final PlanDetail? plan;

  /// The chosen pair; a new plan waits for its market's pair list.
  final String? pairId;

  /// The coin to start on once the market's pairs are known.
  final String? wantedSymbol;
  final PlanDraft draft;
  final PlanCheck checked;

  /// The fields changed since the form opened (all of them after a save):
  /// only those show their client error.
  final Set<PlanField> touched;

  /// The profile's default capital (D-121); null until read or when unset.
  final String? accountCapital;

  /// The profile was read and has no default capital: no plan can be sized.
  final bool capitalUnset;

  /// The last good panel; kept while the next one loads or the inputs are
  /// refused, as on the web.
  final PlanCalculation? calculation;
  final ApiFailure? calcFailure;

  /// A change waits for its calculation, or one is on its way.
  final bool calculating;
  final bool saving;
  final ApiFailure? saveFailure;

  bool get editing => plan != null;

  /// Only a DRAFT can be edited (BR-32).
  bool get notEditable => plan != null && !plan!.editable;

  /// A BLOCKING warning stops Save and Activate (MSG18).
  bool get blocked =>
      calculation?.blocksActivation ?? plan?.blocksActivation ?? false;

  /// The server's field errors of the last calculation and save, by name
  /// (`capital`, `quantity`, `notional` included).
  Map<String, String> get serverFields => {
    ...?_fields(calcFailure),
    ...?_fields(saveFailure),
  };

  static Map<String, String>? _fields(ApiFailure? failure) =>
      failure is ProblemFailure ? failure.problem.fieldErrors : null;

  /// The error [field] shows: its client error once changed, else the
  /// server's.
  PlanFieldError? errorOf(PlanField field) {
    final client = switch (checked) {
      PlanRefused(:final errors) => errors[field],
      PlanChecked() => null,
    };
    if (client != null) return touched.contains(field) ? client : null;
    final server = serverFields[field.name];
    return server == null ? null : serverFieldError(field, server);
  }

  PlanFormState copyWith({
    bool? loading,
    ApiFailure? loadFailure,
    bool clearLoadFailure = false,
    PlanDetail? plan,
    String? pairId,
    bool clearPair = false,
    String? wantedSymbol,
    PlanDraft? draft,
    PlanCheck? checked,
    Set<PlanField>? touched,
    String? accountCapital,
    bool? capitalUnset,
    PlanCalculation? calculation,
    bool clearCalculation = false,
    ApiFailure? calcFailure,
    bool clearCalcFailure = false,
    bool? calculating,
    bool? saving,
    ApiFailure? saveFailure,
    bool clearSaveFailure = false,
  }) => PlanFormState(
    loading: loading ?? this.loading,
    loadFailure: clearLoadFailure ? null : loadFailure ?? this.loadFailure,
    plan: plan ?? this.plan,
    pairId: clearPair ? null : pairId ?? this.pairId,
    wantedSymbol: wantedSymbol ?? this.wantedSymbol,
    draft: draft ?? this.draft,
    checked: checked ?? this.checked,
    touched: touched ?? this.touched,
    accountCapital: accountCapital ?? this.accountCapital,
    capitalUnset: capitalUnset ?? this.capitalUnset,
    calculation: clearCalculation ? null : calculation ?? this.calculation,
    calcFailure: clearCalcFailure ? null : calcFailure ?? this.calcFailure,
    calculating: calculating ?? this.calculating,
    saving: saving ?? this.saving,
    saveFailure: clearSaveFailure ? null : saveFailure ?? this.saveFailure,
  );
}

/// What a save did (UC-16, UC-17, SRS 3.5.3).
sealed class PlanSaveOutcome {
  const PlanSaveOutcome();
}

/// Saved: a DRAFT (MSG14), or ACTIVE / EXECUTED (MSG19).
class PlanSaved extends PlanSaveOutcome {
  const PlanSaved(this.plan);

  final PlanDetail plan;
}

/// MSG51: the MARKET entry moved; ask, then save again with the
/// confirmation. Nothing was saved.
class PlanNeedsConfirmation extends PlanSaveOutcome {
  const PlanNeedsConfirmation(this.deviation);

  final DeviationToConfirm deviation;
}

/// Refused, or the form has errors (then [PlanFormState.touched] is every
/// field). The refusal is [PlanFormState.saveFailure].
class PlanNotSaved extends PlanSaveOutcome {
  const PlanNotSaved();
}

final planFormControllerProvider = NotifierProvider.autoDispose
    .family<PlanFormController, PlanFormState, PlanFormTarget>(
      PlanFormController.new,
    );

/// SCR-17 (SRS 3.5.1): the form, its live risk panel recalculated by the
/// server as the Trader types (`POST /plans/calculate`, BR-23…BR-29), and
/// Save as Draft or Save and Activate. A newer calculation replaces the one
/// on its way; only the last answer is shown.
class PlanFormController extends Notifier<PlanFormState> {
  PlanFormController(this.target);

  final PlanFormTarget target;
  Timer? _typing;
  int _generation = 0;
  (String, PlanInputs)? _sent;

  DateTime get _now => ref.read(clockProvider)();

  @override
  PlanFormState build() {
    ref.onDispose(() => _typing?.cancel());
    final planId = target.planId;
    if (planId != null) {
      ref.loadAfterBuild(() => _loadPlan(planId));
      const draft = PlanDraft();
      return PlanFormState(
        draft: draft,
        checked: check(draft, _now),
        loading: true,
      );
    }
    final market = target.market ?? Market.spot;
    final draft = PlanDraft(
      market: market,
      leverage: market == Market.futures ? '1' : '',
    );
    ref.loadAfterBuild(_loadProfile);
    return PlanFormState(
      draft: draft,
      checked: check(draft, _now),
      wantedSymbol: target.symbol,
    );
  }

  PlanFormApi get _api => ref.read(planFormApiProvider);

  Future<void> _loadPlan(String id) async {
    state = state.copyWith(loading: true, clearLoadFailure: true);
    try {
      final plan = await ref.read(planDetailApiProvider).plan(id);
      if (!ref.mounted) return;
      final draft = PlanDraft.ofPlan(plan);
      state = state.copyWith(
        loading: false,
        plan: plan,
        pairId: plan.pairId,
        draft: draft,
        checked: check(draft, _now),
        accountCapital: plan.capital,
      );
      if (plan.editable) {
        _schedule();
        unawaited(_loadProfile());
      }
    } on ApiFailure catch (failure) {
      if (ref.mounted) {
        state = state.copyWith(loading: false, loadFailure: failure);
      }
    }
  }

  /// The default capital every plan is sized on (D-121) and, for a new
  /// plan, the timeframe of the trading style (D-112). Unread, the server
  /// still decides both.
  Future<void> _loadProfile() async {
    try {
      final profile = await ref.read(profileApiProvider).profile();
      if (!ref.mounted) return;
      final capital = profile.defaultCapital;
      state = state.copyWith(
        accountCapital: capital,
        capitalUnset: capital == null,
        draft:
            state.editing || state.touched.contains(PlanField.analysisTimeframe)
            ? null
            : state.draft.copyWith(
                analysisTimeframe: timeframeOfStyle(profile.tradingStyle?.wire),
              ),
      );
      _recheck();
    } on ApiFailure {
      // The calculation names a missing capital itself (MSG01 on capital).
    }
  }

  /// Back from Profile & Settings: the default capital and style may have
  /// changed, so they are read again and the panel recalculated.
  void refreshProfile() {
    _sent = null;
    unawaited(_loadProfile());
  }

  void retryLoad() {
    final id = target.planId;
    if (id != null) unawaited(_loadPlan(id));
  }

  /// The pair list of [market] arrived: a new plan without a pair takes
  /// the wanted coin, else the first pair of the list.
  void pairsArrived(Market market, List<MarketPair> pairs) {
    if (state.editing || state.pairId != null) return;
    if (market != state.draft.market || pairs.isEmpty) return;
    final wanted = state.wantedSymbol;
    final pair =
        pairs.where((p) => p.symbol == wanted).firstOrNull ??
        pairs.where((p) => p.baseAsset == _baseOf(wanted, pairs)).firstOrNull ??
        pairs.first;
    state = state.copyWith(pairId: pair.pairId);
    _schedule();
  }

  static String? _baseOf(String? symbol, List<MarketPair> pairs) {
    if (symbol == null) return null;
    for (final quote in {for (final p in pairs) p.quoteAsset}) {
      if (symbol.endsWith(quote)) {
        return symbol.substring(0, symbol.length - quote.length);
      }
    }
    return null;
  }

  void choosePair(MarketPair pair) {
    if (state.editing || pair.pairId == state.pairId) return;
    state = state.copyWith(
      pairId: pair.pairId,
      wantedSymbol: pair.symbol,
      clearSaveFailure: true,
    );
    _schedule();
  }

  /// A new plan's market: the same coin on the other market when listed
  /// there, else its first pair; Spot is long only, Futures starts at 1x.
  void chooseMarket(Market market, {String? symbol}) {
    final draft = state.draft;
    if (state.editing || market == draft.market) return;
    state = state.copyWith(
      clearPair: true,
      wantedSymbol: symbol ?? state.wantedSymbol,
      clearCalculation: true,
      clearCalcFailure: true,
    );
    change(
      market == Market.spot
          ? draft.copyWith(
              market: market,
              direction: PlanDirection.long,
              leverage: '',
            )
          : draft.copyWith(
              market: market,
              leverage: draft.leverage.isEmpty ? '1' : draft.leverage,
            ),
      PlanField.direction,
    );
  }

  /// The Trader changed the form; [field] shows its client error from now.
  void change(PlanDraft draft, [PlanField? field]) {
    state = state.copyWith(
      draft: draft,
      checked: check(draft, _now),
      touched: field == null ? null : {...state.touched, field},
      clearSaveFailure: true,
    );
    _schedule();
  }

  void _recheck() {
    state = state.copyWith(checked: check(state.draft, _now));
    _schedule();
  }

  /// Valid inputs are calculated once typing pauses; equal inputs are not
  /// sent twice. With client errors nothing is sent and the last panel
  /// stays, marked stale by the screen.
  void _schedule() {
    _typing?.cancel();
    final pairId = state.pairId;
    final checked = state.checked;
    if (state.notEditable ||
        pairId == null ||
        checked is! PlanChecked ||
        _sent == (pairId, checked.inputs)) {
      if (state.calculating) state = state.copyWith(calculating: false);
      return;
    }
    state = state.copyWith(calculating: true);
    _typing = Timer(
      planCalculationDelay,
      () => unawaited(_calculate(pairId, checked.inputs)),
    );
  }

  Future<void> _calculate(String pairId, PlanInputs inputs) async {
    final generation = ++_generation;
    _sent = (pairId, inputs);
    try {
      final result = await _api.calculate(pairId, inputs);
      if (!ref.mounted || generation != _generation) return;
      state = state.copyWith(
        calculation: result,
        clearCalcFailure: true,
        calculating: false,
      );
    } on ApiFailure catch (failure) {
      if (!ref.mounted || generation != _generation) return;
      // A failed calculation may be asked again with the same inputs.
      _sent = null;
      state = state.copyWith(calcFailure: failure, calculating: false);
    }
  }

  void retryCalculation() {
    _sent = null;
    _schedule();
  }

  /// Save as Draft, or Save and Activate ([activate]); [confirmDeviation]
  /// repeats it after the Trader accepted MSG51. A refused activation saves
  /// nothing (MSG18, MSG27, MSG51, MSG52, MSG58, the demo balance).
  Future<PlanSaveOutcome> save({
    bool activate = false,
    bool confirmDeviation = false,
  }) async {
    final pairId = state.pairId;
    final checked = state.checked;
    if (state.saving || state.notEditable) return const PlanNotSaved();
    if (pairId == null || checked is! PlanChecked) {
      state = state.copyWith(touched: PlanField.values.toSet());
      return const PlanNotSaved();
    }
    state = state.copyWith(saving: true, clearSaveFailure: true);
    final plan = state.plan;
    try {
      final saved = plan == null
          ? await _api.create(
              pairId,
              checked.inputs,
              activate: activate,
              confirmDeviation: confirmDeviation,
            )
          : await _api.update(
              plan.id,
              checked.inputs,
              activate: activate,
              confirmDeviation: confirmDeviation,
            );
      if (!ref.mounted) return PlanSaved(saved);
      state = state.copyWith(saving: false);
      refreshPlanLists(ref);
      if (plan != null) ref.invalidate(planDetailControllerProvider(plan.id));
      return PlanSaved(saved);
    } on ApiFailure catch (failure) {
      if (!ref.mounted) return const PlanNotSaved();
      if (entryDeviationOf(failure) case final DeviationToConfirm deviation
          when !confirmDeviation) {
        state = state.copyWith(saving: false);
        return PlanNeedsConfirmation(deviation);
      }
      state = state.copyWith(saving: false, saveFailure: failure);
      if (plan != null &&
          failure is ProblemFailure &&
          _stale.contains(failure.code)) {
        ref.invalidate(planDetailControllerProvider(plan.id));
        unawaited(_loadPlan(plan.id));
      }
      return const PlanNotSaved();
    }
  }
}
