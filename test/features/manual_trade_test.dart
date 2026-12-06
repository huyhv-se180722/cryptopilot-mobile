// T-158: the SCR-22 form model, as the web's `manual-trade.ts` (UC-24,
// BR-22, BR-35, BR-40).
import 'package:cryptopilot_mobile/features/journal/domain/journal.dart';
import 'package:cryptopilot_mobile/features/journal/domain/manual_trade.dart';
import 'package:cryptopilot_mobile/features/market/domain/market.dart';
import 'package:cryptopilot_mobile/features/plans/domain/plan.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime.utc(2026, 12, 6, 9);

final _open = ManualDraft(
  pairId: 'pair-BTC',
  entryPrice: '66800',
  quantity: '0.015',
  entryTime: _now.subtract(const Duration(days: 2)),
);

Map<ManualField, ManualError> _errors(ManualDraft draft) =>
    switch (checkManual(draft, _now)) {
      ManualRefused(:final errors) => errors,
      ManualChecked() => const {},
    };

ManualTradeInput _input(ManualDraft draft) =>
    switch (checkManual(draft, _now)) {
      ManualChecked(:final input) => input,
      ManualRefused(:final errors) => throw StateError('refused: $errors'),
    };

void main() {
  test('an open Spot trade: no exit, the empty fields sent as null', () {
    final json = _input(_open).toJson();
    expect(json['market'], 'SPOT');
    expect(json['direction'], 'LONG');
    expect(json['exitPrice'], isNull);
    expect(json['exitTime'], isNull);
    expect(json['leverage'], isNull);
    expect(json['feeAmount'], isNull);
    expect(json['setupDescription'], isNull);
  });

  test('MSG01: pair, entry price, quantity and entry time are required', () {
    expect(_errors(const ManualDraft()), {
      ManualField.pairId: ManualError.required,
      ManualField.entryPrice: ManualError.required,
      ManualField.quantity: ManualError.required,
      ManualField.entryTime: ManualError.required,
    });
  });

  test('prices and the quantity are positive decimals; fees 0 or more; '
      'funding signed on Futures', () {
    expect(
      _errors(_open.copyWith(quantity: '0'))[ManualField.quantity],
      ManualError.positive,
    );
    expect(
      _errors(_open.copyWith(stopLoss: '-1'))[ManualField.stopLoss],
      ManualError.positive,
    );
    expect(_input(_open.copyWith(feeAmount: '0')).feeAmount, '0');
    final futures = _open.copyWith(market: Market.futures);
    expect(
      _input(futures.copyWith(fundingFeeAmount: '-0.25')).fundingFeeAmount,
      '-0.25',
    );
    expect(
      _errors(
        futures.copyWith(fundingFeeAmount: '+x'),
      )[ManualField.fundingFeeAmount],
      ManualError.signed,
    );
    // Funding is Futures only: not sent on Spot.
    expect(
      _input(_open.copyWith(fundingFeeAmount: '1')).fundingFeeAmount,
      isNull,
    );
  });

  test('the exit price and time come together, the exit after the entry and '
      'neither in the future', () {
    expect(_errors(_open.copyWith(exitPrice: '69000')), {
      ManualField.exitTime: ManualError.required,
    });
    expect(
      _errors(
        _open.copyWith(exitTime: _now.subtract(const Duration(hours: 1))),
      ),
      {ManualField.exitPrice: ManualError.required},
    );
    expect(
      _errors(
        _open.copyWith(
          exitPrice: '69000',
          exitTime: _now.subtract(const Duration(days: 3)),
        ),
      ),
      {ManualField.exitTime: ManualError.exitOrder},
    );
    expect(
      _errors(_open.copyWith(entryTime: _now.add(const Duration(minutes: 1)))),
      {ManualField.entryTime: ManualError.future},
    );
    final closed = _input(
      _open.copyWith(
        exitPrice: '69000',
        exitTime: _now.subtract(const Duration(hours: 1)),
      ),
    );
    expect(closed.exitPrice, '69000');
  });

  test('BR-22: the stop loss and take profit on their side of the entry', () {
    expect(_errors(_open.copyWith(stopLoss: '67000')), {
      ManualField.stopLoss: ManualError.side,
    });
    expect(_errors(_open.copyWith(takeProfit: '66000')), {
      ManualField.takeProfit: ManualError.side,
    });
    final short = _open.copyWith(
      market: Market.futures,
      direction: PlanDirection.short,
      stopLoss: '67500',
      takeProfit: '65000',
    );
    expect(_errors(short), isEmpty);
    expect(_errors(short.copyWith(stopLoss: '66000')), {
      ManualField.stopLoss: ManualError.side,
    });
  });

  test('Spot is long only; Futures leverage from 1 to 125', () {
    expect(_errors(_open.copyWith(direction: PlanDirection.short)), {
      ManualField.direction: ManualError.spotShort,
    });
    final futures = _open.copyWith(market: Market.futures);
    expect(_input(futures.copyWith(leverage: '125')).leverage, 125);
    for (final value in ['0', '126', '2.5']) {
      expect(
        _errors(futures.copyWith(leverage: value))[ManualField.leverage],
        ManualError.leverage,
        reason: value,
      );
    }
    expect(_input(_open.copyWith(leverage: '20')).leverage, isNull);
  });

  test('the server field errors as the form shows them', () {
    expect(
      serverManualError(ManualField.direction, 'MSG16'),
      ManualError.spotShort,
    );
    expect(
      serverManualError(ManualField.takeProfit, 'MSG16'),
      ManualError.side,
    );
    expect(serverManualError(ManualField.pairId, 'MSG15'), ManualError.unknown);
    expect(
      serverManualError(ManualField.exitTime, 'MSG15'),
      ManualError.exitOrder,
    );
    expect(serverManualError(ManualField.quantity, 'MSG15'), ManualError.range);
    expect(
      serverManualError(ManualField.mistakes, 'MSG01'),
      ManualError.required,
    );
    expect(ManualField.of('fundingFeeAmount'), ManualField.fundingFeeAmount);
    expect(ManualField.of('capital'), isNull);
  });

  test('the manual trade being edited fills the form without padding', () {
    final draft = ManualDraft.ofDetail(
      JournalDetail(
        entry: JournalEntry(
          id: 'm1',
          strategyId: 's1',
          pairId: 'pair-BTC',
          market: Market.futures,
          direction: PlanDirection.short,
          source: TradeSource.manual,
          status: PositionState.closed,
          leverage: 10,
          entryPrice: '67000.000000000000',
          quantity: '0.020000000000',
          entryTime: DateTime.utc(2026, 12, 1),
          exitPrice: '66000.500000000000',
          exitTime: DateTime.utc(2026, 12, 2),
          feeAmount: '0.80000000',
        ),
        mistakes: 'Late exit',
      ),
    );
    expect(draft.entryPrice, '67000');
    expect(draft.quantity, '0.02');
    expect(draft.exitPrice, '66000.5');
    expect(draft.feeAmount, '0.8');
    expect(draft.leverage, '10');
    expect(draft.strategyId, 's1');
    expect(draft.mistakes, 'Late exit');
  });
}
