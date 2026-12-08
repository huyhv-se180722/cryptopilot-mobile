import 'package:cryptopilot_mobile/app.dart';
import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:cryptopilot_mobile/core/json/json_read.dart';
import 'package:cryptopilot_mobile/core/router/app_router.dart';
import 'package:cryptopilot_mobile/features/market/domain/market.dart';
import 'package:cryptopilot_mobile/features/market/presentation/pair_actions.dart';
import 'package:cryptopilot_mobile/features/paper/presentation/trade_entry.dart';
import 'package:cryptopilot_mobile/features/plans/data/plan_detail_api.dart';
import 'package:cryptopilot_mobile/features/plans/domain/plan.dart';
import 'package:cryptopilot_mobile/features/plans/domain/plan_detail.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';
import '../support/futures_fakes.dart' show FakeFuturesApi;
import '../support/paper_fakes.dart';
import '../support/plans_fakes.dart';
import '../support/realtime_fakes.dart';

/// T-171 (PR #3, RF-33): a plan carried out with paper orders holds its
/// position on the demo account, and its page opens Trade on the pair, as
/// the web's PlanDetailPage does.
void main() {
  group('decodePlanPosition onDemoAccount', () {
    Map<String, Object?> json([Object? flag]) => {
      'status': 'OPEN',
      'fillPrice': '1',
      'quantity': '1',
      'entryTime': '2026-12-08T00:00:00Z',
      'onDemoAccount': ?flag,
    };

    test('read as sent; absent (an older backend) is false', () {
      expect(decodePlanPosition(json(true)).onDemoAccount, isTrue);
      expect(decodePlanPosition(json(false)).onDemoAccount, isFalse);
      expect(decodePlanPosition(json()).onDemoAccount, isFalse);
    });

    test('anything but a boolean is refused', () {
      expect(
        () => decodePlanPosition(json('yes')),
        throwsA(isA<DecodeException>()),
      );
    });
  });

  late FakeTransport transport;
  late FakePlanDetailApi details;

  Future<void> frames(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> open(
    WidgetTester tester, {
    required bool onDemoAccount,
    bool open = true,
    List<Override> extra = const [],
  }) async {
    transport = FakeTransport();
    details = FakePlanDetailApi();
    details.plans['p2'] = planDetailOf(
      'p2',
      position: positionOf(
        status: open ? PositionState.open : PositionState.closed,
        onDemoAccount: onDemoAccount,
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...baseOverrides(
            store: MemoryTokenStore(storedFor('saved')),
            tokens: FakeAuthTokenApi(),
            transport: transport,
            paper: FakePaperApi(),
            futures: FakeFuturesApi(),
          ),
          planDetailApiProvider.overrideWithValue(details),
          ...extra,
        ],
        retry: (_, _) => null,
        child: const CryptoPilotApp(),
      ),
    );
    await frames(tester);
    transport.last.onConnected();
    await frames(tester);
    ProviderScope.containerOf(
      tester.element(find.byType(CryptoPilotApp)),
    ).read(appRouterProvider).go('/plan/p2');
    await frames(tester);
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 31));
  }

  testWidgets('an open position on the demo account offers Trade on its '
      'pair and market', (tester) async {
    final opened = <MarketPair>[];
    await open(
      tester,
      onDemoAccount: true,
      extra: [
        openTradeOnPairProvider.overrideWithValue(
          (_, _, pair) => opened.add(pair),
        ),
      ],
    );
    final manage = find.byKey(const Key('plan-manage-on-trade'));
    await tester.ensureVisible(manage);
    await tester.pump();
    expect(find.text('Manage on the trading screen'), findsOneWidget);
    await tester.tap(manage);
    await tester.pump();
    expect(opened.single.symbol, 'BTCUSDT');
    expect(opened.single.market, Market.futures);
    await unmount(tester);
  });

  testWidgets('composed as main.dart does, it lands on the Trade tab', (
    tester,
  ) async {
    await open(
      tester,
      onDemoAccount: true,
      extra: [openTradeOnPairProvider.overrideWithValue(openTradeOn)],
    );
    final manage = find.byKey(const Key('plan-manage-on-trade'));
    await tester.ensureVisible(manage);
    await tester.pump();
    await tester.tap(manage);
    await frames(tester);
    final router = ProviderScope.containerOf(
      tester.element(find.byType(CryptoPilotApp)),
    ).read(appRouterProvider);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/trade');
    expect(find.byKey(const Key('trade-futures')), findsOneWidget);
    await unmount(tester);
  });

  for (final (onDemo, isOpen, why) in [
    (false, true, 'a position not on the demo account'),
    (true, false, 'a closed one'),
  ]) {
    testWidgets('no Trade link for $why', (tester) async {
      await open(
        tester,
        onDemoAccount: onDemo,
        open: isOpen,
        extra: [openTradeOnPairProvider.overrideWithValue((_, _, _) {})],
      );
      expect(find.byKey(const Key('plan-position')), findsOneWidget);
      expect(find.byKey(const Key('plan-manage-on-trade')), findsNothing);
      await unmount(tester);
    });
  }
}
