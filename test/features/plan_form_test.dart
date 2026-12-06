// T-157: the SCR-17 form model, as the web's `plan-form.ts` (SRS 3.5.1,
// BR-21, BR-22, BR-30, BR-68, BR-69, D-111, D-112, D-121).
import 'package:cryptopilot_mobile/features/market/domain/market.dart';
import 'package:cryptopilot_mobile/features/plans/domain/plan.dart';
import 'package:cryptopilot_mobile/features/plans/domain/plan_detail.dart';
import 'package:cryptopilot_mobile/features/plans/domain/plan_form.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime.utc(2026, 12, 6, 9);

const _long = PlanDraft(
  entryPrice: '66800',
  stopLoss: '65800',
  takeProfit: '69000',
);

Map<PlanField, PlanFieldError> _errors(PlanDraft draft) =>
    switch (check(draft, _now)) {
      PlanRefused(:final errors) => errors,
      PlanChecked() => const {},
    };

PlanInputs _inputs(PlanDraft draft) => switch (check(draft, _now)) {
  PlanChecked(:final inputs) => inputs,
  PlanRefused(:final errors) => throw StateError('refused: $errors'),
};

void main() {
  group('check', () {
    test('a Spot limit plan: the risk and the timeframe are left to the '
        'server when empty', () {
      final inputs = _inputs(_long);
      expect(inputs.toJson(), {
        'market': 'SPOT',
        'direction': 'LONG',
        'entryType': 'LIMIT',
        'entryPrice': '66800',
        'stopLoss': '65800',
        'takeProfit': '69000',
      });
    });

    test('MSG01: the entry, stop loss and take profit are required', () {
      expect(_errors(const PlanDraft()), {
        PlanField.entryPrice: PlanFieldError.required,
        PlanField.stopLoss: PlanFieldError.required,
        PlanField.takeProfit: PlanFieldError.required,
      });
    });

    test('a price must be a plain positive decimal of 16+12 digits', () {
      expect(
        _errors(_long.copyWith(entryPrice: '1e5'))[PlanField.entryPrice],
        PlanFieldError.number,
      );
      expect(
        _errors(_long.copyWith(stopLoss: '0.000'))[PlanField.stopLoss],
        PlanFieldError.positive,
      );
      expect(
        _errors(
          _long.copyWith(takeProfit: '70000.1234567890123'),
        )[PlanField.takeProfit],
        PlanFieldError.number,
      );
    });

    test('BR-22: LONG stop < entry < take, SHORT take < entry < stop', () {
      expect(_errors(_long.copyWith(stopLoss: '66800')), {
        PlanField.stopLoss: PlanFieldError.order,
      });
      expect(_errors(_long.copyWith(takeProfit: '66000')), {
        PlanField.takeProfit: PlanFieldError.order,
      });
      final short = _long.copyWith(
        market: Market.futures,
        direction: PlanDirection.short,
        stopLoss: '67800',
        takeProfit: '64000',
      );
      expect(_errors(short), isEmpty);
      expect(_errors(short.copyWith(stopLoss: '66000')), {
        PlanField.stopLoss: PlanFieldError.order,
      });
    });

    test('BR-21: a Spot plan is long only', () {
      expect(
        _errors(
          _long.copyWith(
            direction: PlanDirection.short,
            stopLoss: '67800',
            takeProfit: '64000',
          ),
        )[PlanField.direction],
        PlanFieldError.required,
      );
    });

    test('a MARKET entry has no entry and no invalidation price', () {
      final inputs = _inputs(
        const PlanDraft(
          entryType: PlanEntryType.market,
          entryPrice: 'ignored',
          stopLoss: '3000',
          takeProfit: '3600',
          invalidationPrice: '2900',
        ),
      );
      expect(inputs.entryPrice, isNull);
      expect(inputs.invalidationPrice, isNull);
    });

    test('a STOP entry is ordered by its stop price and keeps the '
        'invalidation price', () {
      final draft = _long.copyWith(
        entryType: PlanEntryType.stop,
        invalidationPrice: '64000',
      );
      expect(_inputs(draft).invalidationPrice, '64000');
      expect(_inputs(draft).entryType.wire, 'STOP');
      expect(_errors(draft.copyWith(invalidationPrice: 'x')), {
        PlanField.invalidationPrice: PlanFieldError.number,
      });
    });

    test('BR-30: risk % from 0.1 to 10 with three decimals', () {
      expect(_inputs(_long.copyWith(riskPercent: '0.1')).riskPercent, '0.1');
      expect(_inputs(_long.copyWith(riskPercent: '10')).riskPercent, '10');
      expect(
        _errors(_long.copyWith(riskPercent: '10.001'))[PlanField.riskPercent],
        PlanFieldError.range,
      );
      expect(
        _errors(_long.copyWith(riskPercent: '0.05'))[PlanField.riskPercent],
        PlanFieldError.range,
      );
      expect(
        _errors(_long.copyWith(riskPercent: '1.2345'))[PlanField.riskPercent],
        PlanFieldError.number,
      );
    });

    test('BR-69: the deviation limit is above 0 and at most 0.75 R', () {
      expect(
        _inputs(_long.copyWith(maxEntryDeviationR: '0.75')).maxEntryDeviationR,
        '0.75',
      );
      for (final value in ['0', '0.76']) {
        expect(
          _errors(
            _long.copyWith(maxEntryDeviationR: value),
          )[PlanField.maxEntryDeviationR],
          PlanFieldError.deviation,
        );
      }
    });

    test('Futures leverage is a whole number from 1; empty is 1x; Spot '
        'sends none', () {
      final futures = _long.copyWith(market: Market.futures);
      expect(_inputs(futures.copyWith(leverage: '20')).leverage, 20);
      expect(_inputs(futures).leverage, isNull);
      for (final value in ['0', '2.5', 'x']) {
        expect(
          _errors(futures.copyWith(leverage: value))[PlanField.leverage],
          PlanFieldError.leverage,
        );
      }
      expect(_inputs(_long.copyWith(leverage: '20')).leverage, isNull);
    });

    test('the expiry must be in the future; the note at most 1000', () {
      expect(
        _errors(_long.copyWith(expiresAt: _now))[PlanField.expiresAt],
        PlanFieldError.future,
      );
      final later = _now.add(const Duration(days: 2));
      expect(_inputs(_long.copyWith(expiresAt: later)).expiresAt, later);
      expect(
        _errors(_long.copyWith(note: 'n' * 1001))[PlanField.note],
        PlanFieldError.tooLong,
      );
      expect(_inputs(_long.copyWith(note: '  ')).note, isNull);
    });

    test('equal inputs are one request', () {
      expect(_inputs(_long), _inputs(_long.copyWith()));
      expect(
        _inputs(_long) == _inputs(_long.copyWith(riskPercent: '2')),
        isFalse,
      );
    });
  });

  test('the server field errors as the form shows them', () {
    expect(
      serverFieldError(PlanField.invalidationPrice, 'MSG16'),
      PlanFieldError.invalidationSide,
    );
    expect(
      serverFieldError(PlanField.entryPrice, 'MSG16'),
      PlanFieldError.stopReached,
    );
    expect(
      serverFieldError(PlanField.takeProfit, 'MSG16'),
      PlanFieldError.levels,
    );
    expect(
      serverFieldError(PlanField.leverage, 'MSG15'),
      PlanFieldError.leverageMax,
    );
    expect(
      serverFieldError(PlanField.riskPercent, 'MSG15'),
      PlanFieldError.range,
    );
    expect(
      serverFieldError(PlanField.stopLoss, 'MSG15'),
      PlanFieldError.positive,
    );
    expect(
      serverFieldError(PlanField.capital, 'MSG01'),
      PlanFieldError.required,
    );
    expect(PlanField.of('capital'), PlanField.capital);
    expect(PlanField.of('quantity'), isNull);
  });

  test('a stored DRAFT fills the form without the scale padding', () {
    final draft = PlanDraft.ofPlan(
      const PlanDetail(
        id: 'd1',
        pairId: 'pair-BTC',
        market: Market.futures,
        direction: PlanDirection.short,
        entryType: 'STOP',
        status: PlanStatus.draft,
        editable: true,
        blocksActivation: false,
        entryPrice: '66800.000000000000',
        stopLoss: '67800.500000000000',
        takeProfit: '64000.000000000000',
        riskPercent: '1.500',
        leverage: 5,
        invalidationPrice: '68500.000000000000',
        maxEntryDeviationR: '0.50000000',
        analysisTimeframe: '4h',
        note: 'Retest',
      ),
    );
    expect(draft.entryType, PlanEntryType.stop);
    expect(draft.entryPrice, '66800');
    expect(draft.stopLoss, '67800.5');
    expect(draft.riskPercent, '1.5');
    expect(draft.leverage, '5');
    expect(draft.invalidationPrice, '68500');
    expect(draft.maxEntryDeviationR, '0.5');
    expect(draft.analysisTimeframe, '4h');
    expect(draft.note, 'Retest');
  });

  test('D-112: the timeframe of the trading style', () {
    expect(timeframeOfStyle('SCALPING'), '15m');
    expect(timeframeOfStyle('DAY'), '1h');
    expect(timeframeOfStyle('SWING'), '4h');
    expect(timeframeOfStyle('POSITION'), '4h');
    expect(timeframeOfStyle(null), '1h');
  });

  test('the expected fill shows only when it differs from the entry', () {
    expect(shownExpectedFill('100.0', '100'), isNull);
    expect(shownExpectedFill('100', '100.3'), '100.3');
    expect(shownExpectedFill(null, null), isNull);
  });
}
