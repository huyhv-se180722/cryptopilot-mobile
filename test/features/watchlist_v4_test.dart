import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:cryptopilot_mobile/core/i18n/app_localizations.dart';
import 'package:cryptopilot_mobile/core/theme/app_theme.dart';
import 'package:cryptopilot_mobile/core/widgets/change_chip.dart';
import 'package:cryptopilot_mobile/features/watchlist/domain/watchlist.dart';
import 'package:cryptopilot_mobile/features/watchlist/presentation/watchlist_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';
import '../support/realtime_fakes.dart';

void main() {
  late FakeTransport transport;

  Future<void> pump(
    WidgetTester tester, {
    required List<WatchItem> items,
    Brightness brightness = Brightness.light,
    Locale locale = const Locale('en'),
  }) async {
    transport = FakeTransport();
    final api = FakeWatchlistApi()..items = items;
    await tester.pumpWidget(
      ProviderScope(
        overrides: baseOverrides(
          store: MemoryTokenStore(storedFor('saved')),
          tokens: FakeAuthTokenApi(),
          transport: transport,
          watchlist: api,
          locale: locale.languageCode,
        ),
        retry: (_, _) => null,
        child: MaterialApp(
          theme: appTheme(brightness),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const WatchlistView(),
        ),
      ),
    );
    for (var i = 0; i < 6; i++) {
      await tester.pump();
    }
    transport.last.onConnected();
    for (final (market, ticker) in [
      (
        'SPOT',
        {
          'market': 'SPOT',
          'symbol': 'ETHUSDT',
          'lastPrice': '3402.10',
          'changePercent24h': '1.20',
          'quoteVolume24h': '900000000',
        },
      ),
      // A Futures update carrying a 24 h change (its trading streams on,
      // TR-38): the web shows no change for a Futures-only pair.
      (
        'FUTURES',
        {
          'market': 'FUTURES',
          'symbol': 'BTCUSDT',
          'markPrice': '76135.90',
          'changePercent24h': '3.10',
          'fundingRate': '0.0001',
        },
      ),
    ]) {
      transport.last.push('/topic/overview.$market', {
        'market': market,
        'serverTime': '2026-12-07T01:48:10Z',
        'tickers': [
          {'sourceTime': '2026-12-07T01:48:10Z', ...ticker},
        ],
      });
    }
    for (var i = 0; i < 4; i++) {
      await tester.pump();
    }
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 31));
  }

  final items = [
    const WatchItem(
      id: 'watch-BTC',
      pairId: 'pair-BTC',
      symbol: 'BTCUSDT',
      spotListed: false,
      futuresListed: true,
      label: 'Core',
      note: 'Breakout above 80k',
      sortOrder: 0,
      activeAlerts: 2,
    ),
    watchOf('ETH', label: 'Core'),
    watchOf('SOL'),
  ];

  String chipText(WidgetTester tester, String symbol) => tester
      .widget<ChangeChip>(
        find.descendant(
          of: find.byKey(Key('watch-row-$symbol')),
          matching: find.byType(ChangeChip),
        ),
      )
      .text;

  testWidgets('as the web: the note is shown, and a Futures-only pair has '
      'no 24 h change while a Spot one has', (tester) async {
    await pump(tester, items: items);
    expect(find.byKey(const Key('watch-note-BTCUSDT')), findsOneWidget);
    expect(find.text('Breakout above 80k'), findsOneWidget);
    expect(find.byKey(const Key('watch-note-ETHUSDT')), findsNothing);
    expect(chipText(tester, 'BTCUSDT'), '--');
    expect(find.text('+3.10%'), findsNothing);
    expect(chipText(tester, 'ETHUSDT'), '+1.20%');
    // Label groups under their section labels.
    expect(find.text('CORE'), findsOneWidget);
    await unmount(tester);
  });

  for (final locale in const [Locale('en'), Locale('vi')]) {
    for (final brightness in Brightness.values) {
      testWidgets('360 dp at 130 % text, ${locale.languageCode}, '
          '${brightness.name}: fits with labelled 48 dp targets and '
          'readable text', (tester) async {
        tester.view
          ..physicalSize = const Size(360 * 3, 760 * 3)
          ..devicePixelRatio = 3;
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        final handle = tester.ensureSemantics();
        await pump(
          tester,
          items: items,
          brightness: brightness,
          locale: locale,
        );
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
        await unmount(tester);
      });
    }
  }
}
