// T-161 part A: resetting both demo wallets from Assets and the demo PnL
// page (the web's /trade/pnl), with the paper and Futures APIs faked and the
// metric chart's WebView replaced.
import 'dart:async';

import 'package:cryptopilot_mobile/app.dart';
import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:cryptopilot_mobile/core/errors/api_failure.dart';
import 'package:cryptopilot_mobile/core/errors/api_problem.dart';
import 'package:cryptopilot_mobile/core/router/app_router.dart';
import 'package:cryptopilot_mobile/core/settings/settings.dart';
import 'package:cryptopilot_mobile/features/paper/application/pnl_controllers.dart';
import 'package:cryptopilot_mobile/features/paper/domain/futures_history.dart';
import 'package:cryptopilot_mobile/features/paper/domain/paper.dart';
import 'package:cryptopilot_mobile/features/paper/domain/paper_pnl.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/chart_fakes.dart';
import '../support/fakes.dart';
import '../support/futures_fakes.dart';
import '../support/paper_fakes.dart';
import '../support/realtime_fakes.dart';

FuturesIncome income(String type, String amount) => FuturesIncome(
  typeWire: type,
  income: amount,
  time: DateTime.utc(2026, 11, 5),
  tranId: '$type-$amount',
);

ProblemFailure refusal(
  String code, {
  int status = 409,
  String messageCode = 'MSG43',
  List<String> args = const [],
}) => ProblemFailure(
  ApiProblem(
    status: status,
    code: code,
    messageCode: messageCode,
    messageArgs: args,
  ),
);

void main() {
  group('Futures sums of a period', () {
    test('realized, funding and the rest as fees; transfers and resets '
        'are no PnL', () {
      final sums = FuturesPeriodSums.of([
        income('REALIZED_PNL', '12.5'),
        income('REALIZED_PNL', '-2.5'),
        income('FUNDING_FEE', '-0.75'),
        income('COMMISSION', '-1.2'),
        income('INSURANCE_CLEAR', '-0.3'),
        income('TRANSFER', '500'),
        income('RESET', '-4000'),
      ]);
      expect(sums.realized, '10');
      expect(sums.funding, '-0.75');
      expect(sums.fees, '-1.5');
      expect(sums.net, '7.75');
    });
  });

  late FakeTransport transport;
  late FakePaperApi paper;
  late FakeFuturesApi futures;
  late FakeMetricSurface chart;
  late FakeWebLinks web;

  setUp(() {
    paper = FakePaperApi()
      ..equityAnswer = const PaperEquity(
        totalEquity: '15000.00',
        todayPnl: '-12.50',
        todayPnlPercent: '-0.08',
        spotEquity: '10000.00',
        futuresEquity: '5000.00',
      )
      ..pnlAnswer = const SpotPnl(
        coins: [],
        complete: true,
        totalValue: '10000',
        totalUnrealizedPnl: '25.5',
      );
    futures = FakeFuturesApi()
      ..incomeList = [
        income('REALIZED_PNL', '40'),
        income('FUNDING_FEE', '-1'),
        income('COMMISSION', '-2'),
      ];
    chart = FakeMetricSurface();
    web = FakeWebLinks();
  });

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
    transport = FakeTransport();
    await tester.pumpWidget(
      ProviderScope(
        overrides: baseOverrides(
          store: MemoryTokenStore(storedFor('saved')),
          tokens: FakeAuthTokenApi(),
          transport: transport,
          paper: paper,
          futures: futures,
          metricChart: chart,
          web: web,
          settings: MemorySettingsStore(),
        ),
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
    container.read(appRouterProvider).go('/assets');
    await frames(tester);
    if (location != '/assets') {
      unawaited(container.read(appRouterProvider).push(location));
      await frames(tester);
    }
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 31));
  }

  /// Scrolls [list] until [finder] is built, then fully on screen.
  Future<void> reach(
    WidgetTester tester,
    Finder finder, {
    String list = 'pnl-page',
  }) async {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.descendant(
        of: find.byKey(Key(list)),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.ensureVisible(finder);
    await tester.pump();
  }

  Future<void> openReset(WidgetTester tester) async {
    await open(tester, '/assets');
    await tester.tap(find.byKey(const Key('assets-reset')));
    await frames(tester);
    expect(find.byKey(const Key('reset-sheet')), findsOneWidget);
  }

  group('wallet reset', () {
    testWidgets('the resets left, then one reset reads the wallets again', (
      tester,
    ) async {
      await openReset(tester);
      expect(
        find.text('4 of 5 resets left in this paid period.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('paper-demo-banner')), findsWidgets);
      final before = paper.calls.where((c) => c.startsWith('equity')).length;
      await tester.tap(find.byKey(const Key('reset-submit')));
      await frames(tester);
      expect(paper.calls, contains('reset'));
      expect(find.byKey(const Key('reset-sheet')), findsNothing);
      expect(
        find.text('Both wallets are back to their opening funds.'),
        findsOneWidget,
      );
      // The wallets and the equity were read again.
      expect(
        paper.calls.where((c) => c.startsWith('equity')).length,
        greaterThan(before),
      );
      await unmount(tester);
    });

    testWidgets('FREE: no reset, the way to the plans', (tester) async {
      paper.quota = const ResetQuota(
        tier: 'FREE',
        allowed: 0,
        used: 0,
        remaining: 0,
      );
      await openReset(tester);
      expect(find.byKey(const Key('reset-free')), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('reset-submit')))
            .onPressed,
        isNull,
      );
      await tester.tap(find.byKey(const Key('reset-see-plans')));
      await frames(tester);
      expect(find.byKey(const Key('billing-plans')), findsOneWidget);
      expect(web.opened, isEmpty);
      await unmount(tester);
    });

    testWidgets('no paid period, or every reset used: said, no button', (
      tester,
    ) async {
      paper.quota = const ResetQuota(
        tier: 'PRO',
        allowed: 0,
        used: 0,
        remaining: 0,
      );
      await openReset(tester);
      expect(find.byKey(const Key('reset-no-period')), findsOneWidget);
      await unmount(tester);

      paper.quota = const ResetQuota(
        tier: 'PREMIUM',
        allowed: 10,
        used: 10,
        remaining: 0,
      );
      await openReset(tester);
      expect(
        find.text('Every reset of this paid period is used.'),
        findsOneWidget,
      );
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('reset-submit')))
            .onPressed,
        isNull,
      );
      await unmount(tester);
    });

    testWidgets('a refusal names the wallet; neither wallet changed', (
      tester,
    ) async {
      paper.resetError = refusal('PAPER_RESET_OPEN_ORDERS', args: ['FUTURES']);
      await openReset(tester);
      await tester.tap(find.byKey(const Key('reset-submit')));
      await frames(tester);
      expect(
        find.text(
          'The Futures wallet has working orders. Cancel them first; '
          'neither wallet was reset.',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('reset-sheet')), findsOneWidget);
      await unmount(tester);
    });
  });

  group('PnL page', () {
    testWidgets('the account, today and the Spot coins; the analysis; the '
        'Futures sums of the period', (tester) async {
      paper.analyses['all 30'] = PnlAnalysis(
        scope: PnlScope.all,
        days: 30,
        cumulativePnl: '-12.5',
        maxDrawdown: '40.1',
        maxDrawdownPercent: '0.4',
        complete: false,
        daily: [
          PnlDay(
            date: DateTime.utc(2026, 11, 4),
            pnl: '10.5',
            cumulativePnl: '10.5',
          ),
          PnlDay(
            date: DateTime.utc(2026, 11, 5),
            pnl: '-23',
            cumulativePnl: '-12.5',
          ),
        ],
        trades: const PnlTrades(
          closed: 3,
          wins: 2,
          losses: 1,
          winRate: '66.67',
          totalPnl: '-12.5',
          averageWin: '15.25',
          averageLoss: '-43',
          profitFactor: '0.71',
        ),
      );
      await open(tester, '/assets/pnl');
      expect(find.text('15,000.00 USDT'), findsOneWidget);
      expect(find.text('−12.50 USDT'), findsWidgets);
      expect(find.text('+25.50 USDT'), findsOneWidget);
      expect(paper.calls, contains('analysis all 30'));
      await reach(tester, find.byKey(const Key('pnl-analysis-note')));
      expect(find.text('66.67%'), findsOneWidget);
      expect(find.text('3 closed: 2 won, 1 lost'), findsOneWidget);
      expect(find.textContaining('today is left out'), findsOneWidget);
      // The bars and the running total reach the chart page.
      final drawn = chart.payloads.any(
        (p) => (p['lines']! as List).cast<Map<String, Object?>>().any(
          (l) => l['kind'] == 'histogram',
        ),
      );
      expect(drawn, isTrue);
      await reach(tester, find.byKey(const Key('pnl-futures-net')));
      expect(find.text('+40.00 USDT'), findsOneWidget);
      expect(find.text('Funding −1.00 · fees −2.00 USDT'), findsOneWidget);
      expect(find.text('+37.00 USDT'), findsOneWidget);
      expect(futures.calls.any((c) => c.startsWith('income * *')), isTrue);
      await unmount(tester);
    });

    testWidgets('another period or wallet reads the analysis again', (
      tester,
    ) async {
      await open(tester, '/assets/pnl');
      await tester.tap(find.text('7D'));
      await frames(tester);
      expect(paper.calls, contains('analysis all 7'));
      expect(paper.calls, contains('equity days=7'));
      await reach(tester, find.byKey(const Key('pnl-scope')));
      await tester.tap(
        find.descendant(
          of: find.byKey(const Key('pnl-scope')),
          matching: find.text('Futures'),
        ),
      );
      await frames(tester);
      expect(paper.calls, contains('analysis futures 7'));
      expect(find.byKey(const Key('pnl-no-days')), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('a refused analysis shows its words and Try again', (
      tester,
    ) async {
      paper.analysisError = refusal(
        'RESOURCE_NOT_FOUND',
        status: 404,
        messageCode: 'MSG41',
      );
      await open(tester, '/assets/pnl');
      await reach(tester, find.byKey(const Key('pnl-analysis-failure')));
      expect(find.byKey(const Key('pnl-analysis-failure')), findsOneWidget);
      paper.analysisError = null;
      await tester.tap(
        find.descendant(
          of: find.byKey(const Key('pnl-analysis-failure')),
          matching: find.text('Try again'),
        ),
      );
      await frames(tester);
      expect(find.byKey(const Key('pnl-analysis-failure')), findsNothing);
      await unmount(tester);
    });

    testWidgets('Assets opens the PnL page', (tester) async {
      await open(tester, '/assets');
      await reach(
        tester,
        find.byKey(const Key('assets-open-pnl')),
        list: 'assets-list',
      );
      await tester.tap(find.byKey(const Key('assets-open-pnl')));
      await frames(tester);
      expect(find.byKey(const Key('pnl-page')), findsOneWidget);
      await unmount(tester);
    });
  });

  for (final brightness in Brightness.values) {
    testWidgets('360 dp, ${brightness.name}: the PnL page and the reset '
        'sheet do not overflow', (tester) async {
      tester.view
        ..physicalSize = const Size(360 * 3, 760 * 3)
        ..devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await open(tester, '/assets/pnl', brightness: brightness);
      expect(tester.takeException(), isNull);
      await unmount(tester);
      await openReset(tester);
      expect(tester.takeException(), isNull);
      await unmount(tester);
    });
  }
}
