// T-161 part A: the demo wallet resets (`PaperAccountController`
// `/api/v1/paper/resets`) and the PnL analysis (`PaperPnlController`
// `/api/v1/paper/pnl/analysis`) on backend `origin/develop` `0631362b`,
// and the decoders of `ResetQuotaResponse`, `WalletResetResponse` and
// `PnlAnalysisResponse`.
import 'package:cryptopilot_mobile/core/json/json_read.dart';
import 'package:cryptopilot_mobile/features/paper/data/paper_api.dart';
import 'package:cryptopilot_mobile/features/paper/domain/paper_pnl.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/contract.dart';

Map<String, Object?> quota({
  String tier = 'PRO',
  Object? allowed = 5,
  Object? used = 1,
  Object? remaining = 4,
  Object? periodStart = '2026-12-01T08:00:00Z',
}) => {
  'tier': tier,
  'allowed': allowed,
  'used': used,
  'remaining': remaining,
  'periodStart': periodStart,
};

Map<String, Object?> wallet(String type) => {
  'wallet': type,
  'balances': [
    {
      'asset': 'USDT',
      'free': '10000',
      'locked': '0',
      'total': '10000',
      'usdtValue': '10000',
    },
  ],
  'estimatedUsdt': '10000',
  'complete': true,
};

Map<String, Object?> analysis({
  String market = 'ALL',
  Object? cumulative = '-12.5',
  List<Object?>? daily,
  Map<String, Object?>? trades,
}) => {
  'market': market,
  'days': 30,
  'todayPnl': null,
  'cumulativePnl': cumulative,
  'maxDrawdown': '40.10',
  'maxDrawdownPercent': '0.40',
  'complete': false,
  'daily':
      daily ??
      [
        {'date': '2026-12-05', 'pnl': '10.5', 'cumulativePnl': '10.5'},
        {'date': '2026-12-06', 'pnl': '-23', 'cumulativePnl': '-12.5'},
      ],
  'trades':
      trades ??
      {
        'closed': 3,
        'wins': 2,
        'losses': 1,
        'winRate': '66.67',
        'totalPnl': '-12.5',
        'averageWin': '15.25',
        'averageLoss': '-43',
        'profitFactor': '0.71',
      },
};

void main() {
  late Contract c;
  late DioPaperApi api;

  setUp(() {
    c = Contract();
    api = DioPaperApi(c.dio);
  });

  group('requests', () {
    test('the quota and a reset have no body', () async {
      expectRequest(
        await c.sent(api.resetQuota, body: quota()),
        'GET',
        'paper/resets',
      );
      final reset = await c.sent(
        api.resetWallets,
        body: {
          'spot': wallet('SPOT'),
          'futures': wallet('FUTURES'),
          'quota': quota(used: 2, remaining: 3),
        },
      );
      expectRequest(reset, 'POST', 'paper/resets');
      expect(reset.data, isNull);
    });

    test('the analysis sends the wallet only when one is asked for', () async {
      expectRequest(
        await c.sent(api.pnlAnalysis, body: analysis()),
        'GET',
        'paper/pnl/analysis',
        query: {'days': 30},
      );
      expectRequest(
        await c.sent(
          () => api.pnlAnalysis(scope: PnlScope.futures, days: 7),
          body: analysis(market: 'FUTURES'),
        ),
        'GET',
        'paper/pnl/analysis',
        query: {'market': 'FUTURES', 'days': 7},
      );
    });
  });

  group('refusals keep their code and MSG', () {
    test('every reset refusal', () async {
      for (final (status, code, msg) in [
        (403, 'PLAN_FEATURE_NOT_INCLUDED', 'MSG29'),
        (409, 'PAPER_RESET_OPEN_ORDERS', 'MSG43'),
        (409, 'PAPER_RESET_OPEN_POSITIONS', 'MSG43'),
        (409, 'PAPER_RESET_LIMIT_REACHED', 'MSG27'),
        (409, 'PAPER_RESET_NO_PAID_PERIOD', 'MSG65'),
        (503, 'TRADING_PAUSED', 'MSG63'),
      ]) {
        await c.refused(
          api.resetWallets,
          status: status,
          code: code,
          messageCode: msg,
        );
      }
      await c.refused(
        () => api.pnlAnalysis(days: 14),
        status: 400,
        code: 'VALIDATION_FAILED',
        messageCode: 'MSG01',
      );
    });
  });

  group('decoders', () {
    test('a quota on a paid tier and on FREE', () {
      final pro = decodeResetQuota(quota());
      expect(pro.remaining, 4);
      expect(pro.canReset, isTrue);
      expect(pro.periodStart, DateTime.utc(2026, 12, 1, 8));
      final free = decodeResetQuota(
        quota(
          tier: 'FREE',
          allowed: 0,
          used: 0,
          remaining: 0,
          periodStart: null,
        ),
      );
      expect(free.free, isTrue);
      expect(free.canReset, isFalse);
      final granted = decodeResetQuota(
        quota(allowed: 0, used: 0, remaining: 0, periodStart: null),
      );
      expect(granted.noPaidPeriod, isTrue);
      final usedUp = decodeResetQuota(quota(used: 5, remaining: 0));
      expect(usedUp.usedUp, isTrue);
      expect(usedUp.canReset, isFalse);
    });

    test('a reset returns both wallets and the quota', () {
      final reset = decodeWalletReset({
        'spot': wallet('SPOT'),
        'futures': wallet('FUTURES'),
        'quota': quota(used: 2, remaining: 3),
      });
      expect(reset.quota.remaining, 3);
    });

    test('an analysis keeps its days, nulls and trades', () {
      final a = decodePnlAnalysis(analysis());
      expect(a.scope, PnlScope.all);
      expect(a.todayPnl, isNull);
      expect(a.complete, isFalse);
      expect(a.daily.first.date, DateTime.utc(2026, 12, 5));
      expect(a.daily.last.pnl, '-23');
      expect(a.trades.winRate, '66.67');
      expect(a.trades.profitFactor, '0.71');
      final none = decodePnlAnalysis(
        analysis(
          market: 'SPOT',
          daily: const [],
          trades: {
            'closed': 0,
            'wins': 0,
            'losses': 0,
            'winRate': null,
            'totalPnl': '0',
            'averageWin': null,
            'averageLoss': null,
            'profitFactor': null,
          },
        ),
      );
      expect(none.scope, PnlScope.spot);
      expect(none.trades.winRate, isNull);
    });

    test('bad shapes are refused', () {
      expect(
        () => decodeResetQuota(quota(tier: 'GOLD')),
        throwsA(isA<DecodeException>()),
      );
      expect(
        () => decodeResetQuota(quota(remaining: -1)),
        throwsA(isA<DecodeException>()),
      );
      expect(
        () => decodePnlAnalysis(analysis(market: 'MARGIN')),
        throwsA(isA<DecodeException>()),
      );
      expect(
        () => decodePnlAnalysis(analysis(cumulative: -12.5)),
        throwsA(isA<DecodeException>()),
      );
    });

    test('a refused body shows as MSG43', () async {
      await c.rejected(api.resetQuota);
      await c.rejected(api.pnlAnalysis, body: {'market': 'ALL'});
    });
  });
}
