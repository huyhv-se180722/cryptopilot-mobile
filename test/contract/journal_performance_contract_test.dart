// T-158: the requests of SCR-22 and SCR-23 against backend `origin/develop`
// `0631362b`: JournalController `POST /api/v1/journal`, `PUT
// /api/v1/journal/{id}` (ManualTradeRequest) and PerformanceController
// `/api/v1/journal/performance/{summary,by-coin,by-strategy,by-market,
// equity-curve}` (PerformanceFilterRequest).
import 'package:cryptopilot_mobile/features/journal/data/journal_api.dart';
import 'package:cryptopilot_mobile/features/journal/data/performance_api.dart';
import 'package:cryptopilot_mobile/features/journal/domain/journal.dart';
import 'package:cryptopilot_mobile/features/journal/domain/manual_trade.dart';
import 'package:cryptopilot_mobile/features/journal/domain/performance.dart';
import 'package:cryptopilot_mobile/features/market/domain/market.dart';
import 'package:cryptopilot_mobile/features/plans/domain/plan.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/contract.dart';

Map<String, Object?> _detail({String status = 'CLOSED'}) => {
  'id': 'm1',
  'planId': null,
  'strategyId': null,
  'strategyName': null,
  'pairId': 'pair-btc',
  'market': 'FUTURES',
  'direction': 'SHORT',
  'source': 'MANUAL',
  'status': status,
  'leverage': 10,
  'entryPrice': '67000.000000000000',
  'quantity': '0.020000000000',
  'entryTime': '2026-12-01T03:00:00Z',
  'exitPrice': status == 'CLOSED' ? '66000.000000000000' : null,
  'exitTime': status == 'CLOSED' ? '2026-12-02T03:00:00Z' : null,
  'closeReason': status == 'CLOSED' ? 'MANUAL' : null,
  'realizedPnl': status == 'CLOSED' ? '20.000000000000' : null,
  'feeAmount': '0.80000000',
  'fundingFeeAmount': '-0.10000000',
  'netPnl': status == 'CLOSED' ? '19.100000000000' : null,
  'provisional': false,
  'setupDescription': 'Range top',
  'lessonsLearned': null,
  'mistakes': null,
  'chartImageUrl': null,
};

final _input = ManualTradeInput(
  pairId: 'pair-btc',
  market: Market.futures,
  direction: PlanDirection.short,
  leverage: 10,
  entryPrice: '67000',
  quantity: '0.02',
  entryTime: DateTime.utc(2026, 12, 1, 3),
  stopLoss: '67500',
  takeProfit: '65000',
  exitPrice: '66000',
  exitTime: DateTime.utc(2026, 12, 2, 3),
  feeAmount: '0.8',
  fundingFeeAmount: '-0.1',
  strategyId: 's1',
  setupDescription: 'Range top',
);

const _sent = {
  'pairId': 'pair-btc',
  'market': 'FUTURES',
  'direction': 'SHORT',
  'leverage': 10,
  'entryPrice': '67000',
  'quantity': '0.02',
  'entryTime': '2026-12-01T03:00:00.000Z',
  'stopLoss': '67500',
  'takeProfit': '65000',
  'exitPrice': '66000',
  'exitTime': '2026-12-02T03:00:00.000Z',
  'feeAmount': '0.8',
  'fundingFeeAmount': '-0.1',
  'strategyId': 's1',
  'setupDescription': 'Range top',
  'lessonsLearned': null,
  'mistakes': null,
};

const _filter = PerformanceFilter(
  from: '2026-11-07',
  to: '2026-12-07',
  market: Market.spot,
  source: PerformanceSource.all,
  pairId: 'pair-btc',
  strategyId: 's1',
);

const _query = {
  'from': '2026-11-07',
  'to': '2026-12-07',
  'market': 'SPOT',
  'source': 'ALL',
  'pairId': 'pair-btc',
  'strategyId': 's1',
};

void main() {
  late Contract c;

  setUp(() => c = Contract());

  group('journal list', () {
    test('sends the business days as they are, `to` the first day not '
        'counted (T-164)', () async {
      expectRequest(
        await c.sent(
          () => DioJournalApi(c.dio).list(
            filter: const JournalFilter(source: TradeSource.manual),
            from: DateTime(2026, 11, 8),
            to: DateTime(2026, 12, 8),
          ),
          body: {'items': <Object?>[], 'page': 1, 'pageSize': 20, 'total': 0},
        ),
        'GET',
        'journal',
        query: {
          'source': 'MANUAL',
          'from': '2026-11-08',
          'to': '2026-12-08',
          'page': 1,
          'pageSize': 20,
        },
      );
    });
  });

  group('manual trade', () {
    test(
      'record sends every field, nulls included; the trade is read',
      () async {
        late JournalDetail saved;
        final request = await c.sent(
          () async => saved = await DioJournalApi(c.dio).record(_input),
          status: 201,
          body: _detail(),
        );
        expectRequest(request, 'POST', 'journal', data: _sent);
        expect(saved.entry.source, TradeSource.manual);
        expect(saved.entry.status, PositionState.closed);
      },
    );

    test('edit replaces the trade by id', () async {
      expectRequest(
        await c.sent(
          () => DioJournalApi(c.dio).edit('m 1', _input),
          body: _detail(status: 'OPEN'),
        ),
        'PUT',
        'journal/m%201',
        data: _sent,
      );
    });

    test('a trade body of the wrong shape is refused', () async {
      await c.rejected(() => DioJournalApi(c.dio).record(_input));
    });

    test(
      'a field refusal keeps MSG16; a SIMULATED trade keeps MSG43',
      () async {
        await c.refused(
          () => DioJournalApi(c.dio).record(_input),
          status: 400,
          code: 'VALIDATION_FAILED',
          messageCode: 'MSG16',
        );
        await c.refused(
          () => DioJournalApi(c.dio).edit('j1', _input),
          status: 409,
          code: 'DATA_CONFLICT',
          messageCode: 'MSG43',
        );
      },
    );
  });

  group('performance', () {
    test('summary sends the filters and reads the advanced metrics', () async {
      late PerformanceSummary summary;
      final request = await c.sent(
        () async => summary = await DioPerformanceApi(c.dio).summary(_filter),
        body: {
          'from': '2026-11-07',
          'to': '2026-12-07',
          'trades': 12,
          'wins': 7,
          'losses': 4,
          'breakeven': 1,
          'winRate': '0.636364',
          'totalNetPnl': '123.45000000',
          'provisionalTrades': 2,
          'totalFees': '8.20000000',
          'totalFunding': '-1.10000000',
          'advanced': {
            'averageWin': '30.10',
            'averageLoss': '-20.05',
            'profitFactor': '2.63',
            'averagePlannedRiskReward': '2.10',
            'averageRealizedR': '0.84',
            'tradesWithR': 10,
            'largestWin': '80.00',
            'largestLoss': '-40.00',
            'maxConsecutiveLosses': 3,
            'maxDrawdown': '62.50',
            'averageEntryDeviationR': '0.05',
            'costOfLateEntryR': '0.12',
            'averageMaeR': '-0.40',
            'averageMfeR': '1.30',
          },
        },
      );
      expectRequest(
        request,
        'GET',
        'journal/performance/summary',
        query: _query,
      );
      expect(summary.breakeven, 1);
      expect(summary.provisionalTrades, 2);
      expect(summary.from, DateTime(2026, 11, 7));
      expect(summary.advanced?.maxConsecutiveLosses, 3);
      expect(summary.advanced?.maxDrawdown, '62.50');
      expect(summary.advanced?.averageMfeR, '1.30');
    });

    test('summary without the advanced metrics (not in the plan)', () async {
      late PerformanceSummary summary;
      await c.sent(
        () async => summary = await DioPerformanceApi(c.dio).summary(),
        body: {
          'trades': 0,
          'wins': 0,
          'losses': 0,
          'breakeven': 0,
          'winRate': null,
          'totalNetPnl': '0',
          'provisionalTrades': 0,
          'totalFees': '0',
          'totalFunding': '0',
          'advanced': null,
        },
      );
      expect(summary.advanced, isNull);
      expect(summary.winRate, isNull);
    });

    test(
      'each breakdown reads its path; a strategy row may have no key',
      () async {
        for (final group in PerformanceGroup.values) {
          late List<PerformanceRow> rows;
          final request = await c.sent(
            () async =>
                rows = await DioPerformanceApi(c.dio).breakdown(group, _filter),
            body: [
              {
                'key': null,
                'label': 'Unassigned',
                'trades': 2,
                'wins': 1,
                'losses': 1,
                'breakeven': 0,
                'winRate': '0.5',
                'netPnl': '-3.10',
                'profitFactor': null,
                'averageRealizedR': null,
              },
            ],
          );
          expectRequest(
            request,
            'GET',
            'journal/performance/${group.path}',
            query: _query,
          );
          expect(rows.single.key, isNull);
          expect(rows.single.netPnl, '-3.10');
        }
      },
    );

    test('the equity curve reads days and cumulative net P/L', () async {
      late List<EquityPoint> curve;
      final request = await c.sent(
        () async => curve = await DioPerformanceApi(c.dio).equityCurve(_filter),
        body: [
          {
            'day': '2026-11-08',
            'trades': 2,
            'netPnl': '12.5',
            'cumulativeNetPnl': '12.5',
          },
        ],
      );
      expectRequest(
        request,
        'GET',
        'journal/performance/equity-curve',
        query: _query,
      );
      expect(curve.single.day, DateTime(2026, 11, 8));
    });

    test('bodies of the wrong shape are refused', () async {
      await c.rejected(
        () =>
            DioPerformanceApi(c.dio).breakdown(PerformanceGroup.coin, _filter),
      );
      await c.rejected(
        () => DioPerformanceApi(c.dio).equityCurve(_filter),
        body: [
          {
            'day': '08/11/2026',
            'trades': 1,
            'netPnl': '1',
            'cumulativeNetPnl': '1',
          },
        ],
      );
      await c.rejected(
        () => DioPerformanceApi(c.dio).summary(),
        body: {
          'trades': 1,
          'wins': 1,
          'losses': 0,
          'totalNetPnl': '1',
          'advanced': {'maxConsecutiveLosses': 'many'},
        },
      );
    });

    test('a breakdown outside the plan keeps MSG29', () async {
      await c.refused(
        () => DioPerformanceApi(
          c.dio,
        ).breakdown(PerformanceGroup.strategy, _filter),
        status: 403,
        code: 'PLAN_FEATURE_NOT_INCLUDED',
        messageCode: 'MSG29',
      );
    });
  });
}
