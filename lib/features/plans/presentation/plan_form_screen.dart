import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/cp_tokens.dart';
import '../../../core/errors/api_failure.dart';
import '../../../core/errors/message_text.dart';
import '../../../core/format/decimal_format.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/cp_colors.dart';
import '../../../core/widgets/pair_label.dart';
import '../../market/data/market_repository.dart';
import '../../market/domain/market.dart';
import '../../market/presentation/market_status_banner.dart';
import '../application/plan_form_controller.dart';
import '../domain/plan.dart';
import '../domain/plan_form.dart';
import 'plan_widgets.dart';

String _expiryText(DateTime at) =>
    DateFormat('d MMM yyyy HH:mm').format(at.toLocal());

/// A plan field error in words; MSG16 fills its rule itself (M-11).
String planFieldErrorText(
  AppLocalizations l,
  PlanFieldError error,
  String label,
  PlanDirection direction,
) {
  final long = direction == PlanDirection.long;
  final name = long ? l.planFormDirectionLong : l.planFormDirectionShort;
  return switch (error) {
    PlanFieldError.required => l.msg01(label),
    PlanFieldError.number => l.planFormErrNumber(label),
    PlanFieldError.positive => l.planFormErrPositive(label),
    PlanFieldError.range => l.msg15(label, '0.1', '10'),
    PlanFieldError.leverage => l.planFormErrLeverage(label),
    PlanFieldError.leverageMax => l.planFormErrLeverageMax,
    PlanFieldError.order => l.msg16(
      name,
      long ? l.planFormRuleLong : l.planFormRuleShort,
    ),
    PlanFieldError.levels => l.msg16(
      name,
      long ? l.planFormRuleLevelsLong : l.planFormRuleLevelsShort,
    ),
    PlanFieldError.future => l.planFormErrFuture,
    PlanFieldError.tooLong => l.planFormErrTooLong(label, '$planNoteMax'),
    PlanFieldError.deviation => l.planFormErrDeviation(
      label,
      entryDeviationMaxR,
    ),
    PlanFieldError.invalidationSide => l.msg16(
      name,
      l.planFormRuleInvalidation,
    ),
    PlanFieldError.stopReached => l.msg16(
      name,
      long ? l.planFormRuleStopLong : l.planFormRuleStopShort,
    ),
  };
}

/// MSG52 in words; a take profit already reached says so plainly.
String deviationRefusedText(AppLocalizations l, DeviationRefused deviation) =>
    deviation.takeProfitReached
    ? l.planFormDeviationPastTarget
    : l.msg52(
        formatTrimmed(deviation.deviationR),
        formatTrimmed(deviation.maxDeviationR),
      );

bool _featureRefused(ApiFailure? failure) =>
    failure is ProblemFailure && failure.code == 'PLAN_FEATURE_NOT_INCLUDED';

/// SCR-17 Create or Edit Trading Plan (SRS 3.5.1; UC-16, UC-17): a new plan
/// on a pair of the market lists, or a DRAFT (BR-32), its pair fixed. The
/// risk panel is recalculated by the server as the Trader types (BR-23…
/// BR-27), the warnings show with their severity (MSG17), then Save as
/// Draft (MSG14) or Save and Activate (MSG19; refused with MSG18, MSG27,
/// MSG52, MSG58 or the demo balance, nothing saved; MSG51 asks first). The
/// capital is the profile's default, read only (D-121). Plan validity
/// (D-111, D-112): a STOP entry, an invalidation price for a waiting LIMIT
/// or STOP, the plan's own deviation limit and the analysis timeframe. A
/// plan is an intention: planning words, no order words.
class PlanFormScreen extends ConsumerStatefulWidget {
  const PlanFormScreen({required this.target, super.key});

  final PlanFormTarget target;

  @override
  ConsumerState<PlanFormScreen> createState() => _PlanFormScreenState();
}

class _PlanFormScreenState extends ConsumerState<PlanFormScreen> {
  final _texts = <PlanField, TextEditingController>{
    for (final field in const [
      PlanField.entryPrice,
      PlanField.stopLoss,
      PlanField.takeProfit,
      PlanField.riskPercent,
      PlanField.leverage,
      PlanField.invalidationPrice,
      PlanField.maxEntryDeviationR,
      PlanField.note,
    ])
      field: TextEditingController(),
  };

  PlanFormController get _form =>
      ref.read(planFormControllerProvider(widget.target).notifier);

  PlanFormState get _state =>
      ref.read(planFormControllerProvider(widget.target));

  @override
  void initState() {
    super.initState();
    _sync(_state.draft);
    // The DRAFT arrives after the first frame: its values fill the fields.
    ref.listenManual(
      planFormControllerProvider(widget.target).select((s) => s.plan?.id),
      (_, _) => _sync(_state.draft),
    );
  }

  @override
  void dispose() {
    for (final text in _texts.values) {
      text.dispose();
    }
    super.dispose();
  }

  /// Puts the form's values in the fields the Trader did not type in (a
  /// loaded DRAFT, a market switch).
  void _sync(PlanDraft draft) {
    void put(PlanField field, String value) {
      final text = _texts[field]!;
      if (text.text != value) text.text = value;
    }

    put(PlanField.entryPrice, draft.entryPrice);
    put(PlanField.stopLoss, draft.stopLoss);
    put(PlanField.takeProfit, draft.takeProfit);
    put(PlanField.riskPercent, draft.riskPercent);
    put(PlanField.leverage, draft.leverage);
    put(PlanField.invalidationPrice, draft.invalidationPrice);
    put(PlanField.maxEntryDeviationR, draft.maxEntryDeviationR);
    put(PlanField.note, draft.note);
  }

  void _typed(PlanField field, String value) {
    final draft = _state.draft;
    _form.change(switch (field) {
      PlanField.entryPrice => draft.copyWith(entryPrice: value),
      PlanField.stopLoss => draft.copyWith(stopLoss: value),
      PlanField.takeProfit => draft.copyWith(takeProfit: value),
      PlanField.riskPercent => draft.copyWith(riskPercent: value),
      PlanField.leverage => draft.copyWith(leverage: value),
      PlanField.invalidationPrice => draft.copyWith(invalidationPrice: value),
      PlanField.maxEntryDeviationR => draft.copyWith(maxEntryDeviationR: value),
      PlanField.note => draft.copyWith(note: value),
      _ => draft,
    }, field);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(planFormControllerProvider(widget.target));
    final plan = state.plan;
    final market = state.draft.market;
    final pairs = ref.watch(
      marketRepositoryProvider(market).select((s) => s.pairs),
    );
    final pair = plan != null
        ? pairOf(ref, plan.market, plan.pairId)
        : pairs?.where((p) => p.pairId == state.pairId).firstOrNull;
    if (!state.editing &&
        state.pairId == null &&
        pairs != null &&
        pairs.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _form.pairsArrived(market, pairs);
      });
    }

    final title = plan == null
        ? l.planFormCreateTitle
        : l.planFormEditTitle(
            pair == null ? '--' : '${pair.baseAsset}/${pair.quoteAsset}',
          );
    final Widget body;
    if (state.loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (state.loadFailure case final failure?) {
      body = _Message(
        text:
            failure is ProblemFailure && failure.problem.messageCode == 'MSG41'
            ? l.msg41
            : failureText(l, failure),
        action: TextButton(
          onPressed: _form.retryLoad,
          child: Text(l.commonRetry),
        ),
      );
    } else if (state.notEditable) {
      body = _Message(
        key: const Key('plan-form-not-editable'),
        text: l.planFormNotEditable(statusName(l, plan!.status)),
        action: TextButton(
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go(planLocation(plan.id)),
          child: Text(l.planFormBackToPlan),
        ),
      );
    } else {
      body = _buildForm(context, l, state, pair, pairs);
    }

    final ready = !state.loading && state.loadFailure == null;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Column(
        children: [
          MarketStatusBanner(
            key: const Key('plan-form-market-status'),
            markets: [market],
          ),
          Expanded(child: body),
        ],
      ),
      bottomNavigationBar: ready && !state.notEditable
          ? _SaveBar(
              saving: state.saving,
              canSave: state.pairId != null,
              blocked: state.blocked,
              onSave: (activate) => unawaited(_submit(activate: activate)),
            )
          : null,
    );
  }

  Widget _buildForm(
    BuildContext context,
    AppLocalizations l,
    PlanFormState state,
    MarketPair? pair,
    List<MarketPair>? pairs,
  ) {
    final cp = context.cp;
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: cp.muted);
    final draft = state.draft;
    final futures = draft.market == Market.futures;
    final priced = draft.entryType.priced;
    final stop = draft.entryType == PlanEntryType.stop;
    final busy = state.saving;
    String? error(PlanField field, String label) =>
        switch (state.errorOf(field)) {
          final e? => planFieldErrorText(l, e, label, draft.direction),
          null => null,
        };

    TextField number(
      PlanField field,
      String key,
      String label, {
      String? errorLabel,
      String? helper,
      bool whole = false,
    }) => TextField(
      key: Key(key),
      controller: _texts[field],
      enabled: !busy,
      keyboardType: TextInputType.numberWithOptions(decimal: !whole),
      onChanged: (value) => _typed(field, value),
      decoration: InputDecoration(
        labelText: label,
        helperText: helper,
        helperMaxLines: 4,
        errorText: error(field, errorLabel ?? label),
        errorMaxLines: 4,
      ),
    );

    final calculation = state.calculation;
    final saveFailure = state.saveFailure;
    final featureRefused =
        _featureRefused(state.calcFailure) || _featureRefused(saveFailure);
    final deviation = saveFailure == null
        ? null
        : entryDeviationOf(saveFailure);
    final saveFields = saveFailure is ProblemFailure
        ? saveFailure.problem.fieldErrors
        : const <String, String>{};
    final capital = calculation?.capital ?? state.accountCapital;
    final capitalMissing =
        state.serverFields.containsKey('capital') ||
        (state.capitalUnset && calculation == null);

    return ListView(
      key: const Key('plan-form'),
      padding: const EdgeInsets.fromLTRB(CpSpace.page, 8, CpSpace.page, 24),
      children: [
        _Section(l.planFormSectionPair),
        if (state.editing)
          FactRow(
            l.planFormPair,
            pair == null
                ? const Text('--')
                : PairLabel(base: pair.baseAsset, quote: pair.quoteAsset),
          )
        else
          _PairField(
            pair: pair,
            pairs: pairs,
            enabled: !busy,
            onChoose: _form.choosePair,
          ),
        const SizedBox(height: 12),
        if (state.editing)
          FactRow(l.planFormMarket, Text(marketName(l, draft.market)))
        else
          _Labelled(
            label: l.planFormMarket,
            child: SegmentedButton<Market>(
              key: const Key('plan-form-market'),
              segments: [
                for (final market in Market.values)
                  ButtonSegment(
                    value: market,
                    label: Text(marketName(l, market)),
                  ),
              ],
              selected: {draft.market},
              showSelectedIcon: false,
              onSelectionChanged: busy
                  ? null
                  : (chosen) {
                      _form.chooseMarket(chosen.first, symbol: pair?.symbol);
                      _sync(_state.draft);
                    },
            ),
          ),
        if (featureRefused) ...[
          const SizedBox(height: 12),
          _Banner(
            key: const Key('plan-form-msg29'),
            text: failureText(
              l,
              _featureRefused(saveFailure) ? saveFailure! : state.calcFailure!,
            ),
            action: TextButton(
              onPressed: () => unawaited(context.push<void>('/subscription')),
              child: Text(l.upgradeViewPlans),
            ),
          ),
        ],
        const SizedBox(height: 12),
        _Labelled(
          label: l.planFormDirection,
          child: futures
              ? SegmentedButton<PlanDirection>(
                  key: const Key('plan-form-direction'),
                  segments: [
                    ButtonSegment(
                      value: PlanDirection.long,
                      label: Text(l.planLong),
                    ),
                    ButtonSegment(
                      value: PlanDirection.short,
                      label: Text(l.planShort),
                    ),
                  ],
                  selected: {draft.direction},
                  showSelectedIcon: false,
                  onSelectionChanged: busy
                      ? null
                      : (chosen) => _form.change(
                          _state.draft.copyWith(direction: chosen.first),
                          PlanField.direction,
                        ),
                )
              : Text.rich(
                  key: const Key('plan-form-spot-long'),
                  TextSpan(
                    children: [
                      TextSpan(
                        text: l.planLong,
                        style: text.bodyMedium?.copyWith(
                          color: cp.positive,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextSpan(
                        text: '  ·  ${l.planFormSpotLongOnly}',
                        style: muted,
                      ),
                    ],
                  ),
                ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String?>(
          key: const Key('plan-form-timeframe'),
          initialValue: draft.analysisTimeframe,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: l.planFormTimeframe,
            helperText: l.planFormTimeframeHint,
            helperMaxLines: 3,
            errorText: error(PlanField.analysisTimeframe, l.planFormTimeframe),
          ),
          items: [
            if (draft.analysisTimeframe == null)
              DropdownMenuItem(child: Text(l.planFormTimeframeStyle)),
            for (final timeframe in planTimeframes)
              DropdownMenuItem(value: timeframe, child: Text(timeframe)),
          ],
          onChanged: busy
              ? null
              : (timeframe) => _form.change(
                  _state.draft.copyWith(analysisTimeframe: timeframe),
                  PlanField.analysisTimeframe,
                ),
        ),

        _Section(l.planFormSectionEntry),
        _Labelled(
          label: l.planEntryType,
          child: SegmentedButton<PlanEntryType>(
            key: const Key('plan-form-entry-type'),
            segments: [
              ButtonSegment(
                value: PlanEntryType.limit,
                label: Text(l.planFormEntryLimit),
              ),
              ButtonSegment(
                value: PlanEntryType.market,
                label: Text(l.planFormEntryMarket),
              ),
              ButtonSegment(
                value: PlanEntryType.stop,
                label: Text(l.planFormEntryStop),
              ),
            ],
            selected: {draft.entryType},
            showSelectedIcon: false,
            onSelectionChanged: busy
                ? null
                : (chosen) => _form.change(
                    _state.draft.copyWith(entryType: chosen.first),
                    PlanField.entryPrice,
                  ),
          ),
        ),
        if (stop)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(l.planFormStopHint, style: muted),
          ),
        const SizedBox(height: 12),
        if (priced)
          number(
            PlanField.entryPrice,
            'plan-form-entry',
            stop ? l.planFormStopPrice : l.planFormEntryPrice,
          )
        else
          _MarketEntry(pair: pair, calculation: calculation),

        _Section(l.planFormSectionExits),
        number(PlanField.stopLoss, 'plan-form-stop-loss', l.planGridStop),
        const SizedBox(height: 12),
        number(PlanField.takeProfit, 'plan-form-take-profit', l.planGridTake),

        _Section(l.planFormSectionValidity),
        if (priced)
          number(
            PlanField.invalidationPrice,
            'plan-form-invalidation',
            l.planFormInvalidation,
            errorLabel: l.planFormInvalidationName,
            helper: l.planFormInvalidationHint,
          )
        else
          FactRow(
            l.planFormInvalidationName,
            Text(l.planFormInvalidationMarket, style: muted),
          ),
        const SizedBox(height: 12),
        number(
          PlanField.maxEntryDeviationR,
          'plan-form-deviation',
          l.planFormDeviation,
          errorLabel: l.planFormDeviationName,
          helper: l.planFormDeviationHint,
        ),

        _Section(l.planFormSectionSizing),
        _Capital(
          capital: capital,
          missing: capitalMissing,
          onProfile: () async {
            await context.push('/profile');
            _form.refreshProfile();
          },
        ),
        const SizedBox(height: 12),
        number(
          PlanField.riskPercent,
          'plan-form-risk',
          l.planFormRisk,
          errorLabel: l.planRiskPercent,
          helper: l.planFormRiskHint,
        ),
        if (futures) ...[
          const SizedBox(height: 12),
          number(
            PlanField.leverage,
            'plan-form-leverage',
            l.planLeverage,
            helper: l.planFormLeverageHint,
            whole: true,
          ),
          const SizedBox(height: 4),
          FactRow(l.planFormMargin, Text(l.planFormIsolated)),
          Text(l.planFormIsolatedHint, style: muted),
        ],

        _Section(l.planFormSectionExpiry),
        _ExpiryField(
          at: draft.expiresAt,
          error: error(PlanField.expiresAt, l.planFormExpiry),
          enabled: !busy,
          onChanged: (at) => _form.change(
            at == null
                ? _state.draft.copyWith(clearExpiry: true)
                : _state.draft.copyWith(expiresAt: at),
            PlanField.expiresAt,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('plan-form-note'),
          controller: _texts[PlanField.note],
          enabled: !busy,
          minLines: 3,
          maxLines: 6,
          maxLength: planNoteMax,
          maxLengthEnforcement: MaxLengthEnforcement.none,
          onChanged: (value) => _typed(PlanField.note, value),
          decoration: InputDecoration(
            labelText: l.planNote,
            helperText: l.planFormNoteHint,
            errorText: error(PlanField.note, l.planNote),
            alignLabelWithHint: true,
          ),
        ),

        const SizedBox(height: 20),
        _RiskPanel(state: state, pair: pair, onRetry: _form.retryCalculation),
        const SizedBox(height: 12),
        _Warnings(state: state),
        if (saveFailure != null &&
            !featureRefused &&
            deviation is! DeviationToConfirm &&
            saveFields.isEmpty) ...[
          const SizedBox(height: 12),
          _Banner(
            key: const Key('plan-form-save-error'),
            danger: true,
            text: deviation is DeviationRefused
                ? deviationRefusedText(l, deviation)
                : failureText(l, saveFailure),
            detail:
                saveFailure is ProblemFailure &&
                    saveFailure.code == 'TRADING_BLOCKING_WARNING'
                ? l.planFormBlockedHint
                : null,
            action:
                saveFailure is ProblemFailure &&
                    saveFailure.code == 'PLAN_LIMIT_REACHED'
                ? TextButton(
                    onPressed: () =>
                        unawaited(context.push<void>('/subscription')),
                    child: Text(l.upgradeViewPlans),
                  )
                : null,
          ),
        ],
        if (futures)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(l.planFormFuturesMarginNote, style: muted),
          ),
        if (state.blocked)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              l.msg18,
              key: const Key('plan-form-blocked'),
              style: text.bodySmall?.copyWith(color: cp.negative),
            ),
          ),
      ],
    );
  }

  Future<void> _submit({required bool activate}) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    FocusScope.of(context).unfocus();
    final editing = _state.editing;
    var outcome = await _form.save(activate: activate);
    if (outcome case PlanNeedsConfirmation(:final deviation)) {
      if (!mounted) return;
      final yes = await showDialog<bool>(
        context: context,
        builder: (context) => _DeviationDialog(deviation: deviation),
      );
      if (yes != true || !mounted) return;
      outcome = await _form.save(activate: true, confirmDeviation: true);
    }
    if (outcome case PlanSaved(:final plan)) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(plan.status == PlanStatus.draft ? l.msg14 : l.msg19),
        ),
      );
      if (!mounted) return;
      if (editing && context.canPop()) {
        context.pop();
      } else {
        context.pushReplacement(planLocation(plan.id));
      }
    }
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 10),
    child: Semantics(
      header: true,
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: context.cp.muted,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
        ),
      ),
    ),
  );
}

class _Labelled extends StatelessWidget {
  const _Labelled({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: context.cp.muted),
      ),
      const SizedBox(height: 6),
      SizedBox(width: double.infinity, child: child),
    ],
  );
}

class _Message extends StatelessWidget {
  const _Message({required this.text, required this.action, super.key});

  final String text;
  final Widget action;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(text, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          action,
        ],
      ),
    ),
  );
}

class _Banner extends StatelessWidget {
  const _Banner({
    required this.text,
    this.detail,
    this.action,
    this.danger = false,
    super.key,
  });

  final String text;
  final String? detail;
  final Widget? action;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final cp = context.cp;
    final tone = danger ? cp.negative : cp.primary;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.08),
        border: Border.all(color: tone.withValues(alpha: 0.4)),
        borderRadius: BorderRadius.circular(CpRadius.input),
      ),
      child: Semantics(
        liveRegion: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(text),
            if (detail case final detail?)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  detail,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: cp.muted),
                ),
              ),
            ?action,
            if (action == null) const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }
}

/// A new plan's pair: the market's list, searchable, in a sheet (FEQ-01:
/// the pair is chosen by id from the list).
class _PairField extends StatelessWidget {
  const _PairField({
    required this.pair,
    required this.pairs,
    required this.enabled,
    required this.onChoose,
  });

  final MarketPair? pair;
  final List<MarketPair>? pairs;
  final bool enabled;
  final void Function(MarketPair pair) onChoose;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final list = pairs;
    if (list != null && list.isEmpty) {
      return Text(
        l.planFormNoPairs,
        key: const Key('plan-form-no-pairs'),
        style: TextStyle(color: context.cp.negative),
      );
    }
    final chosen = pair;
    return InkWell(
      key: const Key('plan-form-pair'),
      onTap: !enabled || list == null ? null : () => _open(context, list),
      borderRadius: BorderRadius.circular(CpRadius.chip),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: l.planFormPair,
          suffixIcon: const Icon(Icons.expand_more),
        ),
        child: chosen == null
            ? Text(list == null ? l.commonLoading : l.planFormChoosePair)
            : PairLabel(base: chosen.baseAsset, quote: chosen.quoteAsset),
      ),
    );
  }

  Future<void> _open(BuildContext context, List<MarketPair> list) async {
    final chosen = await showModalBottomSheet<MarketPair>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _PairSheet(pairs: list),
    );
    if (chosen != null) onChoose(chosen);
  }
}

class _PairSheet extends StatefulWidget {
  const _PairSheet({required this.pairs});

  final List<MarketPair> pairs;

  @override
  State<_PairSheet> createState() => _PairSheetState();
}

class _PairSheetState extends State<_PairSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final shown = [
      for (final pair in widget.pairs)
        if (pair.matches(_query)) pair,
    ];
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.7,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              CpSpace.page,
              0,
              CpSpace.page,
              8,
            ),
            child: TextField(
              key: const Key('plan-form-pair-search'),
              autofocus: false,
              decoration: InputDecoration(
                labelText: l.planFormSearchPair,
                prefixIcon: const Icon(Icons.search),
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                for (final pair in shown)
                  ListTile(
                    key: Key('plan-form-pair-${pair.symbol}'),
                    minTileHeight: 48,
                    title: PairLabel(
                      base: pair.baseAsset,
                      quote: pair.quoteAsset,
                    ),
                    subtitle: Text(pair.baseAssetName),
                    onTap: () => Navigator.pop(context, pair),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A MARKET entry: the current last price, read only, then the expected
/// fill of the calculation (slippage included).
class _MarketEntry extends ConsumerWidget {
  const _MarketEntry({required this.pair, required this.calculation});

  final MarketPair? pair;
  final PlanCalculation? calculation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    final muted = Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(color: cp.muted);
    final chosen = pair;
    final live = chosen == null
        ? null
        : ref.watch(
            marketRepositoryProvider(
              chosen.market,
            ).select((s) => s.tickers[chosen.symbol]?.displayPrice),
          );
    final result = calculation;
    final expected = result == null
        ? null
        : shownExpectedFill(result.entryPrice, result.expectedFillPrice);
    return Column(
      key: const Key('plan-form-market-entry'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FactRow(
          l.planFormMarketPrice,
          Text(priceText(chosen, result?.entryPrice ?? live)),
        ),
        Text(l.planFormMarketNote, style: muted),
        if (expected != null) ...[
          const SizedBox(height: 6),
          FactRow(l.planFormExpectedFill, Text(priceText(chosen, expected))),
          Text(l.planFormExpectedFillNote, style: muted),
        ],
      ],
    );
  }
}

class _Capital extends StatelessWidget {
  const _Capital({
    required this.capital,
    required this.missing,
    required this.onProfile,
  });

  final String? capital;
  final bool missing;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    final small = Theme.of(context).textTheme.bodySmall;
    return Column(
      key: const Key('plan-form-capital'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FactRow(
          l.planFormCapital,
          Text(
            missing || capital == null
                ? '--'
                : l.planFormCapitalValue(formatDecimal(capital, 2)),
          ),
        ),
        Text(
          missing ? l.planFormCapitalMissing : l.planFormCapitalHint,
          style: small?.copyWith(color: missing ? cp.negative : cp.muted),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            key: const Key('plan-form-profile'),
            onPressed: onProfile,
            child: Text(
              missing ? l.planFormCapitalSet : l.planFormCapitalChange,
            ),
          ),
        ),
      ],
    );
  }
}

class _ExpiryField extends StatelessWidget {
  const _ExpiryField({
    required this.at,
    required this.error,
    required this.enabled,
    required this.onChanged,
  });

  final DateTime? at;
  final String? error;
  final bool enabled;
  final ValueChanged<DateTime?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final value = at;
    return InkWell(
      key: const Key('plan-form-expiry'),
      onTap: enabled ? () => unawaited(_pick(context)) : null,
      borderRadius: BorderRadius.circular(CpRadius.chip),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: l.planFormExpiry,
          helperText: l.planFormExpiryHint,
          helperMaxLines: 2,
          errorText: error,
          suffixIcon: value == null
              ? const Icon(Icons.event_outlined)
              : IconButton(
                  key: const Key('plan-form-expiry-clear'),
                  tooltip: l.planFormExpiryClear,
                  icon: const Icon(Icons.close),
                  onPressed: enabled ? () => onChanged(null) : null,
                ),
        ),
        child: Text(value == null ? l.planFormExpiryNone : _expiryText(value)),
      ),
    );
  }

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final start = (at ?? now.add(const Duration(days: 7))).toLocal();
    final day = await showDatePicker(
      context: context,
      initialDate: start.isBefore(now) ? now : start,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 366)),
    );
    if (day == null || !context.mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(start),
    );
    if (time == null) return;
    onChanged(
      DateTime(day.year, day.month, day.day, time.hour, time.minute).toUtc(),
    );
  }
}

/// The live risk panel (BR-23…BR-27): the last good calculation stays on
/// screen, dimmed while the next one loads; MSG42 under it.
class _RiskPanel extends StatelessWidget {
  const _RiskPanel({
    required this.state,
    required this.pair,
    required this.onRetry,
  });

  final PlanFormState state;
  final MarketPair? pair;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: cp.muted);
    final result = state.calculation;
    final failure = state.calcFailure;
    final fields = state.serverFields;
    final panelProblem = fields.containsKey('quantity')
        ? l.planFormRiskQuantity
        : fields.containsKey('notional')
        ? l.planFormRiskNotional
        : null;
    final calcFailed =
        failure != null &&
        !_featureRefused(failure) &&
        (failure is! ProblemFailure || failure.problem.fieldErrors.isEmpty);
    final stale = result != null && state.checked is PlanRefused;
    final updating = state.calculating && result != null;

    return Container(
      key: const Key('plan-form-risk-panel'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: cp.border),
        borderRadius: BorderRadius.circular(CpRadius.group),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l.planFormRiskTitle,
                    style: text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              if (updating)
                Text(
                  l.planFormRiskUpdating,
                  key: const Key('plan-form-updating'),
                  style: muted,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Semantics(
            liveRegion: true,
            child: switch (result) {
              final result? => Opacity(
                opacity: updating ? 0.6 : 1,
                child: _Figures(
                  result: result,
                  pair: pair,
                  futures: state.draft.market == Market.futures,
                ),
              ),
              null when state.calculating => Container(
                key: const Key('plan-form-risk-loading'),
                height: 96,
                decoration: BoxDecoration(
                  color: cp.raised,
                  borderRadius: BorderRadius.circular(CpRadius.chip),
                ),
              ),
              null when !calcFailed => Text(
                l.planFormRiskIdle,
                key: const Key('plan-form-risk-idle'),
                style: muted,
              ),
              null => const SizedBox.shrink(),
            },
          ),
          if (panelProblem != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                panelProblem,
                key: const Key('plan-form-risk-problem'),
                style: text.bodySmall?.copyWith(color: cp.negative),
              ),
            ),
          if (stale)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                l.planFormRiskStale,
                key: const Key('plan-form-risk-stale'),
                style: muted,
              ),
            ),
          if (calcFailed)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  Text(
                    failure is ProblemFailure &&
                            failure.code == 'MARKET_PRICE_UNAVAILABLE'
                        ? l.planFormPriceUnavailable
                        : failureText(l, failure),
                    key: const Key('plan-form-risk-failure'),
                    style: text.bodySmall?.copyWith(color: cp.negative),
                  ),
                  TextButton(
                    key: const Key('plan-form-risk-retry'),
                    onPressed: onRetry,
                    child: Text(l.commonRetry),
                  ),
                ],
              ),
            ),
          const PlanDisclaimer(key: Key('plan-form-disclaimer')),
        ],
      ),
    );
  }
}

class _Figures extends StatelessWidget {
  const _Figures({
    required this.result,
    required this.pair,
    required this.futures,
  });

  final PlanCalculation result;
  final MarketPair? pair;
  final bool futures;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: cp.muted);
    final s = result.snapshot;
    final rr = s.riskRewardRatio;
    final loss = s.lossAtStopLoss ?? s.riskAmount;
    String amount(String? value) => formatDecimal(value, 2);
    final share = s.feeShareOfRisk == null
        ? null
        : Decimal.tryParse(s.feeShareOfRisk!)?.shift(2).toString();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.planSummaryRr, style: muted),
                  Text(
                    rr == null ? '--' : '1 : ${formatDecimal(rr, 2)}',
                    key: const Key('plan-form-rr'),
                    style: text.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            if (loss != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(l.planLossAtSl, style: muted),
                  Text(
                    '${formatSignedDecimal(loss.trim().startsWith('-') ? loss : '-$loss')} USDT',
                    key: const Key('plan-form-loss'),
                    style: text.titleMedium?.copyWith(
                      color: cp.negative,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
          ],
        ),
        const SizedBox(height: 8),
        FactRow(
          l.planQuantity,
          Text(
            s.positionQuantity == null
                ? '--'
                : '${formatDecimal(s.positionQuantity, decimalPlaces(pair?.stepSize))}'
                      '${pair == null ? '' : ' ${pair!.baseAsset}'}',
            key: const Key('plan-form-quantity'),
          ),
        ),
        FactRow(l.planFormNotional, Text(amount(s.notionalValue))),
        FactRow(l.planRiskAmount, Text(amount(s.riskAmount))),
        FactRow(l.planRewardAmount, Text(amount(s.rewardAmount))),
        if (s.netRiskReward != null)
          FactRow(l.planNetRiskReward, Text(formatDecimal(s.netRiskReward, 2))),
        if (futures) ...[
          FactRow(l.planGridMargin, Text(amount(s.initialMargin))),
          FactRow(
            l.planLiquidation,
            Text(priceText(pair, s.estimatedLiquidationPrice)),
          ),
          if (s.maintenanceMarginRateUsed case final rate?)
            FactRow(
              l.planFormMaintenance,
              Text(
                '${formatTrimmed(Decimal.parse(rate).shift(2).toString())}%',
              ),
            ),
        ],
        ExpansionTile(
          key: const Key('plan-form-costs'),
          tilePadding: EdgeInsets.zero,
          title: Text(l.planFormCostsTitle, style: text.bodyMedium),
          children: [
            FactRow(l.planFormEntryFee, Text(amount(s.estimatedEntryFee))),
            FactRow(
              l.planFormSlExitFee,
              Text(amount(s.estimatedStopLossExitFee)),
            ),
            FactRow(
              l.planFormTpExitFee,
              Text(amount(s.estimatedTakeProfitExitFee)),
            ),
            FactRow(l.planFormSlippage, Text(amount(s.estimatedSlippage))),
            FactRow(
              l.planFormFeeShare,
              Text(share == null ? '--' : '${formatDecimal(share, 2)}%'),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(l.planFormCostsNote, style: muted),
            ),
          ],
        ),
      ],
    );
  }
}

/// The warnings with their severity (MSG17); a BLOCKING one says how to
/// lift it.
class _Warnings extends StatelessWidget {
  const _Warnings({required this.state});

  final PlanFormState state;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    final text = Theme.of(context).textTheme;
    final warnings =
        state.calculation?.warnings ?? state.plan?.warnings ?? const [];
    return Column(
      key: const Key('plan-form-warnings'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            l.planFormWarningsTitle,
            style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 4),
        if (warnings.isEmpty)
          Text(
            l.planFormNoWarnings,
            style: text.bodySmall?.copyWith(color: cp.muted),
          )
        else
          for (final warning in warnings) PlanWarningLine(warning: warning),
        if (state.blocked)
          Text(
            l.planFormBlockedHint,
            style: text.bodySmall?.copyWith(color: cp.muted),
          ),
      ],
    );
  }
}

class _SaveBar extends StatelessWidget {
  const _SaveBar({
    required this.saving,
    required this.canSave,
    required this.blocked,
    required this.onSave,
  });

  final bool saving;
  final bool canSave;
  final bool blocked;
  final void Function(bool activate) onSave;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(CpSpace.page, 8, CpSpace.page, 8),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: context.cp.border)),
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                key: const Key('plan-form-save-draft'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: saving || !canSave ? null : () => onSave(false),
                child: Text(l.planFormSaveDraft),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                key: const Key('plan-form-save-activate'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: saving || !canSave || blocked
                    ? null
                    : () => onSave(true),
                child: saving
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l.planFormSaveActivate),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// MSG51: the MARKET entry moved; the recalculated plan, then Activate
/// anyway (sent again with the confirmation) or Cancel (nothing saved).
class _DeviationDialog extends StatelessWidget {
  const _DeviationDialog({required this.deviation});

  final DeviationToConfirm deviation;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final muted = Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(color: context.cp.muted);
    return AlertDialog(
      key: const Key('plan-form-msg51'),
      title: Text(l.planFormDeviationTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.msg51(
                formatTrimmed(deviation.deviationR),
                formatTrimmed(deviation.positionQuantity),
                formatTrimmed(deviation.riskRewardRatio),
              ),
            ),
            const SizedBox(height: 8),
            FactRow(
              l.planFormExpectedFill,
              Text(formatTrimmed(deviation.expectedFillPrice)),
            ),
            if (deviation.netRiskReward case final net?)
              FactRow(l.planNetRiskReward, Text(formatTrimmed(net))),
            FactRow(
              l.planFormDeviationLimit,
              Text(
                l.planFormDeviationValue(
                  formatTrimmed(deviation.maxDeviationR),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(l.planFormDeviationRiskKept, style: muted),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l.commonCancel),
        ),
        FilledButton(
          key: const Key('plan-form-msg51-confirm'),
          onPressed: () => Navigator.pop(context, true),
          child: Text(l.planFormDeviationActivate),
        ),
      ],
    );
  }
}
