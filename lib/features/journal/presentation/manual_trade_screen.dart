import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/cp_tokens.dart';
import '../../../core/errors/api_failure.dart';
import '../../../core/errors/message_text.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/cp_colors.dart';
import '../../market/data/market_repository.dart';
import '../../market/domain/market.dart';
import '../../plans/domain/plan.dart';
import '../application/journal_controllers.dart';
import '../application/manual_trade_controller.dart';
import '../domain/journal.dart';
import '../domain/manual_trade.dart';
import 'journal_view.dart';

String _timeText(DateTime at) =>
    DateFormat('d MMM yyyy HH:mm').format(at.toLocal());

/// SCR-22 Record or Edit a Manual Trade (SRS 3.6.2, UC-24): a trade made
/// outside CryptoPilot, source MANUAL, for the journal and the statistics.
/// With an exit price and time it is CLOSED, its P/L worked out by the
/// server (BR-35); without them it is OPEN. An edit replaces every field
/// and keeps the chart image; only a manual trade is edited (BR-40).
class ManualTradeScreen extends ConsumerStatefulWidget {
  const ManualTradeScreen({this.id, super.key});

  /// The manual trade to edit; null to record a new one.
  final String? id;

  @override
  ConsumerState<ManualTradeScreen> createState() => _ManualTradeScreenState();
}

class _ManualTradeScreenState extends ConsumerState<ManualTradeScreen> {
  final _texts = <ManualField, TextEditingController>{
    for (final field in const [
      ManualField.leverage,
      ManualField.entryPrice,
      ManualField.quantity,
      ManualField.stopLoss,
      ManualField.takeProfit,
      ManualField.exitPrice,
      ManualField.feeAmount,
      ManualField.fundingFeeAmount,
      ManualField.setupDescription,
      ManualField.lessonsLearned,
      ManualField.mistakes,
    ])
      field: TextEditingController(),
  };

  ManualTradeController get _form =>
      ref.read(manualTradeControllerProvider(widget.id).notifier);

  ManualTradeState get _state =>
      ref.read(manualTradeControllerProvider(widget.id));

  @override
  void initState() {
    super.initState();
    // The trade to edit arrives after the first frame: its values fill the
    // fields.
    ref.listenManual(
      manualTradeControllerProvider(
        widget.id,
      ).select((s) => s.detail?.entry.id),
      (before, _) {
        if (before == null) _sync(_state.draft);
      },
    );
  }

  @override
  void dispose() {
    for (final text in _texts.values) {
      text.dispose();
    }
    super.dispose();
  }

  void _sync(ManualDraft draft) {
    void put(ManualField field, String value) {
      final text = _texts[field]!;
      if (text.text != value) text.text = value;
    }

    put(ManualField.leverage, draft.leverage);
    put(ManualField.entryPrice, draft.entryPrice);
    put(ManualField.quantity, draft.quantity);
    put(ManualField.stopLoss, draft.stopLoss);
    put(ManualField.takeProfit, draft.takeProfit);
    put(ManualField.exitPrice, draft.exitPrice);
    put(ManualField.feeAmount, draft.feeAmount);
    put(ManualField.fundingFeeAmount, draft.fundingFeeAmount);
    put(ManualField.setupDescription, draft.setupDescription);
    put(ManualField.lessonsLearned, draft.lessonsLearned);
    put(ManualField.mistakes, draft.mistakes);
  }

  void _typed(ManualField field, String value) {
    final d = _state.draft;
    _form.change(switch (field) {
      ManualField.leverage => d.copyWith(leverage: value),
      ManualField.entryPrice => d.copyWith(entryPrice: value),
      ManualField.quantity => d.copyWith(quantity: value),
      ManualField.stopLoss => d.copyWith(stopLoss: value),
      ManualField.takeProfit => d.copyWith(takeProfit: value),
      ManualField.exitPrice => d.copyWith(exitPrice: value),
      ManualField.feeAmount => d.copyWith(feeAmount: value),
      ManualField.fundingFeeAmount => d.copyWith(fundingFeeAmount: value),
      ManualField.setupDescription => d.copyWith(setupDescription: value),
      ManualField.lessonsLearned => d.copyWith(lessonsLearned: value),
      ManualField.mistakes => d.copyWith(mistakes: value),
      _ => d,
    }, field);
  }

  String _label(AppLocalizations l, ManualField field) => switch (field) {
    ManualField.market => l.journalMarket,
    ManualField.pairId => l.journalPair,
    ManualField.direction => l.manualDirection,
    ManualField.leverage => l.planLeverage,
    ManualField.entryPrice => l.manualEntryPrice,
    ManualField.quantity => l.planQuantity,
    ManualField.entryTime => l.planEntryTime,
    ManualField.stopLoss => l.planGridStop,
    ManualField.takeProfit => l.planGridTake,
    ManualField.exitPrice => l.manualExitPrice,
    ManualField.exitTime => l.planExitTime,
    ManualField.feeAmount => l.planFees,
    ManualField.fundingFeeAmount => l.planFunding,
    ManualField.strategyId => l.journalStrategy,
    ManualField.setupDescription => l.journalSetup,
    ManualField.lessonsLearned => l.journalLessons,
    ManualField.mistakes => l.journalMistakes,
  };

  String? _error(AppLocalizations l, ManualField field) {
    final error = _state.errors[field];
    if (error == null) return null;
    final name = _label(l, field);
    final long = _state.draft.direction == PlanDirection.long;
    return switch (error) {
      ManualError.required => l.msg01(name),
      ManualError.positive => l.manualErrPositive(name),
      ManualError.signed => l.manualErrNumber(name),
      ManualError.leverage => l.manualErrLeverage(name, '$manualLeverageMax'),
      ManualError.future => l.manualErrEntryFuture,
      ManualError.exitOrder => l.manualErrExitOrder,
      ManualError.side => l.msg16(
        long ? l.manualDirectionLong : l.manualDirectionShort,
        long ? l.manualRuleLong : l.manualRuleShort,
      ),
      ManualError.spotShort => l.msg16(
        l.manualDirectionShort,
        l.manualRuleSpotLong,
      ),
      ManualError.unknown => l.manualErrUnknown,
      ManualError.range => l.manualErrRange(name),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(manualTradeControllerProvider(widget.id));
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
    } else if (state.notManual) {
      body = _Message(
        key: const Key('manual-not-manual'),
        text: l.manualNotManual,
        action: TextButton(
          onPressed: () => context.pop(),
          child: Text(l.commonClose),
        ),
      );
    } else {
      body = _buildForm(context, l, state);
    }
    final ready =
        !state.loading && state.loadFailure == null && !state.notManual;
    return Scaffold(
      appBar: AppBar(
        title: Text(state.editing ? l.manualEditTitle : l.manualTitle),
      ),
      body: body,
      bottomNavigationBar: ready
          ? SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(
                  CpSpace.page,
                  8,
                  CpSpace.page,
                  8,
                ),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: context.cp.border)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                        ),
                        onPressed: state.saving ? null : () => context.pop(),
                        child: Text(l.commonCancel),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        key: const Key('manual-save'),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                        ),
                        onPressed: state.saving ? null : _save,
                        child: state.saving
                            ? const SizedBox.square(
                                dimension: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                state.editing ? l.manualSave : l.manualRecord,
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildForm(
    BuildContext context,
    AppLocalizations l,
    ManualTradeState state,
  ) {
    final cp = context.cp;
    final muted = Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(color: cp.muted);
    final draft = state.draft;
    final futures = draft.market == Market.futures;
    final busy = state.saving;
    final pairs =
        ref.watch(
          marketRepositoryProvider(draft.market).select((s) => s.pairs),
        ) ??
        const <MarketPair>[];
    final strategies =
        ref.watch(strategiesProvider).value ?? const <Strategy>[];

    TextField decimal(
      ManualField field,
      String key, {
      String? helper,
      bool signed = false,
      bool whole = false,
    }) => TextField(
      key: Key(key),
      controller: _texts[field],
      enabled: !busy,
      keyboardType: TextInputType.numberWithOptions(
        decimal: !whole,
        signed: signed,
      ),
      onChanged: (value) => _typed(field, value),
      decoration: InputDecoration(
        labelText: _label(l, field),
        helperText: helper,
        helperMaxLines: 3,
        errorText: _error(l, field),
        errorMaxLines: 4,
      ),
    );

    TextField review(ManualField field, String key) => TextField(
      key: Key(key),
      controller: _texts[field],
      enabled: !busy,
      minLines: 2,
      maxLines: 6,
      maxLength: reviewMaxLength,
      maxLengthEnforcement: MaxLengthEnforcement.none,
      onChanged: (value) => _typed(field, value),
      decoration: InputDecoration(
        labelText: _label(l, field),
        errorText: _error(l, field),
        alignLabelWithHint: true,
      ),
    );

    final pairKnown = pairs.any((p) => p.pairId == draft.pairId);
    final strategyKnown = strategies.any((s) => s.id == draft.strategyId);
    return ListView(
      key: const Key('manual-form'),
      padding: const EdgeInsets.fromLTRB(CpSpace.page, 8, CpSpace.page, 24),
      children: [
        Text(l.manualSubtitle, style: muted),
        if (state.saveFailure case final failure?) ...[
          const SizedBox(height: 12),
          Text(
            failureText(l, failure),
            key: const Key('manual-save-error'),
            style: TextStyle(color: cp.negative),
          ),
        ],
        _Section(l.manualSectionInstrument),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<Market>(
            key: const Key('manual-market'),
            segments: [
              ButtonSegment(value: Market.spot, label: Text(l.marketSpot)),
              ButtonSegment(
                value: Market.futures,
                label: Text(l.marketFutures),
              ),
            ],
            selected: {draft.market},
            showSelectedIcon: false,
            onSelectionChanged: busy
                ? null
                : (chosen) {
                    _form.chooseMarket(chosen.first);
                    _sync(_state.draft);
                  },
          ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String?>(
          key: ValueKey('manual-pair-${draft.market.wire}'),
          initialValue: pairKnown ? draft.pairId : null,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: l.journalPair,
            errorText: _error(l, ManualField.pairId),
          ),
          hint: Text(l.manualChoosePair),
          items: [
            for (final pair in pairs)
              DropdownMenuItem(value: pair.pairId, child: Text(pair.symbol)),
          ],
          onChanged: busy
              ? null
              : (pairId) => _form.change(
                  _state.draft.copyWith(pairId: pairId),
                  ManualField.pairId,
                ),
        ),
        const SizedBox(height: 12),
        if (futures)
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<PlanDirection>(
              key: const Key('manual-direction'),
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
                      ManualField.direction,
                    ),
            ),
          )
        else
          Text(
            '${l.planLong}  ·  ${l.manualSpotLongOnly}',
            key: const Key('manual-spot-long'),
            style: muted,
          ),
        if (futures) ...[
          const SizedBox(height: 12),
          decimal(
            ManualField.leverage,
            'manual-leverage',
            helper: l.manualLeverageHint,
            whole: true,
          ),
        ],

        _Section(l.manualSectionEntry),
        decimal(ManualField.entryPrice, 'manual-entry-price'),
        const SizedBox(height: 12),
        decimal(ManualField.quantity, 'manual-quantity'),
        const SizedBox(height: 12),
        _TimeField(
          fieldKey: 'manual-entry-time',
          label: l.planEntryTime,
          at: draft.entryTime,
          error: _error(l, ManualField.entryTime),
          enabled: !busy,
          onChanged: (at) => _form.change(
            _state.draft.copyWith(entryTime: at),
            ManualField.entryTime,
          ),
        ),

        _Section(l.manualSectionExit),
        decimal(ManualField.stopLoss, 'manual-stop-loss'),
        const SizedBox(height: 12),
        decimal(ManualField.takeProfit, 'manual-take-profit'),
        const SizedBox(height: 12),
        decimal(
          ManualField.exitPrice,
          'manual-exit-price',
          helper: l.manualExitHint,
        ),
        const SizedBox(height: 12),
        _TimeField(
          fieldKey: 'manual-exit-time',
          label: l.planExitTime,
          at: draft.exitTime,
          error: _error(l, ManualField.exitTime),
          enabled: !busy,
          onChanged: (at) => _form.change(
            at == null
                ? _state.draft.copyWith(clearExitTime: true)
                : _state.draft.copyWith(exitTime: at),
            ManualField.exitTime,
          ),
          clearable: true,
        ),

        _Section(l.manualSectionCosts),
        decimal(ManualField.feeAmount, 'manual-fees', helper: l.manualFeeHint),
        if (futures) ...[
          const SizedBox(height: 12),
          decimal(
            ManualField.fundingFeeAmount,
            'manual-funding',
            helper: l.manualFundingHint,
            signed: true,
          ),
        ],

        _Section(l.journalReview),
        DropdownButtonFormField<String?>(
          key: const Key('manual-strategy'),
          initialValue: strategyKnown ? draft.strategyId : null,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: l.journalStrategy,
            errorText: _error(l, ManualField.strategyId),
          ),
          items: [
            DropdownMenuItem(child: Text(l.journalNoStrategy)),
            for (final strategy in strategies)
              DropdownMenuItem(value: strategy.id, child: Text(strategy.name)),
          ],
          onChanged: busy
              ? null
              : (strategyId) => _form.change(
                  strategyId == null
                      ? _state.draft.copyWith(clearStrategy: true)
                      : _state.draft.copyWith(strategyId: strategyId),
                  ManualField.strategyId,
                ),
        ),
        const SizedBox(height: 12),
        review(ManualField.setupDescription, 'manual-setup'),
        const SizedBox(height: 12),
        review(ManualField.lessonsLearned, 'manual-lessons'),
        const SizedBox(height: 12),
        review(ManualField.mistakes, 'manual-mistakes'),
      ],
    );
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    FocusScope.of(context).unfocus();
    final editing = _state.editing;
    final saved = await _form.save();
    if (saved == null || !mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(l.msg14)));
    if (editing && context.canPop()) {
      context.pop();
    } else {
      context.pushReplacement(journalEntryLocation(saved.entry.id));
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

/// A date and time, in the app's language; stored as an instant.
class _TimeField extends StatelessWidget {
  const _TimeField({
    required this.fieldKey,
    required this.label,
    required this.at,
    required this.error,
    required this.enabled,
    required this.onChanged,
    this.clearable = false,
  });

  final String fieldKey;
  final String label;
  final DateTime? at;
  final String? error;
  final bool enabled;
  final ValueChanged<DateTime?> onChanged;
  final bool clearable;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final value = at;
    return InkWell(
      key: Key(fieldKey),
      onTap: enabled ? () => unawaited(_pick(context)) : null,
      borderRadius: BorderRadius.circular(CpRadius.chip),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          errorText: error,
          errorMaxLines: 3,
          suffixIcon: clearable && value != null
              ? IconButton(
                  key: Key('$fieldKey-clear'),
                  tooltip: l.manualClearTime,
                  icon: const Icon(Icons.close),
                  onPressed: enabled ? () => onChanged(null) : null,
                )
              : const Icon(Icons.event_outlined),
        ),
        child: Text(value == null ? l.manualTimeNotSet : _timeText(value)),
      ),
    );
  }

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final start = (at ?? now).toLocal();
    final day = await showDatePicker(
      context: context,
      initialDate: start.isAfter(now) ? now : start,
      firstDate: DateTime(2010),
      lastDate: now,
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
