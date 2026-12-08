import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:cryptopilot_mobile/core/i18n/app_localizations.dart';
import 'package:cryptopilot_mobile/core/theme/app_theme.dart';
import 'package:cryptopilot_mobile/core/theme/cp_colors.dart';
import 'package:cryptopilot_mobile/features/chart/presentation/chart_screen.dart';
import 'package:cryptopilot_mobile/features/market/domain/candle.dart';
import 'package:cryptopilot_mobile/features/market/domain/market.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/chart_fakes.dart';
import '../support/fakes.dart';
import '../support/realtime_fakes.dart';

/// T-167 P4.2: the Chart screen's timeframe picker as the web's
/// TimeframePicker, in visual language v4.
void main() {
  late FakeMarketApi market;

  setUp(() {
    market = FakeMarketApi()
      ..candlesBy['SPOT BTCUSDT 1h'] = candleRun(500)
      ..chartCandlesBy['SPOT BTCUSDT 3d'] = candleRun(
        200,
        step: const Duration(days: 3),
      );
  });

  Future<void> mount(
    WidgetTester tester, {
    Brightness brightness = Brightness.light,
    Locale locale = const Locale('en'),
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: baseOverrides(
          store: MemoryTokenStore(storedFor('saved')),
          tokens: FakeAuthTokenApi(),
          transport: FakeTransport(),
          market: market,
          drawings: FakeChartDrawingApi(),
          fullChart: FakeChartSurface(),
          locale: locale.languageCode,
        ),
        retry: (_, _) => null,
        child: MaterialApp(
          theme: appTheme(brightness),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ChartScreen(market: Market.spot, symbol: 'BTCUSDT'),
        ),
      ),
    );
    for (var i = 0; i < 8; i++) {
      await tester.pump();
    }
  }

  Text moreLabel(WidgetTester tester) => tester.widget<Text>(
    find.descendant(
      of: find.byKey(const Key('chart-tf-more')),
      matching: find.byType(Text),
    ),
  );

  testWidgets('a timeframe that is not a tab is named, in the primary '
      'colour, on the list button', (tester) async {
    await mount(tester);
    expect(moreLabel(tester).data, 'More timeframes');

    await tester.tap(find.byKey(const Key('chart-tf-more')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('chart-tf-menu-3d')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('chart-tf-menu-3d')));
    await tester.pumpAndSettle();
    expect(moreLabel(tester).data, '3d');
    expect(moreLabel(tester).style?.color, CpColors.light.primary);
    expect(market.chartCandleCalls.last, startsWith('SPOT BTCUSDT 3d'));

    // A tab again: the button goes back to its own name.
    await tester.tap(find.byKey(const Key('chart-tf-1d')));
    await tester.pumpAndSettle();
    expect(moreLabel(tester).data, 'More timeframes');
  });

  testWidgets('Vietnamese names the list as the web does', (tester) async {
    await mount(tester, locale: const Locale('vi'));
    expect(moreLabel(tester).data, 'Khung khác');
  });

  for (final locale in const [Locale('en'), Locale('vi')]) {
    for (final brightness in Brightness.values) {
      testWidgets('360 dp at 130 % text, ${locale.languageCode}, '
          '${brightness.name}: fits with labelled 48 dp targets', (
        tester,
      ) async {
        tester.view
          ..physicalSize = const Size(360 * 3, 760 * 3)
          ..devicePixelRatio = 3;
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        final handle = tester.ensureSemantics();
        await mount(tester, brightness: brightness, locale: locale);
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      });
    }
  }

  test('Spot offers sixteen timeframes, Futures fifteen (no 1s)', () {
    expect(ChartTimeframe.offeredOn(spot: true), hasLength(16));
    expect(ChartTimeframe.offeredOn(spot: false), hasLength(15));
  });
}
