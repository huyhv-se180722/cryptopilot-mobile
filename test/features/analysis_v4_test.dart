import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:cryptopilot_mobile/core/i18n/app_localizations.dart';
import 'package:cryptopilot_mobile/core/settings/settings.dart';
import 'package:cryptopilot_mobile/core/theme/app_theme.dart';
import 'package:cryptopilot_mobile/core/theme/cp_colors.dart';
import 'package:cryptopilot_mobile/features/analysis/presentation/analysis_screen.dart';
import 'package:cryptopilot_mobile/features/chart/presentation/chart_surface.dart';
import 'package:cryptopilot_mobile/features/market/domain/market.dart';
import 'package:cryptopilot_mobile/features/market/presentation/pair_actions.dart';
import 'package:cryptopilot_mobile/features/alerts/presentation/alert_sheet.dart';
import 'package:cryptopilot_mobile/features/watchlist/presentation/watchlist_view.dart';
import 'package:cryptopilot_mobile/features/paper/presentation/trade_entry.dart';
import 'package:cryptopilot_mobile/features/ai/presentation/ai_conversations_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import '../support/chart_fakes.dart';
import '../support/fakes.dart';
import '../support/realtime_fakes.dart';

/// T-167 P4.1: SCR-10 / SCR-11 in visual language v4.
void main() {
  late FakeTransport transport;
  late FakeMarketApi market;
  late FakeAnalysisApi analysis;

  setUp(() {
    transport = FakeTransport();
    market = FakeMarketApi()
      ..candlesBy['SPOT BTCUSDT 1h'] = candleRun(500)
      ..candlesBy['FUTURES BTCUSDT 1h'] = candleRun(500);
    analysis = FakeAnalysisApi();
  });

  Future<void> mount(
    WidgetTester tester, {
    Market on = Market.spot,
    Brightness brightness = Brightness.light,
    Locale locale = const Locale('en'),
    List<Override> extra = const [],
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...baseOverrides(
            store: MemoryTokenStore(storedFor('saved')),
            tokens: FakeAuthTokenApi(),
            transport: transport,
            market: market,
            analysis: analysis,
            news: FakeNewsApi(),
            chart: FakeChartSurface(),
            metricChart: FakeMetricSurface(),
            settings: MemorySettingsStore(),
            locale: locale.languageCode,
          ),
          ...extra,
        ],
        retry: (_, _) => null,
        child: MaterialApp(
          theme: appTheme(brightness),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AnalysisScreen(market: on, symbol: 'BTCUSDT'),
        ),
      ),
    );
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 31));
  }

  // The bar as main.dart composes it: watch, alert, trade, ask AI, plan.
  final bar = <Override>[
    pairActionsProvider.overrideWithValue(
      (_, pair) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          WatchToggle(pair: pair),
          const SizedBox(width: 4),
          CreateAlertButton(pair: pair),
          const SizedBox(width: 4),
          TradeDemoButton(pair: pair),
        ],
      ),
    ),
    askAiOnPairProvider.overrideWithValue(askAiOnPair),
  ];

  for (final (width, scale) in [(411.0, 1.0), (360.0, 1.0), (360.0, 1.3)]) {
    testWidgets('the action bar at $width dp and ${(scale * 100).round()} % '
        'text leaves "Create plan" its room, never cut (it read "Cre…" on '
        'a 411 dp phone)', (tester) async {
      tester.view
        ..physicalSize = Size(width * 3, 800 * 3)
        ..devicePixelRatio = 3;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await mount(tester, extra: bar);
      expect(tester.takeException(), isNull);
      final words = find.descendant(
        of: find.byKey(const Key('create-plan')),
        matching: find.text('Create plan'),
      );
      expect(words, findsOneWidget);
      // Never cut: the words sit in a scale-down box.
      expect(
        find.ancestor(of: words, matching: find.byType(FittedBox)),
        findsOneWidget,
      );
      // Room for the words in the app's font (Inter at 14 is about 80 dp,
      // plus 24 of padding); before, a 411 dp phone left it about 37.
      // (The test font draws every letter 1 em wide, so the words' own
      // width here says nothing about the phone.)
      expect(
        tester.getSize(find.byKey(const Key('create-plan'))).width,
        greaterThanOrEqualTo(104),
      );
      expect(find.byKey(const Key('create-alert')), findsOneWidget);
      await unmount(tester);
    });
  }

  test('the chart runs on the screen ground, not on a card surface', () {
    final dark = ChartTheme.of(CpColors.dark);
    expect(
      ChartTheme.of(CpColors.dark.copyWith(surface: const Color(0xFF123456))),
      dark,
    );
    expect(
      ChartTheme.of(CpColors.dark.copyWith(bg: const Color(0xFF123456))).bg,
      isNot(dark.bg),
    );
  });

  testWidgets('the key levels as figures, as the web; a missing one is a '
      'dash', (tester) async {
    await mount(tester);
    expect(
      tester.widget<Text>(find.byKey(const Key('level-resistance'))).data,
      '76,208.25',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('level-support'))).data,
      '75,790.00',
    );
    await unmount(tester);

    analysis.answers['SPOT BTCUSDT 1h'] = {
      ...analysisJson(market: 'SPOT', symbol: 'BTCUSDT'),
      'nearestResistance': null,
    };
    await mount(tester);
    expect(
      tester.widget<Text>(find.byKey(const Key('level-resistance'))).data,
      '--',
    );
    await unmount(tester);
  });

  testWidgets('the score is a ring read as a sentence; the timeframe tabs '
      'say which is chosen', (tester) async {
    final handle = tester.ensureSemantics();
    await mount(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('score-value')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.bySemanticsLabel(RegExp('Setup score 56 out of 100')),
      findsOneWidget,
    );
    final tab = tester.getSemantics(
      find.descendant(
        of: find.byKey(const Key('analysis-timeframes')),
        matching: find.text('1h'),
      ),
    );
    expect(tab, isSemantics(isSelected: true, isButton: true));
    handle.dispose();
    await unmount(tester);
  });

  for (final on in Market.values) {
    for (final locale in const [Locale('en'), Locale('vi')]) {
      for (final brightness in Brightness.values) {
        testWidgets('${on.wire}, 360 dp at 130 % text, ${locale.languageCode}, '
            '${brightness.name}: fits top to bottom with labelled 48 dp '
            'targets and readable text', (tester) async {
          tester.view
            ..physicalSize = const Size(360 * 3, 760 * 3)
            ..devicePixelRatio = 3;
          tester.platformDispatcher.textScaleFactorTestValue = 1.3;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearAllTestValues);
          final handle = tester.ensureSemantics();
          await mount(tester, on: on, brightness: brightness, locale: locale);
          expect(tester.takeException(), isNull);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          await tester.scrollUntilVisible(
            find.byKey(const Key('stats-card')),
            300,
            scrollable: find.byType(Scrollable).first,
          );
          expect(tester.takeException(), isNull);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
          await unmount(tester);
        });
      }
    }
  }
}
