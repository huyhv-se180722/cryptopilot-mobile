import 'package:cryptopilot_mobile/app.dart';
import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:cryptopilot_mobile/core/router/app_router.dart';
import 'package:cryptopilot_mobile/core/settings/settings.dart';
import 'package:cryptopilot_mobile/core/widgets/section_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

/// T-167 P8.1: Account, Profile and Notifications in visual language v4.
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
    final settings = MemorySettingsStore()
      ..values['theme_mode'] = brightness == Brightness.dark ? 'dark' : 'light';
    await tester.pumpWidget(
      ProviderScope(
        overrides: baseOverrides(
          store: MemoryTokenStore(storedFor('saved')),
          tokens: FakeAuthTokenApi(),
          settings: settings,
          locale: locale,
        ),
        retry: (_, _) => null,
        child: const CryptoPilotApp(),
      ),
    );
    await frames(tester);
    ProviderScope.containerOf(
      tester.element(find.byType(CryptoPilotApp)),
    ).read(appRouterProvider).go(route);
    await frames(tester);
  }

  testWidgets('Account: its groups between bands, under their labels', (
    tester,
  ) async {
    await open(tester, '/account');
    expect(find.byType(SectionBand), findsWidgets);
    expect(find.text('APPEARANCE'), findsOneWidget);
  });

  testWidgets('Notifications: the dot only on an unread row', (tester) async {
    await open(tester, '/notifications');
    expect(find.byKey(const Key('notification-n1')), findsOneWidget);
    final dots = find.byWidgetPredicate(
      (w) =>
          w is Container &&
          w.decoration is BoxDecoration &&
          (w.decoration! as BoxDecoration).shape == BoxShape.circle &&
          w.constraints?.maxWidth == 8,
    );
    expect(
      dots.evaluate().length,
      find
          .byWidgetPredicate(
            (w) =>
                w.key is ValueKey<String> &&
                (w.key! as ValueKey<String>).value.startsWith('unread-dot-'),
          )
          .evaluate()
          .length,
    );
  });

  for (final route in ['/account', '/profile', '/notifications']) {
    for (final locale in ['en', 'vi']) {
      for (final brightness in Brightness.values) {
        testWidgets('${route.substring(1)}, 360 dp at 130 % text, $locale, '
            '${brightness.name}: fits with labelled 48 dp targets and '
            'readable text', (tester) async {
          tester.view
            ..physicalSize = const Size(360 * 3, 800 * 3)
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
        });
      }
    }
  }
}
