import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/session_controller.dart';
import '../../../core/errors/api_failure.dart';
import '../../../core/state/load_after_build.dart';
import '../../market/domain/market.dart';
import '../../plans/domain/plan.dart';
import '../data/journal_api.dart';
import '../domain/journal.dart';
import '../domain/manual_trade.dart';
import 'journal_controllers.dart';

@immutable
class ManualTradeState {
  const ManualTradeState({
    required this.draft,
    this.loading = false,
    this.loadFailure,
    this.detail,
    this.errors = const {},
    this.saving = false,
    this.saveFailure,
  });

  /// Edit: the trade is being read.
  final bool loading;
  final ApiFailure? loadFailure;

  /// The trade being edited; null for a new one.
  final JournalDetail? detail;
  final ManualDraft draft;

  /// The errors shown: the form's after a save, then the server's.
  final Map<ManualField, ManualError> errors;
  final bool saving;

  /// A refusal without a field to carry it.
  final ApiFailure? saveFailure;

  bool get editing => detail != null;

  /// Only a manual trade is edited (BR-40).
  bool get notManual =>
      detail != null && detail!.entry.source != TradeSource.manual;

  ManualTradeState copyWith({
    bool? loading,
    ApiFailure? loadFailure,
    bool clearLoadFailure = false,
    JournalDetail? detail,
    ManualDraft? draft,
    Map<ManualField, ManualError>? errors,
    bool? saving,
    ApiFailure? saveFailure,
    bool clearSaveFailure = false,
  }) => ManualTradeState(
    loading: loading ?? this.loading,
    loadFailure: clearLoadFailure ? null : loadFailure ?? this.loadFailure,
    detail: detail ?? this.detail,
    draft: draft ?? this.draft,
    errors: errors ?? this.errors,
    saving: saving ?? this.saving,
    saveFailure: clearSaveFailure ? null : saveFailure ?? this.saveFailure,
  );
}

final manualTradeControllerProvider = NotifierProvider.autoDispose
    .family<ManualTradeController, ManualTradeState, String?>(
      ManualTradeController.new,
    );

/// SCR-22 (SRS 3.6.2, UC-24): records a trade made outside CryptoPilot, or
/// replaces every field of the manual trade [id] (its chart image is kept).
/// The P/L is the server's (BR-35).
class ManualTradeController extends Notifier<ManualTradeState> {
  ManualTradeController(this.id);

  /// The trade to edit; null for a new one.
  final String? id;

  @override
  ManualTradeState build() {
    final id = this.id;
    if (id == null) return const ManualTradeState(draft: ManualDraft());
    ref.loadAfterBuild(() => _load(id));
    return const ManualTradeState(draft: ManualDraft(), loading: true);
  }

  JournalApi get _api => ref.read(journalApiProvider);

  Future<void> _load(String id) async {
    state = state.copyWith(loading: true, clearLoadFailure: true);
    try {
      final detail = await _api.entry(id);
      if (!ref.mounted) return;
      state = state.copyWith(
        loading: false,
        detail: detail,
        draft: ManualDraft.ofDetail(detail),
      );
    } on ApiFailure catch (failure) {
      if (ref.mounted) {
        state = state.copyWith(loading: false, loadFailure: failure);
      }
    }
  }

  void retryLoad() {
    final id = this.id;
    if (id != null) unawaited(_load(id));
  }

  /// The Trader changed the form; the error of [field] goes until the next
  /// save checks again.
  void change(ManualDraft draft, [ManualField? field]) {
    state = state.copyWith(
      draft: draft,
      errors: field == null ? null : ({...state.errors}..remove(field)),
      clearSaveFailure: true,
    );
  }

  /// Another market: its own pair list (pair ids are per market), Spot is
  /// long only and has no leverage or funding.
  void chooseMarket(Market market) {
    final draft = state.draft;
    if (market == draft.market) return;
    change(
      market == Market.spot
          ? draft.copyWith(
              market: market,
              clearPair: true,
              direction: PlanDirection.long,
              leverage: '',
              fundingFeeAmount: '',
            )
          : draft.copyWith(market: market, clearPair: true),
      ManualField.pairId,
    );
  }

  /// Records or saves the trade; null when refused, the errors in the
  /// state. MSG14 is the screen's.
  Future<JournalDetail?> save() async {
    if (state.saving || state.notManual) return null;
    final checked = checkManual(state.draft, ref.read(clockProvider)());
    switch (checked) {
      case ManualRefused(:final errors):
        state = state.copyWith(errors: errors);
        return null;
      case ManualChecked(:final input):
        state = state.copyWith(
          saving: true,
          errors: const {},
          clearSaveFailure: true,
        );
        try {
          final id = this.id;
          final saved = id == null
              ? await _api.record(input)
              : await _api.edit(id, input);
          if (!ref.mounted) return saved;
          state = state.copyWith(saving: false, detail: saved);
          _told(saved, created: id == null);
          return saved;
        } on ApiFailure catch (failure) {
          if (!ref.mounted) return null;
          final fields = failure is ProblemFailure
              ? failure.problem.fieldErrors
              : const <String, String>{};
          final mapped = <ManualField, ManualError>{};
          for (final MapEntry(:key, :value) in fields.entries) {
            final field = ManualField.of(key);
            if (field != null) mapped[field] = serverManualError(field, value);
          }
          state = state.copyWith(
            saving: false,
            errors: mapped,
            saveFailure: mapped.isEmpty ? failure : null,
          );
          return null;
        }
    }
  }

  /// The journal list and the trade's own screen read the change.
  void _told(JournalDetail saved, {required bool created}) {
    if (ref.exists(journalControllerProvider)) {
      final journal = ref.read(journalControllerProvider.notifier);
      if (created) {
        unawaited(journal.load());
      } else {
        journal.changed(saved);
      }
    }
    final id = saved.entry.id;
    if (ref.exists(journalEntryControllerProvider(id))) {
      ref.invalidate(journalEntryControllerProvider(id));
    }
  }
}
