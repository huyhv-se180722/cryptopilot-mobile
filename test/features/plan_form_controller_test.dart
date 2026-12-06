// T-157: the SCR-17 controller (SRS 3.5.1, 3.5.3, 4.2; BR-32, BR-69; MSG18,
// MSG51; D-112, D-121): the pair a new plan starts on, the live
// calculation after a pause, the save and the MSG51 confirmation.
import 'dart:async';

import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:cryptopilot_mobile/core/errors/api_failure.dart';
import 'package:cryptopilot_mobile/features/account/domain/profile.dart';
import 'package:cryptopilot_mobile/features/market/domain/market.dart';
import 'package:cryptopilot_mobile/features/plans/application/plan_form_controller.dart';
import 'package:cryptopilot_mobile/features/plans/data/plan_detail_api.dart';
import 'package:cryptopilot_mobile/features/plans/data/plan_form_api.dart';
import 'package:cryptopilot_mobile/features/plans/domain/plan.dart';
import 'package:cryptopilot_mobile/features/plans/domain/plan_form.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';
import '../support/plans_fakes.dart';

const _newSpot = (planId: null, symbol: null, market: null);
const _fromFutures = (planId: null, symbol: 'ETHUSDT', market: Market.futures);

void main() {
  late FakePlanFormApi api;
  late FakePlanDetailApi details;
  late FakeProfileApi profile;
  late ProviderContainer container;

  Future<PlanFormController> open(
    WidgetTester tester,
    PlanFormTarget target,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...baseOverrides(
            store: MemoryTokenStore(storedFor('saved')),
            tokens: FakeAuthTokenApi(),
            profile: profile,
          ),
          planFormApiProvider.overrideWithValue(api),
          planDetailApiProvider.overrideWithValue(details),
        ],
        retry: (_, _) => null,
        child: Consumer(
          builder: (context, ref, _) {
            ref.watch(planFormControllerProvider(target));
            return const SizedBox();
          },
        ),
      ),
    );
    container = ProviderScope.containerOf(
      tester.element(find.byType(Consumer)),
    );
    for (var i = 0; i < 6; i++) {
      await tester.pump();
    }
    return container.read(planFormControllerProvider(target).notifier);
  }

  PlanFormState stateOf(PlanFormTarget target) =>
      container.read(planFormControllerProvider(target));

  Future<void> typeLong(
    WidgetTester tester,
    PlanFormController form,
    PlanFormTarget target,
  ) async {
    final draft = stateOf(target).draft;
    form
      ..change(draft.copyWith(entryPrice: '66800'), PlanField.entryPrice)
      ..change(
        stateOf(target).draft.copyWith(stopLoss: '65800'),
        PlanField.stopLoss,
      )
      ..change(
        stateOf(target).draft.copyWith(takeProfit: '69000'),
        PlanField.takeProfit,
      );
    await tester.pump(planCalculationDelay);
    await tester.pump();
  }

  setUp(() {
    api = FakePlanFormApi();
    details = FakePlanDetailApi();
    profile = FakeProfileApi();
  });

  testWidgets('a new plan from SCR-11 starts on its coin and market, at 1x, '
      'on the timeframe of the style and the profile capital', (tester) async {
    final form = await open(tester, _fromFutures);
    form.pairsArrived(Market.futures, [
      pairOf('BTC', 1, market: Market.futures),
      pairOf('ETH', 2, market: Market.futures),
    ]);
    final state = stateOf(_fromFutures);
    expect(state.pairId, 'pair-ETH');
    expect(state.draft.market, Market.futures);
    expect(state.draft.leverage, '1');
    expect(state.draft.analysisTimeframe, '4h'); // SWING (D-112)
    expect(state.accountCapital, '1000');
    expect(state.capitalUnset, isFalse);
    // Nothing is calculated while the prices are missing.
    await tester.pump(planCalculationDelay);
    expect(api.calls, isEmpty);
  });

  testWidgets('the panel is calculated once typing pauses, with the last '
      'values, and equal values are not sent again', (tester) async {
    final form = await open(tester, _newSpot);
    form.pairsArrived(Market.spot, [pairOf('BTC', 1), pairOf('ETH', 2)]);
    await typeLong(tester, form, _newSpot);
    expect(api.calls, ['calculate pair-BTC']);
    expect(api.calculated.single.toJson(), {
      'market': 'SPOT',
      'direction': 'LONG',
      'entryType': 'LIMIT',
      'entryPrice': '66800',
      'stopLoss': '65800',
      'takeProfit': '69000',
      'analysisTimeframe': '4h',
    });
    final state = stateOf(_newSpot);
    expect(state.calculation, isNotNull);
    expect(state.calculating, isFalse);

    // The same values typed again: no second request.
    form.change(state.draft.copyWith(entryPrice: '66800.0'));
    form.change(stateOf(_newSpot).draft.copyWith(entryPrice: '66800'));
    await tester.pump(planCalculationDelay);
    expect(api.calls, hasLength(1));
  });

  testWidgets('with client errors nothing is sent, only changed fields '
      'show theirs, and a save marks every field', (tester) async {
    final form = await open(tester, _newSpot);
    form.pairsArrived(Market.spot, [pairOf('BTC', 1)]);
    form.change(
      stateOf(_newSpot).draft.copyWith(entryPrice: '66800', stopLoss: '67000'),
      PlanField.stopLoss,
    );
    await tester.pump(planCalculationDelay);
    expect(api.calls, isEmpty);
    var state = stateOf(_newSpot);
    expect(state.errorOf(PlanField.stopLoss), PlanFieldError.order);
    expect(state.errorOf(PlanField.takeProfit), isNull);

    expect(await form.save(), isA<PlanNotSaved>());
    state = stateOf(_newSpot);
    expect(state.errorOf(PlanField.takeProfit), PlanFieldError.required);
    expect(api.saved, isNull);
  });

  testWidgets('an answer that is no longer the last one is dropped', (
    tester,
  ) async {
    final form = await open(tester, _newSpot);
    form.pairsArrived(Market.spot, [pairOf('BTC', 1)]);
    api.hold = Completer<void>();
    await typeLong(tester, form, _newSpot);
    // The first answer will fail; the second one is the Trader's.
    api.failNext['calculate'] = problem(
      503,
      'MARKET_PRICE_UNAVAILABLE',
      'MSG43',
    );
    form.change(
      stateOf(_newSpot).draft.copyWith(riskPercent: '2'),
      PlanField.riskPercent,
    );
    await tester.pump(planCalculationDelay);
    expect(api.calls, hasLength(2));
    api.hold!.complete();
    await tester.pump();
    await tester.pump();
    final state = stateOf(_newSpot);
    expect(state.calcFailure, isNull);
    expect(state.calculation, isNotNull);
    expect(state.calculating, isFalse);
  });

  testWidgets('the server field errors show on their fields; a missing '
      'capital is named (D-121)', (tester) async {
    final form = await open(tester, _newSpot);
    form.pairsArrived(Market.spot, [pairOf('BTC', 1)]);
    api.failNext['calculate'] = problem(
      400,
      'VALIDATION_FAILED',
      'MSG01',
      fields: {'stopLoss': 'MSG16', 'capital': 'MSG01'},
    );
    await typeLong(tester, form, _newSpot);
    final state = stateOf(_newSpot);
    expect(state.errorOf(PlanField.stopLoss), PlanFieldError.levels);
    expect(state.serverFields['capital'], 'MSG01');
    expect(state.calculation, isNull);

    form.retryCalculation();
    await tester.pump(planCalculationDelay);
    await tester.pump();
    expect(api.calls, hasLength(2));
    expect(stateOf(_newSpot).calcFailure, isNull);
  });

  testWidgets('a profile without a default capital is said up front', (
    tester,
  ) async {
    profile.current = const Profile(
      email: 'trader@cryptopilot.invalid',
      displayName: 'New Trader',
      notifyEmail: true,
      notifyPush: false,
      riskProfile: RiskProfile.conservative,
    );
    await open(tester, _newSpot);
    final state = stateOf(_newSpot);
    expect(state.capitalUnset, isTrue);
    expect(state.draft.analysisTimeframe, '1h');
  });

  testWidgets('Save as draft creates the plan and reads the lists again', (
    tester,
  ) async {
    final form = await open(tester, _newSpot);
    form.pairsArrived(Market.spot, [pairOf('BTC', 1)]);
    await typeLong(tester, form, _newSpot);
    final outcome = await form.save();
    expect(outcome, isA<PlanSaved>());
    expect((outcome as PlanSaved).plan.status, PlanStatus.draft);
    expect(api.calls.last, 'create pair-BTC false false');
  });

  testWidgets('MSG51: the moved entry is confirmed, then saved again with '
      'the confirmation (BR-69)', (tester) async {
    final form = await open(tester, _newSpot);
    form.pairsArrived(Market.spot, [pairOf('BTC', 1)]);
    form.change(
      stateOf(_newSpot).draft.copyWith(
        entryType: PlanEntryType.market,
        stopLoss: '65800',
        takeProfit: '69000',
      ),
    );
    api.failNext['save'] = deviationToConfirm();
    final first = await form.save(activate: true);
    expect(first, isA<PlanNeedsConfirmation>());
    final deviation = (first as PlanNeedsConfirmation).deviation;
    expect(deviation.deviationR, '0.32');
    expect(deviation.expectedFillPrice, '67120.5');
    expect(stateOf(_newSpot).saveFailure, isNull);

    final second = await form.save(activate: true, confirmDeviation: true);
    expect(second, isA<PlanSaved>());
    expect((second as PlanSaved).plan.status, PlanStatus.executed);
    expect(api.calls.last, 'create pair-BTC true true');
  });

  testWidgets('a refused activation saves nothing and keeps the reason '
      '(MSG18)', (tester) async {
    final form = await open(tester, _newSpot);
    form.pairsArrived(Market.spot, [pairOf('BTC', 1)]);
    api.result = calculationOf(blocking: true);
    await typeLong(tester, form, _newSpot);
    expect(stateOf(_newSpot).blocked, isTrue);
    api.failNext['save'] = problem(409, 'TRADING_BLOCKING_WARNING', 'MSG18');
    expect(await form.save(activate: true), isA<PlanNotSaved>());
    expect(
      stateOf(_newSpot).saveFailure,
      isA<ProblemFailure>().having(
        (f) => f.problem.messageCode,
        'messageCode',
        'MSG18',
      ),
    );
  });

  testWidgets('a DRAFT fills the form, keeps its pair and is updated', (
    tester,
  ) async {
    const target = (planId: 'd1', symbol: null, market: null);
    final form = await open(tester, target);
    var state = stateOf(target);
    expect(state.loading, isFalse);
    expect(state.editing, isTrue);
    expect(state.pairId, 'pair-BTC');
    expect(state.draft.entryType, PlanEntryType.market);
    expect(state.draft.stopLoss, '65800');
    await tester.pump(planCalculationDelay);
    await tester.pump();
    expect(api.calls, ['calculate pair-BTC']);

    form.pairsArrived(Market.futures, [pairOf('ETH', 1)]);
    expect(stateOf(target).pairId, 'pair-BTC');
    await form.save();
    expect(api.calls.last, 'update d1 false false');
    state = stateOf(target);
    expect(state.saving, isFalse);
  });

  testWidgets('only a DRAFT is edited (BR-32): nothing is calculated or '
      'saved', (tester) async {
    const target = (planId: 'p1', symbol: null, market: null);
    final form = await open(tester, target);
    expect(stateOf(target).notEditable, isTrue);
    await tester.pump(planCalculationDelay);
    expect(api.calls, isEmpty);
    expect(await form.save(), isA<PlanNotSaved>());
    expect(api.calls, isEmpty);
  });

  testWidgets('a plan read fails: the reason, and a retry', (tester) async {
    details.failNext['plan'] = problem(404, 'RESOURCE_NOT_FOUND', 'MSG41');
    const target = (planId: 'd1', symbol: null, market: null);
    final form = await open(tester, target);
    expect(stateOf(target).loadFailure, isNotNull);
    form.retryLoad();
    await tester.pump();
    await tester.pump();
    expect(stateOf(target).plan?.id, 'd1');
  });

  testWidgets('another market keeps the coin; Spot is long only, Futures '
      'starts at 1x', (tester) async {
    final form = await open(tester, _newSpot);
    form.pairsArrived(Market.spot, [pairOf('BTC', 1), pairOf('ETH', 2)]);
    form.choosePair(pairOf('ETH', 2));
    form.chooseMarket(Market.futures);
    var state = stateOf(_newSpot);
    expect(state.pairId, isNull);
    expect(state.draft.leverage, '1');
    form.pairsArrived(Market.futures, [
      pairOf('BTC', 1, market: Market.futures),
      pairOf('ETH', 2, market: Market.futures),
    ]);
    expect(stateOf(_newSpot).pairId, 'pair-ETH');

    form.change(
      stateOf(_newSpot).draft.copyWith(direction: PlanDirection.short),
    );
    form.chooseMarket(Market.spot);
    state = stateOf(_newSpot);
    expect(state.draft.direction, PlanDirection.long);
    expect(state.draft.leverage, '');
  });
}
