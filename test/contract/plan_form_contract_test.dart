// T-157: the requests of SCR-17 against TradingPlanController on backend
// `origin/develop` `0631362b`: `POST /api/v1/plans/calculate`,
// `POST /api/v1/plans`, `PUT /api/v1/plans/{id}` (CreateTradingPlanRequest,
// UpdateTradingPlanRequest without `pairId`, no `capital`, D-121).
import 'package:cryptopilot_mobile/core/errors/api_failure.dart';
import 'package:cryptopilot_mobile/core/errors/api_problem.dart';
import 'package:cryptopilot_mobile/core/errors/message_text.dart';
import 'package:cryptopilot_mobile/core/i18n/app_localizations_en.dart';
import 'package:cryptopilot_mobile/features/market/domain/market.dart';
import 'package:cryptopilot_mobile/features/plans/data/plan_form_api.dart';
import 'package:cryptopilot_mobile/features/plans/domain/plan.dart';
import 'package:cryptopilot_mobile/features/plans/domain/plan_detail.dart';
import 'package:cryptopilot_mobile/features/plans/domain/plan_form.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/contract.dart';

const _snapshot = {
  'positionQuantity': '0.015000000000',
  'notionalValue': '1002.000000000000',
  'initialMargin': '200.400000000000',
  'maintenanceMarginRateUsed': '0.004000000000',
  'riskAmount': '15.000000000000',
  'rewardAmount': '33.000000000000',
  'riskRewardRatio': '2.200000000000',
  'estimatedLiquidationPrice': '53700.000000000000',
  'estimatedEntryFee': '0.200400000000',
  'estimatedStopLossExitFee': '0.394800000000',
  'estimatedTakeProfitExitFee': '0.414000000000',
  'estimatedSlippage': '0.050000000000',
  'lossAtStopLoss': '15.645200000000',
  'feeShareOfRisk': '0.043000000000',
  'netRiskReward': '2.050000000000',
};

Map<String, Object?> _plan({String status = 'DRAFT'}) => {
  'id': 'plan-1',
  'pairId': 'pair-btc',
  'market': 'FUTURES',
  'direction': 'LONG',
  'entryType': 'LIMIT',
  'entryPrice': '66800.000000000000',
  'stopLoss': '65800.000000000000',
  'takeProfit': '69000.000000000000',
  'capital': '1000.000000000000',
  'riskPercent': '1.500',
  'leverage': 5,
  'marginMode': 'ISOLATED',
  'invalidationPrice': '64000.000000000000',
  'maxEntryDeviationR': '0.50000000',
  'analysisTimeframe': '4h',
  'status': status,
  'editable': status == 'DRAFT',
  'snapshot': _snapshot,
  'warnings': [
    {'type': 'LOW_RR', 'severity': 'WARNING', 'message': 'R:R is low'},
  ],
  'blocksActivation': false,
  'statusHistory': [
    {'status': 'DRAFT', 'at': '2026-12-06T08:00:00Z'},
  ],
};

const _inputs = PlanInputs(
  market: Market.futures,
  direction: PlanDirection.long,
  entryType: PlanEntryType.limit,
  entryPrice: '66800',
  stopLoss: '65800',
  takeProfit: '69000',
  riskPercent: '1.5',
  leverage: 5,
  note: 'Breakout retest',
  invalidationPrice: '64000',
  maxEntryDeviationR: '0.5',
  analysisTimeframe: '4h',
);

const _sent = {
  'market': 'FUTURES',
  'direction': 'LONG',
  'entryType': 'LIMIT',
  'entryPrice': '66800',
  'stopLoss': '65800',
  'takeProfit': '69000',
  'riskPercent': '1.5',
  'leverage': 5,
  'note': 'Breakout retest',
  'invalidationPrice': '64000',
  'maxEntryDeviationR': '0.5',
  'analysisTimeframe': '4h',
};

void main() {
  late Contract c;
  late DioPlanFormApi api;

  setUp(() {
    c = Contract();
    api = DioPlanFormApi(c.dio);
  });

  group('calculate', () {
    test('sends the pair and the inputs; decimals stay text, leverage an '
        'int; the whole snapshot is read', () async {
      late PlanCalculation result;
      final request = await c.sent(
        () async => result = await api.calculate('pair-btc', _inputs),
        body: {
          'entryPrice': '66800.000000000000',
          'expectedFillPrice': null,
          'capital': '1000.000000000000',
          'riskPercent': '1.500',
          'snapshot': _snapshot,
          'warnings': [
            {
              'type': 'INSUFFICIENT_CAPITAL',
              'severity': 'BLOCKING',
              'message': 'Margin is above capital',
            },
          ],
          'blocksActivation': true,
        },
      );
      expectRequest(
        request,
        'POST',
        'plans/calculate',
        data: {'pairId': 'pair-btc', ..._sent},
      );
      expect(result.capital, '1000.000000000000');
      expect(result.blocksActivation, isTrue);
      expect(result.warnings.single.severity, WarningSeverity.blocking);
      expect(result.snapshot.maintenanceMarginRateUsed, '0.004000000000');
      expect(result.snapshot.estimatedStopLossExitFee, '0.394800000000');
      expect(result.snapshot.estimatedTakeProfitExitFee, '0.414000000000');
      expect(result.snapshot.estimatedSlippage, '0.050000000000');
      expect(result.snapshot.feeShareOfRisk, '0.043000000000');
    });

    test('a MARKET Spot plan leaves out what the server defaults', () async {
      final request = await c.sent(
        () => api.calculate(
          'pair-eth',
          const PlanInputs(
            market: Market.spot,
            direction: PlanDirection.long,
            entryType: PlanEntryType.market,
            stopLoss: '3000',
            takeProfit: '3600',
          ),
        ),
        body: {
          'entryPrice': '3200.5',
          'expectedFillPrice': '3201.1',
          'snapshot': const <String, Object?>{},
          'warnings': const <Object?>[],
          'blocksActivation': false,
        },
      );
      expectRequest(
        request,
        'POST',
        'plans/calculate',
        data: {
          'pairId': 'pair-eth',
          'market': 'SPOT',
          'direction': 'LONG',
          'entryType': 'MARKET',
          'stopLoss': '3000',
          'takeProfit': '3600',
        },
      );
    });

    test('a body without its snapshot is refused', () async {
      await c.rejected(
        () => api.calculate('pair-btc', _inputs),
        body: {'warnings': const <Object?>[], 'blocksActivation': false},
      );
      await c.rejected(
        () => api.calculate('pair-btc', _inputs),
        body: {
          'snapshot': {'riskAmount': 'lots'},
          'blocksActivation': false,
        },
      );
    });

    test(
      'Futures outside the plan keeps MSG29; no price keeps MSG43',
      () async {
        await c.refused(
          () => api.calculate('pair-btc', _inputs),
          status: 403,
          code: 'PLAN_FEATURE_NOT_INCLUDED',
          messageCode: 'MSG29',
        );
        await c.refused(
          () => api.calculate('pair-btc', _inputs),
          status: 503,
          code: 'MARKET_PRICE_UNAVAILABLE',
          messageCode: 'MSG43',
        );
      },
    );
  });

  group('save', () {
    test('create sends the pair and both flags; the plan is read', () async {
      late PlanDetail plan;
      final request = await c.sent(
        () async => plan = await api.create(
          'pair-btc',
          _inputs,
          activate: true,
          confirmDeviation: true,
        ),
        status: 201,
        body: _plan(status: 'ACTIVE'),
      );
      expectRequest(
        request,
        'POST',
        'plans',
        data: {
          'pairId': 'pair-btc',
          ..._sent,
          'activate': true,
          'confirmDeviation': true,
        },
      );
      expect(plan.status, PlanStatus.active);
      expect(plan.invalidationPrice, '64000.000000000000');
      expect(plan.maxEntryDeviationR, '0.50000000');
    });

    test('update sends no pair; the expiry is ISO UTC', () async {
      final request = await c.sent(
        () => api.update(
          'plan 1',
          PlanInputs(
            market: Market.spot,
            direction: PlanDirection.long,
            entryType: PlanEntryType.stop,
            entryPrice: '70000',
            stopLoss: '69000',
            takeProfit: '74000',
            expiresAt: DateTime.utc(2026, 12, 9, 10),
          ),
        ),
        body: _plan(),
      );
      expectRequest(
        request,
        'PUT',
        'plans/plan%201',
        data: {
          'market': 'SPOT',
          'direction': 'LONG',
          'entryType': 'STOP',
          'entryPrice': '70000',
          'stopLoss': '69000',
          'takeProfit': '74000',
          'expiresAt': '2026-12-09T10:00:00.000Z',
          'activate': false,
          'confirmDeviation': false,
        },
      );
    });

    test('a plan body of the wrong shape is refused', () async {
      await c.rejected(() => api.create('pair-btc', _inputs));
    });

    test('the activation refusals keep their code and MSG', () async {
      for (final (status, code, msg) in [
        (409, 'TRADING_BLOCKING_WARNING', 'MSG18'),
        (409, 'PLAN_LIMIT_REACHED', 'MSG27'),
        (409, 'ENTRY_DEVIATION_REFUSED', 'MSG52'),
        (409, 'PLAN_SYMBOL_IN_USE', 'MSG58'),
        (400, 'PAPER_INSUFFICIENT_BALANCE', 'MSG01'),
        (409, 'TRADING_PLAN_STATUS_TRANSITION_INVALID', 'MSG43'),
      ]) {
        await c.refused(
          () => api.update('plan-1', _inputs, activate: true),
          status: status,
          code: code,
          messageCode: msg,
        );
      }
    });
  });

  group('MSG51 and MSG52 bodies', () {
    ProblemFailure problemOf(Map<String, Object?> body) =>
        ProblemFailure(decodeApiProblem(body, body['status']! as int)!);

    test('MSG51 carries the recalculated plan as decimal texts', () {
      final deviation = entryDeviationOf(
        problemOf({
          'status': 400,
          'code': 'ENTRY_DEVIATION_CONFIRMATION_REQUIRED',
          'messageCode': 'MSG51',
          'messageArgs': ['0.32', '0.014', '1.85'],
          'deviationR': '0.32',
          'maxDeviationR': '0.75',
          'expectedFillPrice': '67120.5',
          'positionQuantity': '0.014',
          'riskRewardRatio': '1.85',
          'netRiskReward': '1.71',
        }),
      );
      expect(deviation, isA<DeviationToConfirm>());
      final confirm = deviation! as DeviationToConfirm;
      expect(confirm.deviationR, '0.32');
      expect(confirm.expectedFillPrice, '67120.5');
      expect(confirm.netRiskReward, '1.71');
    });

    test('MSG52 says whether the take profit was reached', () {
      final deviation = entryDeviationOf(
        problemOf({
          'status': 409,
          'code': 'ENTRY_DEVIATION_REFUSED',
          'messageCode': 'MSG52',
          'deviationR': '0.9',
          'maxDeviationR': '0.75',
          'expectedFillPrice': '69100',
          'takeProfitReached': true,
        }),
      );
      expect(
        deviation,
        isA<DeviationRefused>().having(
          (d) => d.takeProfitReached,
          'takeProfitReached',
          isTrue,
        ),
      );
    });

    test('a deviation body without its members is no deviation', () {
      expect(
        entryDeviationOf(
          problemOf({
            'status': 400,
            'code': 'ENTRY_DEVIATION_CONFIRMATION_REQUIRED',
            'messageCode': 'MSG51',
          }),
        ),
        isNull,
      );
    });
  });

  group('activation refusals in words', () {
    final l = AppLocalizationsEn();
    String text(String code, String msg, [List<String> args = const []]) =>
        failureText(
          l,
          ProblemFailure(
            decodeApiProblem({
              'status': 409,
              'code': code,
              'messageCode': msg,
              'messageArgs': args,
            }, 409)!,
          ),
        );

    test('MSG58 and the demo balance have their own words', () {
      expect(text('PLAN_SYMBOL_IN_USE', 'MSG58'), l.msg58);
      expect(
        text('PAPER_INSUFFICIENT_BALANCE', 'MSG01', ['USDT', '100', '5']),
        l.errorDemoFundsShort,
      );
      expect(text('PAPER_INSUFFICIENT_MARGIN', 'MSG01'), l.errorDemoFundsShort);
    });

    test('a field message away from its field never shows a placeholder', () {
      expect(text('VALIDATION_FAILED', 'MSG01'), l.errorInvalidRequest);
      expect(text('VALIDATION_FAILED', 'MSG15'), l.errorInvalidRequest);
      expect(text('VALIDATION_FAILED', 'MSG16'), l.errorInvalidRequest);
      expect(
        text('VALIDATION_FAILED', 'MSG16', ['LONG', 'stop loss < entry']),
        l.msg16('LONG', 'stop loss < entry'),
      );
    });
  });
}
