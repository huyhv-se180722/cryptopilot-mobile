import 'package:cryptopilot_mobile/app.dart';
import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:cryptopilot_mobile/core/i18n/app_localizations.dart';
import 'package:cryptopilot_mobile/core/router/app_router.dart';
import 'package:cryptopilot_mobile/core/theme/app_theme.dart';
import 'package:cryptopilot_mobile/features/market/application/market_board.dart';
import 'package:cryptopilot_mobile/features/market/domain/market.dart';
import 'package:cryptopilot_mobile/features/market/presentation/markets_screen.dart';
import 'package:cryptopilot_mobile/features/market/presentation/pair_actions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/chart_fakes.dart';
import '../support/fakes.dart';
import '../support/realtime_fakes.dart';

Map<String, Object?> _tick(String base, String change, String volume) => {
  'market': 'SPOT',
  'symbol': '${base}USDT',
  'sourceTime': '2026-12-07T01:48:10Z',
  'lastPrice': '100',
  'changePercent24h': change,
  'quoteVolume24h': volume,
};

Ticker _ticker(String base, {String? change, String? volume}) => Ticker(
  symbol: '${base}USDT',
  changePercent24h: change,
  quoteVolume24h: volume,
);

void main() {
  group('movers, as the web works them out (market-movers.ts)', () {
    final pairs = [pairOf('BTC', 1), pairOf('ETH', 2), pairOf('SOL', 3)];

    test('the largest rise, the largest fall and the most traded', () {
      final m = boardMovers(pairs, {
        'BTCUSDT': _ticker('BTC', change: '-1.20', volume: '2000000000'),
        'ETHUSDT': _ticker('ETH', change: '5.00', volume: '900000000'),
        'SOLUSDT': _ticker('SOL', change: '-4.37', volume: '400000000'),
      });
      expect(m.gainer?.pair.baseAsset, 'ETH');
      expect(m.gainer?.value, '5.00');
      expect(m.loser?.pair.baseAsset, 'SOL');
      expect(m.volume?.pair.baseAsset, 'BTC');
    });

    test('a calm market has no gainer or no loser; flat is neither', () {
      final m = boardMovers(pairs, {
        'BTCUSDT': _ticker('BTC', change: '0.00', volume: '1'),
        'ETHUSDT': _ticker('ETH', change: '-2.10'),
        'SOLUSDT': _ticker('SOL', change: '-0.50'),
      });
      expect(m.gainer, isNull);
      expect(m.loser?.pair.baseAsset, 'ETH');
    });

    test('pairs without a ticker or a figure are left out, decimals compared '
        'exactly', () {
      final m = boardMovers(pairs, {
        'BTCUSDT': _ticker('BTC', change: '10.000000000001'),
        'ETHUSDT': _ticker('ETH', change: '10.000000000002', volume: 'x'),
      });
      expect(m.gainer?.pair.baseAsset, 'ETH');
      expect(m.loser, isNull);
      expect(m.volume, isNull);
      expect(boardMovers(const [], const {}).gainer, isNull);
    });
  });

  group('SCR-09 board in v4 (T-167 P3.2)', () {
    late FakeTransport transport;
    late FakeMarketApi api;

    Future<void> pump(
      WidgetTester tester, {
      Brightness brightness = Brightness.light,
      List<MarketPair>? spot,
    }) async {
      transport = FakeTransport();
      api = FakeMarketApi();
      if (spot != null) api.pairsBy[Market.spot] = spot;
      await tester.pumpWidget(
        ProviderScope(
          overrides: baseOverrides(
            store: MemoryTokenStore(),
            tokens: FakeAuthTokenApi(),
            transport: transport,
            market: api,
          ),
          retry: (_, _) => null,
          child: MaterialApp(
            theme: appTheme(brightness),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const MarketsScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      transport.last.onConnected();
      await tester.pump();
      transport.last.push('/topic/overview.SPOT', {
        'market': 'SPOT',
        'serverTime': '2026-12-07T01:48:10Z',
        'tickers': [
          _tick('BTC', '-1.20', '2020233955.09'),
          _tick('ETH', '5.00', '900000000'),
          _tick('SOL', '-4.37', '400000000'),
        ],
      });
      await tester.pump();
      await tester.pump();
    }

    Future<void> unmount(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 31));
    }

    String richText(WidgetTester tester, Key key) => tester
        .widgetList<RichText>(
          find.descendant(of: find.byKey(key), matching: find.byType(RichText)),
        )
        .map((t) => t.text.toPlainText())
        .join(' | ');

    testWidgets('the Spot movers: gainer, loser and most traded', (
      tester,
    ) async {
      await pump(tester);
      expect(find.byKey(const Key('market-movers')), findsOneWidget);
      expect(
        richText(tester, const Key('mover-gainer')),
        contains('ETH +5.00%'),
      );
      expect(
        richText(tester, const Key('mover-loser')),
        contains('SOL −4.37%'),
      );
      expect(
        richText(tester, const Key('mover-volume')),
        contains('BTC 2.02B'),
      );
      await unmount(tester);
    });

    testWidgets('a row names the pair and its price at 16 (T-172)', (
      tester,
    ) async {
      await pump(tester);
      final row = find.byKey(const Key('row-spot-BTCUSDT'));
      final sizes = <double?>[];
      for (final element
          in find
              .descendant(of: row, matching: find.byType(RichText))
              .evaluate()) {
        final text = (element.widget as RichText).text;
        text.visitChildren((span) {
          if (span is TextSpan && span.text == 'BTC') {
            sizes.add(span.style?.fontSize);
          }
          return true;
        });
        if (text.toPlainText().contains(RegExp(r'^[0-9][0-9,]*\.[0-9]+$'))) {
          sizes.add(text.style?.fontSize);
        }
      }
      // The base asset and the price, both 16.
      expect(sizes, [16, 16]);
      await unmount(tester);
    });

    testWidgets('the presets and the header share one order', (tester) async {
      await pump(tester);
      double y(String base) =>
          tester.getTopLeft(find.byKey(Key('row-spot-${base}USDT'))).dy;
      ChoiceChip chip(String id) =>
          tester.widget<ChoiceChip>(find.byKey(Key('preset-$id-spot')));

      expect(chip('top').selected, isTrue);
      await tester.tap(find.byKey(const Key('preset-gainers-spot')));
      await tester.pump();
      expect(y('ETH') < y('BTC') && y('BTC') < y('SOL'), isTrue);
      expect(chip('gainers').selected, isTrue);
      expect(chip('top').selected, isFalse);

      await tester.tap(find.byKey(const Key('preset-losers-spot')));
      await tester.pump();
      expect(y('SOL') < y('BTC') && y('BTC') < y('ETH'), isTrue);
      expect(chip('losers').selected, isTrue);

      // A header sort is none of the presets.
      await tester.tap(find.byKey(const Key('sort-volume-spot')));
      await tester.pump();
      for (final id in ['top', 'gainers', 'losers']) {
        expect(chip(id).selected, isFalse, reason: id);
      }
      await tester.tap(find.byKey(const Key('preset-top-spot')));
      await tester.pump();
      expect(y('BTC') < y('ETH') && y('ETH') < y('SOL'), isTrue);
      await unmount(tester);
    });

    testWidgets('the column heads stay pinned while the list scrolls', (
      tester,
    ) async {
      await pump(
        tester,
        spot: [
          for (var i = 0; i < 30; i++)
            pairOf(i < 3 ? ['BTC', 'ETH', 'SOL'][i] : 'C$i', i),
        ],
      );
      final head = find.byKey(const Key('sort-volume-spot'));
      final before = tester.getTopLeft(head).dy;
      await tester.drag(
        find.byType(CustomScrollView).first,
        const Offset(0, -900),
      );
      await tester.pump();
      final after = tester.getTopLeft(head).dy;
      expect(after, lessThan(before));
      // The market's figures scrolled away above it; the head is still shown.
      expect(
        find.byKey(const Key('market-movers')).hitTestable(),
        findsNothing,
      );
      expect(head.hitTestable(), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('Futures has no movers: its updates carry no 24 h change '
        'unless its trading streams are on', (tester) async {
      await pump(tester);
      await tester.tap(find.text('Futures'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('preset-top-futures')), findsOneWidget);
      expect(find.byKey(const Key('market-movers')), findsNothing);
      await unmount(tester);
    });

    for (final brightness in Brightness.values) {
      testWidgets('360 dp at 130 % text, ${brightness.name}: fits, labelled '
          '48 dp targets, contrast', (tester) async {
        tester.view
          ..physicalSize = const Size(360 * 3, 760 * 3)
          ..devicePixelRatio = 3;
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        final handle = tester.ensureSemantics();
        await pump(tester, brightness: brightness);
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
        await unmount(tester);
      });
    }
  });

  testWidgets('a mover opens its pair analysis (signed in)', (tester) async {
    final transport = FakeTransport();
    await tester.pumpWidget(
      ProviderScope(
        overrides: baseOverrides(
          store: MemoryTokenStore(storedFor('saved')),
          tokens: FakeAuthTokenApi(),
          transport: transport,
          chart: FakeChartSurface(),
        ),
        retry: (_, _) => null,
        child: const CryptoPilotApp(),
      ),
    );
    Future<void> frames() async {
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    await frames();
    transport.last.onConnected();
    final router = ProviderScope.containerOf(
      tester.element(find.byType(CryptoPilotApp)),
    ).read(appRouterProvider);
    router.go('/markets');
    await frames();
    transport.last.push('/topic/overview.SPOT', {
      'market': 'SPOT',
      'serverTime': '2026-12-07T01:48:10Z',
      'tickers': [_tick('ETH', '5.00', '9'), _tick('BTC', '-1.00', '1')],
    });
    await frames();
    await tester.tap(find.byKey(const Key('mover-gainer')));
    await frames();
    expect(
      router.routerDelegate.currentConfiguration.last.matchedLocation,
      analysisLocation(Market.spot, 'ETHUSDT'),
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 31));
  });
}
