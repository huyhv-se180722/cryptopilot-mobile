import 'package:cryptopilot_mobile/app.dart';
import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:cryptopilot_mobile/core/router/app_router.dart';
import 'package:cryptopilot_mobile/core/settings/settings.dart';
import 'package:cryptopilot_mobile/core/theme/cp_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';
import '../support/futures_fakes.dart';
import '../support/paper_fakes.dart';
import '../support/realtime_fakes.dart';

/// T-167 P5.1: the Trade tab in visual language v4 (D-168), its share
/// sliders as the web's ShareSlider.
void main() {
  Future<void> frames(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> open(
    WidgetTester tester, {
    bool futures = false,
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
    ).read(appRouterProvider).go(futures ? '/trade?market=futures' : '/trade');
    await frames(tester);
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 31));
  }

  testWidgets('the Spot share slider moves by 1 %, as the web', (tester) async {
    await open(tester);
    expect(
      tester.widget<Slider>(find.byKey(const Key('trade-share'))).divisions,
      100,
    );
    await unmount(tester);
  });

  testWidgets('the Futures share slider moves by 1 %, as the web', (
    tester,
  ) async {
    await open(tester, futures: true);
    expect(find.byKey(const Key('trade-futures')), findsOneWidget);
    expect(
      tester.widget<Slider>(find.byKey(const Key('futures-share'))).divisions,
      100,
    );
    await unmount(tester);
  });

  testWidgets('the demo strip is always there, on the warning tint', (
    tester,
  ) async {
    await open(tester);
    final strip = tester.widget<Container>(
      find.byKey(const Key('paper-demo-banner')),
    );
    expect(strip.color, CpColors.light.warningTint);
    expect(
      find.descendant(
        of: find.byKey(const Key('paper-demo-banner')),
        matching: find.byIcon(Icons.shield_outlined),
      ),
      findsOneWidget,
    );
    await unmount(tester);
  });

  for (final futures in [false, true]) {
    for (final locale in ['en', 'vi']) {
      for (final brightness in Brightness.values) {
        testWidgets('${futures ? 'Futures' : 'Spot'}, 360 dp at 130 % text, '
            '$locale, ${brightness.name}: fits, labelled targets, readable '
            'text (the order book rows stay dense, T-155)', (tester) async {
          tester.view
            ..physicalSize = const Size(360 * 3, 760 * 3)
            ..devicePixelRatio = 3;
          tester.platformDispatcher.textScaleFactorTestValue = 1.3;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearAllTestValues);
          final handle = tester.ensureSemantics();
          await open(
            tester,
            futures: futures,
            brightness: brightness,
            locale: locale,
          );
          expect(tester.takeException(), isNull);
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          handle.dispose();
          await unmount(tester);
        });
      }
    }
  }
}
