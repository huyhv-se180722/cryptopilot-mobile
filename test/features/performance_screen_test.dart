// T-158: SCR-23 Performance in the app (SRS 3.6.3, UC-25; BR-41, BR-42,
// BR-62; MSG29, MSG41): the filters as the web's performance-view.ts, the
// cards for every plan, the curve, metrics and breakdowns when the server
// sent them, else MSG29; from Home and the journal; 360 dp light and dark.
import 'dart:async';

import 'package:cryptopilot_mobile/core/theme/cp_colors.dart';
import 'package:cryptopilot_mobile/app.dart';
import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:cryptopilot_mobile/core/media/media_picker.dart';
import 'package:cryptopilot_mobile/core/router/app_router.dart';
import 'package:cryptopilot_mobile/core/settings/settings.dart';
import 'package:cryptopilot_mobile/features/ai/data/ai_api.dart';
import 'package:cryptopilot_mobile/features/journal/application/performance_controller.dart';
import 'package:cryptopilot_mobile/features/journal/data/journal_api.dart';
import 'package:cryptopilot_mobile/features/journal/domain/performance.dart';
import 'package:cryptopilot_mobile/features/journal/presentation/performance_screen.dart';
import 'package:cryptopilot_mobile/features/market/domain/market.dart';
import 'package:cryptopilot_mobile/features/plans/data/plan_detail_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/ai_fakes.dart';
import '../support/chart_fakes.dart';
import '../support/community_fakes.dart' show FakeMediaPicker;
import '../support/fakes.dart';
import '../support/plans_fakes.dart';
import '../support/realtime_fakes.dart';

const _advanced = PerformanceSummary(
  trades: 8,
  wins: 5,
  losses: 2,
  breakeven: 1,
  winRate: '0.714286',
  totalNetPnl: '123.45000000',
  provisionalTrades: 2,
  totalFees: '8.20000000',
  totalFunding: '-1.10000000',
  advanced: PerformanceAdvanced(
    averageWin: '30.10',
    averageLoss: '-20.05',
    profitFactor: '2.63',
    averagePlannedRiskReward: '2.10',
    averageRealizedR: '0.84',
    tradesWithR: 7,
    largestWin: '80.00',
    largestLoss: '-40.00',
    maxConsecutiveLosses: 3,
    maxDrawdown: '62.50',
    averageEntryDeviationR: '0.05',
    costOfLateEntryR: '0.12',
    averageMaeR: '-0.40',
    averageMfeR: '1.30',
  ),
);

void main() {
  group('filters (performance-view.ts)', () {
    test('the day is UTC+7, the backend zone', () {
      expect(
        businessDay(DateTime.utc(2026, 12, 6, 17, 30)),
        DateTime(2026, 12, 7),
      );
      expect(
        businessDay(DateTime.utc(2026, 12, 6, 16, 59)),
        DateTime(2026, 12, 6),
      );
    });

    test('a preset counts today and sends `from` alone; all time sends no '
        'period; the source is always sent', () {
      final today = DateTime(2026, 12, 7);
      expect(
        const PerformanceView(
          period: PerformancePeriod.days30,
        ).filter(today, withStrategy: true).query,
        {'from': '2026-11-08', 'source': 'SIMULATED'},
      );
      expect(
        const PerformanceView(
          period: PerformancePeriod.days7,
        ).filter(today, withStrategy: true).query['from'],
        '2026-12-01',
      );
      expect(const PerformanceView().filter(today, withStrategy: true).query, {
        'source': 'SIMULATED',
      });
    });

    test('a custom period sends the first day and the day after the last; '
        'the strategy only when asked', () {
      final view = PerformanceView(
        period: PerformancePeriod.custom,
        from: DateTime(2026, 11, 1),
        to: DateTime(2026, 11, 30),
        market: Market.futures,
        source: PerformanceSource.all,
        pairId: 'pair-BTC',
        strategyId: 's1',
      );
      expect(view.filter(DateTime(2026, 12, 7), withStrategy: true).query, {
        'from': '2026-11-01',
        'to': '2026-12-01',
        'market': 'FUTURES',
        'source': 'ALL',
        'pairId': 'pair-BTC',
        'strategyId': 's1',
      });
      expect(
        view
            .filter(DateTime(2026, 12, 7), withStrategy: false)
            .query
            .containsKey('strategyId'),
        isFalse,
      );
    });

    test('the drawdown is how far the cumulative P/L is under its peak', () {
      final points = equityWithDrawdown([
        EquityPoint(
          day: DateTime(2026, 11, 1),
          trades: 1,
          netPnl: '50',
          cumulativeNetPnl: '50',
        ),
        EquityPoint(
          day: DateTime(2026, 11, 2),
          trades: 1,
          netPnl: '-80',
          cumulativeNetPnl: '-30',
        ),
        EquityPoint(
          day: DateTime(2026, 11, 3),
          trades: 1,
          netPnl: '100',
          cumulativeNetPnl: '70',
        ),
      ]);
      expect([for (final p in points) p.$3], ['0', '-80', '0']);
    });
  });

  group('screen', () {
    late FakePerformanceApi performance;
    late FakeWebLinks web;
    late FakeTransport transport;

    Future<void> frames(WidgetTester tester, [int count = 10]) async {
      for (var i = 0; i < count; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    Future<void> open(
      WidgetTester tester,
      String location, {
      Brightness brightness = Brightness.light,
    }) async {
      tester.view.physicalSize = const Size(360, 780) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      transport = FakeTransport();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...baseOverrides(
              store: MemoryTokenStore(storedFor('saved')),
              tokens: FakeAuthTokenApi(),
              transport: transport,
              web: web,
              performance: performance,
              metricChart: FakeMetricSurface(),
            ),
            journalApiProvider.overrideWithValue(FakeJournalApi()),
            planDetailApiProvider.overrideWithValue(FakePlanDetailApi()),
            aiApiProvider.overrideWithValue(FakeAiApi()),
            mediaPickerProvider.overrideWithValue(FakeMediaPicker()),
          ],
          retry: (_, _) => null,
          child: const CryptoPilotApp(),
        ),
      );
      await frames(tester);
      transport.last.onConnected();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(CryptoPilotApp)),
      );
      if (brightness == Brightness.dark) {
        unawaited(
          container.read(themeModeProvider.notifier).select(ThemeMode.dark),
        );
      }
      final router = container.read(appRouterProvider);
      if (location.startsWith('/plans') || location == '/home') {
        router.go(location);
      } else {
        unawaited(router.push(location));
      }
      await frames(tester);
    }

    Future<void> unmount(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 31));
    }

    Finder list() => find.descendant(
      of: find.byKey(const Key('performance')),
      matching: find.byType(Scrollable),
    );

    Future<void> reach(WidgetTester tester, Finder finder) async {
      await tester.scrollUntilVisible(finder, 200, scrollable: list().first);
      await tester.pump();
    }

    setUp(() {
      performance = FakePerformanceApi();
      web = FakeWebLinks();
    });

    testWidgets('Home See all opens it; without the full metrics: the cards '
        'every plan gets and MSG29, no advanced read (BR-62)', (tester) async {
      await open(tester, '/home');
      await tester.scrollUntilVisible(
        find.byKey(const Key('home-performance')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(
        find.descendant(
          of: find.byKey(const Key('home-performance')),
          matching: find.text('See all'),
        ),
      );
      await frames(tester);
      expect(find.byType(PerformanceScreen), findsOneWidget);
      expect(web.opened, isEmpty);
      await reach(tester, find.byKey(const Key('performance-net')));
      expect(find.text('−304.12 USDT'), findsOneWidget);
      expect(find.text('8 · 62.5%'), findsOneWidget);
      await reach(tester, find.byKey(const Key('performance-lock')));
      expect(
        find.text(
          'This feature is available on the PRO plan or higher. '
          'View plans?',
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('performance-plans')));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      // SCR-30 in the app since T-160 (the web before).
      expect(find.byKey(const Key('billing-plans')), findsOneWidget);
      expect(web.opened, isEmpty);
      expect(performance.calls.where((c) => !c.startsWith('summary')), isEmpty);
      await unmount(tester);
    });

    testWidgets('with the full metrics: provisional note, curve, metrics and '
        'breakdowns; another group reads its rows', (tester) async {
      performance.summaryValue = _advanced;
      await open(tester, '/performance');
      expect(find.byKey(const Key('performance-provisional')), findsOneWidget);
      expect(find.text('+123.45 USDT'), findsOneWidget);
      expect(find.text('Wins 5 · Losses 2 · Breakeven 1'), findsOneWidget);
      expect(
        performance.calls,
        containsAll([
          'summary {source: SIMULATED}',
          'equity-curve {source: SIMULATED}',
          'by-coin {source: SIMULATED}',
          'by-strategy {source: SIMULATED}',
        ]),
      );
      await reach(tester, find.byKey(const Key('performance-curve')));
      expect(find.byKey(const Key('performance-curve')), findsOneWidget);
      await reach(tester, find.text('Average MFE'));
      expect(find.text('+1.30 R'), findsOneWidget);
      await reach(tester, find.byKey(const Key('performance-row-pair-BTC')));
      expect(find.text('BTCUSDT'), findsOneWidget);
      expect(find.text('+120.50 USDT'), findsOneWidget);

      await reach(tester, find.byKey(const Key('performance-group')));
      await tester.tap(find.text('By market'));
      await frames(tester, 4);
      expect(performance.calls.last, 'by-market {source: SIMULATED}');
      await unmount(tester);
    });

    testWidgets('the average realized R is signed, − for a loss (release '
        'check 2026-12-08)', (tester) async {
      performance.summaryValue = _advanced;
      await open(tester, '/performance');
      expect(find.textContaining('Average realized R +0.84'), findsOneWidget);
      await reach(tester, find.byKey(const Key('performance-row-pair-ETH')));
      expect(find.textContaining('avg R −0.60'), findsOneWidget);
      expect(find.textContaining('avg R -0.60'), findsNothing);
      await unmount(tester);
    });

    testWidgets('the max drawdown is a plain amount, neither gain nor loss', (
      tester,
    ) async {
      // Backend `PerformanceAdvancedResponse`: a positive amount below the
      // peak; the device showed it as a green "+" gain.
      performance.summaryValue = _advanced;
      await open(tester, '/performance');
      await reach(tester, find.byKey(const Key('performance-drawdown')));
      final value = tester.widget<Text>(
        find.byKey(const Key('performance-drawdown')),
      );
      expect(value.data, '62.50 USDT');
      final cp = tester
          .element(find.byKey(const Key('performance-drawdown')))
          .cp;
      expect(value.style?.color, isNot(anyOf(cp.positive, cp.negative)));
      await reach(tester, find.text('Average MFE'));
      expect(find.text('62.50 USDT'), findsWidgets);
      expect(find.textContaining('+62.50'), findsNothing);
      expect(find.textContaining('−62.50'), findsNothing);
      await unmount(tester);
    });

    testWidgets('a period and a source read everything again', (tester) async {
      await open(tester, '/performance');
      performance.calls.clear();
      await tester.tap(find.byKey(const Key('performance-period-days30')));
      await frames(tester, 4);
      expect(performance.calls.single, startsWith('summary {from: '));
      await tester.tap(find.byKey(const Key('performance-source')));
      await frames(tester, 4);
      await tester.tap(find.text('All sources').last);
      await frames(tester, 4);
      expect(performance.calls.last, contains('source: ALL'));
      await unmount(tester);
    });

    testWidgets('no closed trade: MSG41', (tester) async {
      performance.summaryValue = const PerformanceSummary(
        trades: 0,
        wins: 0,
        losses: 0,
        totalNetPnl: '0',
      );
      await open(tester, '/performance');
      expect(find.byKey(const Key('performance-empty')), findsOneWidget);
      expect(find.text('No results found.'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('a failed read: the reason and a retry', (tester) async {
      performance.error = problem(503, 'SERVICE_UNAVAILABLE', 'MSG43');
      await open(tester, '/performance');
      expect(find.byKey(const Key('performance-failure')), findsOneWidget);
      performance.error = null;
      await tester.tap(find.text('Try again'));
      await frames(tester, 4);
      expect(find.byKey(const Key('performance-net')), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('an advanced read refused with MSG29 locks it', (tester) async {
      performance.summaryValue = _advanced;
      performance.breakdownError = problem(
        403,
        'PLAN_FEATURE_NOT_INCLUDED',
        'MSG29',
        args: ['PRO'],
      );
      await open(tester, '/performance');
      await reach(tester, find.byKey(const Key('performance-lock')));
      expect(find.byKey(const Key('performance-lock')), findsOneWidget);
      expect(find.byKey(const Key('performance-breakdowns')), findsNothing);
      await unmount(tester);
    });

    testWidgets('the journal opens it, and it opens the journal', (
      tester,
    ) async {
      await open(tester, '/plans?tab=journal');
      await tester.tap(find.byKey(const Key('journal-performance')));
      await frames(tester);
      expect(find.byType(PerformanceScreen), findsOneWidget);
      await tester.tap(find.byKey(const Key('performance-journal')));
      await frames(tester);
      expect(find.byType(PerformanceScreen), findsNothing);
      expect(find.byKey(const Key('journal-record')), findsOneWidget);
      await unmount(tester);
    });

    for (final brightness in Brightness.values) {
      testWidgets('360 dp, ${brightness.name}: everything fits', (
        tester,
      ) async {
        performance.summaryValue = _advanced;
        await open(tester, '/performance', brightness: brightness);
        await tester.tap(find.byKey(const Key('performance-period-custom')));
        await frames(tester, 4);
        await reach(tester, find.byKey(const Key('performance-breakdowns')));
        await tester.scrollUntilVisible(
          find.byKey(const Key('performance-row-pair-ETH')),
          200,
          scrollable: list().first,
        );
        expect(tester.takeException(), isNull);
        expect(
          Theme.of(tester.element(find.byType(PerformanceScreen))).brightness,
          brightness,
        );
        await unmount(tester);
      });
    }
  });
}
