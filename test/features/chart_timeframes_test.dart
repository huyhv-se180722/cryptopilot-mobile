// T-166: the Chart screen at the sixteen intervals of TR-35 (web TR-F2,
// `fc36b2f`) against MarketController `GET /api/v1/market/{m}/{s}/
// chart-candles` on backend `origin/develop` `0631362b`: the stored four
// from `/candles` and the kline topic, the others from `chart-candles` with
// the forming candle built from `/topic/trades`.
import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:cryptopilot_mobile/core/i18n/app_localizations.dart';
import 'package:cryptopilot_mobile/core/settings/settings.dart';
import 'package:cryptopilot_mobile/core/theme/app_theme.dart';
import 'package:cryptopilot_mobile/features/chart/data/candle_repository.dart';
import 'package:cryptopilot_mobile/features/chart/domain/chart_time.dart';
import 'package:cryptopilot_mobile/core/widgets/underline_tab.dart';
import 'package:cryptopilot_mobile/features/chart/presentation/chart_screen.dart';
import 'package:cryptopilot_mobile/features/market/data/market_api.dart';
import 'package:cryptopilot_mobile/features/market/domain/candle.dart';
import 'package:cryptopilot_mobile/features/market/domain/market.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/chart_fakes.dart';
import '../support/contract.dart';
import '../support/fakes.dart';
import '../support/realtime_fakes.dart';

typedef _Trade = ({String price, String quantity, DateTime time});

_Trade _trade(String price, String quantity, DateTime time) =>
    (price: price, quantity: quantity, time: time);

void main() {
  group('ChartTimeframe', () {
    test('sixteen on Spot, no 1s on Futures; the stored four map to BR-08', () {
      final spot = ChartTimeframe.offeredOn(spot: true);
      expect(spot.map((tf) => tf.wire), [
        '1s', '1m', '3m', '5m', '15m', '30m', '1h', '2h', //
        '4h', '6h', '8h', '12h', '1d', '3d', '1w', '1M',
      ]);
      expect(
        ChartTimeframe.offeredOn(spot: false),
        isNot(contains(ChartTimeframe.s1)),
      );
      expect(ChartTimeframe.offeredOn(spot: false), hasLength(15));
      expect(
        [
          for (final tf in spot)
            if (tf.stored != null) tf.wire,
        ],
        ['15m', '1h', '4h', '1d'],
      );
      expect(ChartTimeframe.ofStored(Timeframe.h4), ChartTimeframe.h4);
      expect(ChartTimeframe.fromWire('1M'), ChartTimeframe.mo1);
      expect(ChartTimeframe.fromWire('2d'), isNull);
    });

    test('candle opens as the exchange builds them, in UTC', () {
      final at = DateTime.utc(2026, 12, 3, 14, 47, 31, 500); // a Thursday
      expect(
        ChartTimeframe.s1.openOf(at),
        DateTime.utc(2026, 12, 3, 14, 47, 31),
      );
      expect(ChartTimeframe.m5.openOf(at), DateTime.utc(2026, 12, 3, 14, 45));
      expect(ChartTimeframe.h2.openOf(at), DateTime.utc(2026, 12, 3, 14));
      expect(ChartTimeframe.h12.openOf(at), DateTime.utc(2026, 12, 3, 12));
      expect(ChartTimeframe.d1.openOf(at), DateTime.utc(2026, 12, 3));
      // 3d counts from the epoch: 2026-12-02 is a multiple of three days.
      final d3 = ChartTimeframe.d3.openOf(at);
      expect(d3.difference(DateTime.utc(1970)).inDays % 3, 0, reason: '$d3');
      expect(at.difference(d3).inDays, lessThan(3));
      expect(
        ChartTimeframe.w1.openOf(at),
        DateTime.utc(2026, 11, 30),
      ); // Monday
      expect(ChartTimeframe.mo1.openOf(at), DateTime.utc(2026, 12));
      // A device time in UTC+7 lands on the same UTC candle.
      expect(
        ChartTimeframe.h1.openOf(DateTime.utc(2026, 12, 3, 14, 5)),
        DateTime.utc(2026, 12, 3, 14),
      );
      expect(
        ChartTimeframe.mo1.nextOpen(DateTime.utc(2026, 12)),
        DateTime.utc(2027),
      );
      expect(
        ChartTimeframe.mo1.nextOpen(DateTime.utc(2027, 1)),
        DateTime.utc(2027, 2),
      );
      expect(
        ChartTimeframe.m3.nextOpen(DateTime.utc(2026, 12, 3, 14, 45)),
        DateTime.utc(2026, 12, 3, 14, 48),
      );
    });

    test('daily and longer candles stay in UTC on the axis', () {
      const vietNam = Duration(hours: 7);
      for (final tf in ChartTimeframe.values) {
        expect(
          chartOffsetOf(tf, vietNam),
          tf.dailyOrLonger ? Duration.zero : vietNam,
          reason: tf.wire,
        );
      }
    });
  });

  group('foldTrades', () {
    final open = DateTime.utc(2026, 12, 3, 14, 45);
    final forming = Candle(
      openTime: open,
      open: '100.00',
      high: '101.00',
      low: '99.00',
      close: '100.50',
      quoteVolume: '1000.00',
      closed: false,
    );
    final earlier = Candle(
      openTime: open.subtract(const Duration(minutes: 5)),
      open: '98.00',
      high: '100.00',
      low: '97.00',
      close: '100.00',
      quoteVolume: '500.00',
    );

    test('a trade of the forming candle moves high, low, close and the '
        'quote volume, in exact decimals', () {
      final list = foldTrades(
        [earlier, forming],
        [
          _trade('101.10', '0.1', open.add(const Duration(minutes: 1))),
          _trade('98.90', '0.3', open.add(const Duration(minutes: 2))),
          _trade('100.20', '1', open.add(const Duration(minutes: 3))),
        ],
        ChartTimeframe.m5,
      );
      final last = list.last;
      expect(list, hasLength(2));
      expect(last.high, '101.10');
      expect(last.low, '98.90');
      expect(last.close, '100.20');
      expect(last.quoteVolume, '1139.98'); // 1000 + 10.11 + 29.67 + 100.2
      expect(last.closed, isFalse);
      expect(last.open, '100.00');
    });

    test('a trade of a later candle closes the forming one and opens the '
        'next at its price; an older trade and a bad number are dropped', () {
      final before = [earlier, forming];
      expect(
        foldTrades(before, [
          _trade('50', '1', open.subtract(const Duration(minutes: 7))),
          _trade('lots', '1', open),
        ], ChartTimeframe.m5),
        same(before),
      );
      final list = foldTrades(before, [
        _trade('102', '0.5', open.add(const Duration(minutes: 6))),
      ], ChartTimeframe.m5);
      expect(list, hasLength(3));
      expect(list[1].closed, isTrue);
      expect(list[1].close, '100.50');
      expect(list.last.openTime, open.add(const Duration(minutes: 5)));
      expect(list.last.open, '102');
      expect(list.last.quoteVolume, '51');
      expect(list.last.closed, isFalse);
    });
  });

  group('contract', () {
    test('chart-candles sends the interval, the limit, the end and whether '
        'the forming candle comes; the page decodes', () async {
      final c = Contract();
      final body = {
        'symbol': 'BTCUSDT',
        'market': 'SPOT',
        'timeframe': '5m',
        'source': 'EXCHANGE',
        'candles': [
          {
            'openTime': '2026-12-03T14:40:00Z',
            'closeTime': '2026-12-03T14:44:59.999Z',
            'open': '100.00',
            'high': '101.00',
            'low': '99.00',
            'close': '100.50',
            'baseVolume': '10',
            'quoteVolume': '1005.00',
            'tradeCount': 42,
            'closed': true,
          },
          {
            'openTime': '2026-12-03T14:45:00Z',
            'closeTime': '2026-12-03T14:49:59.999Z',
            'open': '100.50',
            'high': '100.80',
            'low': '100.40',
            'close': '100.70',
            'baseVolume': '1',
            'quoteVolume': '100.70',
            'tradeCount': null,
            'closed': false,
          },
        ],
      };
      late List<Candle> page;
      expectRequest(
        await c.sent(
          () async => page = await DioMarketApi(
            c.dio,
          ).chartCandles(Market.spot, 'BTCUSDT', ChartTimeframe.m5),
          body: body,
        ),
        'GET',
        'market/spot/BTCUSDT/chart-candles',
        query: {'tf': '5m', 'limit': 500, 'forming': true},
      );
      expect(page, hasLength(2));
      expect(page.last.closed, isFalse);
      expectRequest(
        await c.sent(
          () => DioMarketApi(c.dio).chartCandles(
            Market.futures,
            'ETHUSDT',
            ChartTimeframe.mo1,
            limit: 300,
            to: DateTime.utc(2026, 1),
            forming: false,
          ),
          body: {...body, 'candles': <Object?>[]},
        ),
        'GET',
        'market/futures/ETHUSDT/chart-candles',
        query: {
          'tf': '1M',
          'limit': 300,
          'to': '2026-01-01T00:00:00.000Z',
          'forming': false,
        },
      );
      await c.rejected(
        () => DioMarketApi(
          c.dio,
        ).chartCandles(Market.spot, 'BTCUSDT', ChartTimeframe.m5),
      );
    });
  });

  group('CandleRepository at an unstored interval', () {
    late FakeTransport transport;
    late FakeMarketApi api;
    late MemorySettingsStore settings;
    late ProviderContainer container;
    const key = (market: Market.spot, symbol: 'BTCUSDT', tf: ChartTimeframe.m5);
    const trades = '/topic/trades.SPOT.BTCUSDT';
    final end = DateTime.utc(2026, 11, 7, 6);
    final listeners = ValueNotifier<List<ProviderListenable<Object?>>>([]);

    Future<void> pump(WidgetTester tester) async {
      transport = FakeTransport();
      listeners.value = [candleRepositoryProvider(key)];
      await tester.pumpWidget(
        ProviderScope(
          overrides: baseOverrides(
            store: MemoryTokenStore(storedFor('saved')),
            tokens: FakeAuthTokenApi(),
            transport: transport,
            market: api,
            settings: settings,
          ),
          retry: (_, _) => null,
          child: ValueListenableBuilder(
            valueListenable: listeners,
            builder: (_, watched, _) => Consumer(
              builder: (context, ref, _) {
                for (final provider in watched) {
                  ref.watch(provider);
                }
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      container = ProviderScope.containerOf(
        tester.element(find.byType(Consumer)),
      );
      for (var i = 0; i < 6; i++) {
        await tester.pump();
      }
      transport.last.onConnected();
      await tester.pump();
      await tester.pump();
    }

    Future<void> unmount(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 31));
    }

    Map<String, Object?> push(List<(String, String, DateTime)> list) => {
      'trades': [
        for (final (i, (price, quantity, time)) in list.indexed)
          {
            'id': 1000 + i,
            'price': price,
            'quantity': quantity,
            'time': time.toIso8601String(),
            'buyerMaker': false,
          },
      ],
    };

    setUp(() {
      final closed = candleRun(300, end: end, step: const Duration(minutes: 5));
      api = FakeMarketApi()
        ..chartCandlesBy['SPOT BTCUSDT 5m'] = [
          ...closed,
          Candle(
            openTime: end,
            open: '400.00',
            high: '400.00',
            low: '400.00',
            close: '400.00',
            quoteVolume: '0',
            closed: false,
          ),
        ];
      settings = MemorySettingsStore();
    });

    testWidgets('read from chart-candles with the forming one; trades, not '
        'the kline topic; nothing kept on the device', (tester) async {
      await pump(tester);
      expect(api.chartCandleCalls, ['SPOT BTCUSDT 5m 500 forming']);
      expect(api.candleCalls, isEmpty);
      expect(transport.last.subscriptions.keys, [trades]);
      final state = container.read(candleRepositoryProvider(key));
      expect(state.candles, hasLength(301));
      expect(state.candles!.last.closed, isFalse);
      expect(
        settings.values.keys.where((k) => k.startsWith('chart.candles')),
        isEmpty,
      );
      await unmount(tester);
    });

    testWidgets('trades are folded in at most every 250 ms; one of the next '
        'candle closes the forming one first', (tester) async {
      await pump(tester);
      final repository = candleRepositoryProvider(key);
      final changes = <(int, bool)>[];
      container.listen(
        repository,
        (_, next) =>
            changes.add((next.candles!.length, next.candles!.last.closed)),
      );
      transport.last.push(
        trades,
        push([('401.00', '1', end.add(const Duration(minutes: 1)))]),
      );
      transport.last.push(
        trades,
        push([('399.50', '2', end.add(const Duration(minutes: 2)))]),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(changes, isEmpty);
      await tester.pump(const Duration(milliseconds: 200));
      var last = container.read(repository).candles!.last;
      expect(last.high, '401.00');
      expect(last.low, '399.50');
      expect(last.close, '399.50');
      expect(last.quoteVolume, '1200');
      expect(changes, [(301, false)]);

      transport.last.push(
        trades,
        push([('402.00', '1', end.add(const Duration(minutes: 5)))]),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(changes.skip(1), [(301, true), (302, false)]);
      last = container.read(repository).candles!.last;
      expect(last.openTime, end.add(const Duration(minutes: 5)));
      expect(container.read(repository).change, CandleChange.update);
      await unmount(tester);
    });

    testWidgets('the page is read again every minute; older candles come '
        'without the forming one', (tester) async {
      await pump(tester);
      await tester.pump(CandleRepository.pageRefresh);
      await tester.pump();
      expect(api.chartCandleCalls, [
        'SPOT BTCUSDT 5m 500 forming',
        'SPOT BTCUSDT 5m 500 forming',
      ]);
      await container.read(candleRepositoryProvider(key).notifier).loadOlder();
      expect(api.chartCandleCalls.last, 'SPOT BTCUSDT 5m 300 to');
      await unmount(tester);
    });
  });

  group('Chart screen', () {
    late FakeChartSurface page;
    late FakeMarketApi market;

    setUp(() {
      page = FakeChartSurface();
      market = FakeMarketApi()
        ..candlesBy['SPOT BTCUSDT 1h'] = candleRun(500)
        ..candlesBy['FUTURES BTCUSDT 1h'] = candleRun(500)
        ..chartCandlesBy['SPOT BTCUSDT 5m'] = candleRun(
          500,
          step: const Duration(minutes: 5),
        );
    });

    Future<void> mount(
      WidgetTester tester,
      Widget home, {
      Brightness brightness = Brightness.light,
    }) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: baseOverrides(
            store: MemoryTokenStore(storedFor('saved')),
            tokens: FakeAuthTokenApi(),
            transport: FakeTransport(),
            market: market,
            drawings: FakeChartDrawingApi(),
            fullChart: page,
          ),
          retry: (_, _) => null,
          child: MaterialApp(
            theme: appTheme(brightness),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: home,
          ),
        ),
      );
      for (var i = 0; i < 8; i++) {
        await tester.pump();
      }
    }

    testWidgets('Spot offers the sixteen; 5m is read from chart-candles and '
        'drawn with its bar width', (tester) async {
      await mount(
        tester,
        const ChartScreen(market: Market.spot, symbol: 'BTCUSDT'),
      );
      // As the web's TimeframePicker (T-167): the common five as tabs, all
      // sixteen in the list beside them.
      for (final tf in ['1m', '15m', '1h', '4h', '1d']) {
        expect(find.byKey(Key('chart-tf-$tf')), findsOneWidget);
      }
      expect(
        tester
            .widget<UnderlineTab>(find.byKey(const Key('chart-tf-1h')))
            .selected,
        isTrue,
      );
      await tester.tap(find.byKey(const Key('chart-tf-more')));
      await tester.pumpAndSettle();
      final labels = tester
          .widgetList<CheckedPopupMenuItem<ChartTimeframe>>(
            find.byType(CheckedPopupMenuItem<ChartTimeframe>),
          )
          .map((item) => (item.child! as Text).data);
      expect(labels, hasLength(16));
      expect(labels.first, '1s');
      expect(labels.last, '1M');

      // The list opens on the chosen 1h; 5m is above it.
      await tester.ensureVisible(find.byKey(const Key('chart-tf-menu-5m')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('chart-tf-menu-5m')));
      await tester.pumpAndSettle();
      for (var i = 0; i < 8; i++) {
        await tester.pump();
      }
      expect(market.chartCandleCalls, contains('SPOT BTCUSDT 5m 500 forming'));
      expect(page.calls, contains('barSeconds 300'));
    });

    testWidgets('Futures has no 1s: a link asking 1s opens at 1m', (
      tester,
    ) async {
      market.chartCandlesBy['FUTURES BTCUSDT 1m'] = candleRun(
        500,
        step: const Duration(minutes: 1),
      );
      await mount(
        tester,
        const ChartScreen(
          market: Market.futures,
          symbol: 'BTCUSDT',
          timeframe: ChartTimeframe.s1,
        ),
      );
      await tester.tap(find.byKey(const Key('chart-tf-more')));
      await tester.pumpAndSettle();
      expect(
        find.byType(CheckedPopupMenuItem<ChartTimeframe>),
        findsNWidgets(15),
      );
      expect(find.text('1s'), findsNothing);
      await tester.tapAt(Offset.zero);
      await tester.pumpAndSettle();
      expect(market.chartCandleCalls, ['FUTURES BTCUSDT 1m 500 forming']);
    });

    for (final brightness in Brightness.values) {
      // The web's picker names a chosen timeframe that is not a tab on its
      // list button (T-167).
      testWidgets('360 dp, ${brightness.name}: the list button names the '
          'chosen 1M', (tester) async {
        tester.view
          ..physicalSize = const Size(360 * 3, 760 * 3)
          ..devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        market.chartCandlesBy['SPOT BTCUSDT 1M'] = candleRun(
          60,
          step: const Duration(days: 30),
        );
        await mount(
          tester,
          const ChartScreen(
            market: Market.spot,
            symbol: 'BTCUSDT',
            timeframe: ChartTimeframe.mo1,
          ),
          brightness: brightness,
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        final chosen = tester.getRect(find.text('1M'));
        expect(chosen.left, greaterThanOrEqualTo(0));
        expect(chosen.right, lessThanOrEqualTo(360));
      });
    }
  });
}
