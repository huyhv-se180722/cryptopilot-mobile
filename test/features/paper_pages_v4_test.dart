import 'package:cryptopilot_mobile/app.dart';
import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:cryptopilot_mobile/core/router/app_router.dart';
import 'package:cryptopilot_mobile/core/settings/settings.dart';
import 'package:cryptopilot_mobile/core/theme/cp_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/chart_fakes.dart';
import '../support/fakes.dart';
import '../support/futures_fakes.dart';
import '../support/paper_fakes.dart';
import '../support/realtime_fakes.dart';

/// T-167 P5.2: Assets, the PnL page and History in visual language v4.
void main() {
  Future<void> frames(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> open(
    WidgetTester tester,
    String route, {
    Brightness brightness = Brightness.light,
    String locale = 'en',
  }) async {
    final transport = FakeTransport();
    final settings = MemorySettingsStore()
      ..values['theme_mode'] = brightness == Brightness.dark ? 'dark' : 'light';
    await tester.pumpWidget(
      ProviderScope(
        overrides: baseOverrides(
          store: MemoryTokenStore(storedFor('saved')),
          tokens: FakeAuthTokenApi(),
          transport: transport,
          paper: FakePaperApi(),
          futures: FakeFuturesApi(),
          chart: FakeChartSurface(),
          metricChart: FakeMetricSurface(),
          settings: settings,
          locale: locale,
        ),
        retry: (_, _) => null,
        child: const CryptoPilotApp(),
      ),
    );
    await frames(tester);
    transport.last.onConnected();
    final router = ProviderScope.containerOf(
      tester.element(find.byType(CryptoPilotApp)),
    ).read(appRouterProvider);
    // Assets opens the demo account first; the other pages read it.
    router.go('/assets');
    await frames(tester);
    if (route != '/assets') {
      router.go(route);
      await frames(tester);
    }
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 31));
  }

  testWidgets('Assets: the total is the screen\'s one large figure', (
    tester,
  ) async {
    await open(tester, '/assets');
    final total = tester.widget<Text>(find.byKey(const Key('assets-total')));
    final first = (total.textSpan! as TextSpan).children!.first as TextSpan;
    expect(first.style?.fontSize, CpText.display.fontSize);
    await unmount(tester);
  });

  for (final route in ['/assets', '/assets/pnl', '/assets/history']) {
    for (final locale in ['en', 'vi']) {
      for (final brightness in Brightness.values) {
        testWidgets('$route, 360 dp at 130 % text, $locale, '
            '${brightness.name}: fits with labelled 48 dp targets and '
            'readable text', (tester) async {
          tester.view
            ..physicalSize = const Size(360 * 3, 760 * 3)
            ..devicePixelRatio = 3;
          tester.platformDispatcher.textScaleFactorTestValue = 1.3;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearAllTestValues);
          final handle = tester.ensureSemantics();
          await open(tester, route, brightness: brightness, locale: locale);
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
}
