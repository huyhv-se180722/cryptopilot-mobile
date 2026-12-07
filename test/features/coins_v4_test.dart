import 'package:cryptopilot_mobile/app.dart';
import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:cryptopilot_mobile/core/router/app_router.dart';
import 'package:cryptopilot_mobile/core/settings/settings.dart';
import 'package:cryptopilot_mobile/features/analysis/presentation/analysis_screen.dart';
import 'package:cryptopilot_mobile/features/market/domain/coin_market.dart';
import 'package:cryptopilot_mobile/features/market/domain/market.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';
import '../support/realtime_fakes.dart';

/// T-167 P3.2d: the Coins list as the web's coin-market.ts works it out.
CoinRow _coin(
  String symbol, {
  int? rank,
  bool spot = true,
  bool futures = true,
  String? supply = '1000000',
  String? hourAgo = '100',
}) => CoinRow(
  symbol: symbol,
  name: symbol,
  rank: rank,
  spotSymbol: spot ? '${symbol}USDT' : null,
  futuresSymbol: futures ? '${symbol}USDT' : null,
  circulatingSupply: supply,
  price1hAgo: hourAgo,
  price7dAgo: '100',
  sparkline7d: const [100, 104, 98, 110],
);

Ticker _spot(String symbol, {String? price, String? change, String? volume}) =>
    Ticker(
      symbol: '${symbol}USDT',
      lastPrice: price,
      changePercent24h: change,
      quoteVolume24h: volume,
    );

Ticker _futures(String symbol, {String? mark, String? change}) => Ticker(
  symbol: '${symbol}USDT',
  markPrice: mark,
  changePercent24h: change,
  quoteVolume24h: '777',
);

void main() {
  group('coinView', () {
    test('a Futures-only coin takes the mark price, its change and volume', () {
      final f = coinFigures(
        _coin('XRP', spot: false),
        null,
        _futures('XRP', mark: '2.5', change: '3.10'),
      );
      expect(f.price, '2.5');
      expect(f.change24h, '3.10');
      expect(f.volume24h, '777');
      expect(f.marketCap, '2500000');
    });

    test('the Spot price first; without one, the Futures price, with the '
        'Spot change', () {
      final both = coinFigures(
        _coin('BTC'),
        _spot('BTC', price: '110', change: '5.00', volume: '9'),
        _futures('BTC', mark: '109', change: '4.00'),
      );
      expect(
        (both.price, both.change24h, both.volume24h),
        ('110', '5.00', '9'),
      );
      final noSpotPrice = coinFigures(
        _coin('BTC'),
        _spot('BTC', change: '5.00'),
        _futures('BTC', mark: '109', change: '4.00'),
      );
      expect(noSpotPrice.price, '109');
      expect(noSpotPrice.change24h, '5.00');
      expect(noSpotPrice.volume24h, '777');
    });

    test('no change from a price at or under zero', () {
      final f = coinFigures(
        _coin('BTC', hourAgo: '-1'),
        _spot('BTC', price: '110'),
      );
      expect(f.change1h, isNull);
      expect(f.change7d, '10.00');
    });
  });

  group('sortCoins', () {
    (CoinRow, CoinFigures) row(
      String symbol, {
      int? rank,
      String? cap,
      String? change,
    }) => (
      _coin(symbol, rank: rank),
      CoinFigures(marketCap: cap, change24h: change),
    );

    List<String> symbols(List<(CoinRow, CoinFigures)> rows) => [
      for (final r in rows) r.$1.symbol,
    ];

    test('Top: the live market cap, then rank, then symbol', () {
      final rows = [
        row('C', rank: 1),
        row('B', rank: 2, cap: '100'),
        row('A', rank: 3, cap: '300'),
        row('E'),
        row('D'),
      ];
      expect(symbols(orderCoins(rows)), ['A', 'B', 'C', 'D', 'E']);
    });

    test('Gainers and Losers by the 24 h change, without one last, ties by '
        'market cap', () {
      final rows = [
        row('A', cap: '100', change: '2.00'),
        row('B', cap: '300', change: '2.00'),
        row('C', cap: '200', change: '-1.00'),
        row('D', cap: '900'),
      ];
      expect(symbols(orderCoins(rows, gainers: true)), ['B', 'A', 'C', 'D']);
      expect(symbols(orderCoins(rows, gainers: false)), ['C', 'B', 'A', 'D']);
    });
  });

  group('the Coins tab', () {
    late FakeMarketApi api;
    late FakeTransport transport;

    Future<void> frames(WidgetTester tester) async {
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    Future<void> open(
      WidgetTester tester, {
      Brightness brightness = Brightness.light,
      String locale = 'en',
    }) async {
      transport = FakeTransport();
      final settings = MemorySettingsStore()
        ..values['theme_mode'] = brightness == Brightness.dark
            ? 'dark'
            : 'light';
      await tester.pumpWidget(
        ProviderScope(
          overrides: baseOverrides(
            store: MemoryTokenStore(storedFor('saved')),
            tokens: FakeAuthTokenApi(),
            transport: transport,
            market: api,
            settings: settings,
            locale: locale,
          ),
          retry: (_, _) => null,
          child: const CryptoPilotApp(),
        ),
      );
      await frames(tester);
      transport.last.onConnected();
      ProviderScope.containerOf(
        tester.element(find.byType(CryptoPilotApp)),
      ).read(appRouterProvider).go('/markets');
      await frames(tester);
      // The tab bar scrolls: at 360 dp and large text Coins starts off
      // screen, and a tap there would leave the Spot board shown.
      await tester.ensureVisible(find.byKey(const Key('markets-coins')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('markets-coins')));
      await frames(tester);
      expect(find.byKey(const Key('coins-header')), findsOneWidget);
      for (final (market, ticker) in [
        (
          'SPOT',
          {
            'market': 'SPOT',
            'symbol': 'BTCUSDT',
            'lastPrice': '110',
            'changePercent24h': '5.00',
            'quoteVolume24h': '1000',
          },
        ),
        (
          'FUTURES',
          {
            'market': 'FUTURES',
            'symbol': 'ETHUSDT',
            'markPrice': '95',
            'fundingRate': '0.0001',
          },
        ),
      ]) {
        transport.last.push('/topic/overview.$market', {
          'market': market,
          'serverTime': '2026-12-07T03:00:00Z',
          'tickers': [
            {'sourceTime': '2026-12-07T03:00:00Z', ...ticker},
          ],
        });
      }
      await frames(tester);
    }

    Future<void> unmount(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 31));
    }

    setUp(() {
      api = FakeMarketApi()
        ..overviewValue = MarketOverview(
          asOf: DateTime.utc(2026, 12, 7),
          coins: [
            _coin('BTC', rank: 1),
            // Listed on Futures only.
            _coin('ETH', rank: 2, spot: false),
          ],
        );
    });

    testWidgets('a Futures-only coin shows its mark price and opens its '
        'Futures analysis, as the web', (tester) async {
      await open(tester);
      expect(
        find.descendant(
          of: find.byKey(const Key('coin-ETH')),
          matching: find.text('95.00'),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('coin-ETH')));
      await frames(tester);
      final analysis = tester.widget<AnalysisScreen>(
        find.byType(AnalysisScreen),
      );
      expect((analysis.market, analysis.symbol), (Market.futures, 'ETHUSDT'));
      await unmount(tester);
    });

    for (final locale in ['en', 'vi']) {
      for (final brightness in Brightness.values) {
        testWidgets('360 dp at 130 % text, $locale, ${brightness.name}: '
            'fits with labelled 48 dp targets and readable text', (
          tester,
        ) async {
          tester.view
            ..physicalSize = const Size(360 * 3, 760 * 3)
            ..devicePixelRatio = 3;
          tester.platformDispatcher.textScaleFactorTestValue = 1.3;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearAllTestValues);
          final handle = tester.ensureSemantics();
          await open(tester, brightness: brightness, locale: locale);
          expect(tester.takeException(), isNull);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          handle.dispose();
          await unmount(tester);
        });
      }
    }
  });
}
