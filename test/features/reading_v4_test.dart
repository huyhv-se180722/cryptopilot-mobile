import 'package:cryptopilot_mobile/app.dart';
import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:cryptopilot_mobile/core/router/app_router.dart';
import 'package:cryptopilot_mobile/core/settings/settings.dart';
import 'package:cryptopilot_mobile/features/ai/data/ai_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/ai_fakes.dart';
import '../support/fakes.dart';
import '../support/realtime_fakes.dart';

/// T-167 P8.2: Community, News, AI and Academy in visual language v4.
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
        overrides: [
          ...baseOverrides(
            store: MemoryTokenStore(storedFor('saved')),
            tokens: FakeAuthTokenApi(),
            transport: transport,
            settings: settings,
            locale: locale,
          ),
          aiApiProvider.overrideWithValue(FakeAiApi()),
        ],
        retry: (_, _) => null,
        child: const CryptoPilotApp(),
      ),
    );
    await frames(tester);
    transport.last.onConnected();
    ProviderScope.containerOf(
      tester.element(find.byType(CryptoPilotApp)),
    ).read(appRouterProvider).go(route);
    await frames(tester);
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 31));
  }

  testWidgets('the community feed opens with its posts', (tester) async {
    await open(tester, '/community');
    expect(find.byKey(const Key('post-p1')), findsOneWidget);
    await unmount(tester);
  });

  for (final route in [
    '/community',
    '/community/p1',
    '/community/new',
    '/news',
    '/news/a1',
    '/ai',
    '/academy',
    '/academy/glossary',
    '/academy/lesson/lesson-1',
  ]) {
    for (final locale in ['en', 'vi']) {
      for (final brightness in Brightness.values) {
        testWidgets('${route.substring(1)}, 360 dp at 130 % text, $locale, '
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
