import 'package:cryptopilot_mobile/app.dart';
import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:cryptopilot_mobile/core/router/app_router.dart';
import 'package:cryptopilot_mobile/core/settings/settings.dart';
import 'package:cryptopilot_mobile/core/widgets/brand_surfaces.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

/// T-167 P7: the sign-in brand screen, the other auth screens and the
/// subscription pages in visual language v4.
const _signedOut = {'/login', '/register', '/forgot-password'};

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
          store: _signedOut.contains(route)
              ? MemoryTokenStore()
              : MemoryTokenStore(storedFor('saved')),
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

  testWidgets('sign in is the brand screen, on the dark theme even when the '
      'app is light', (tester) async {
    await open(tester, '/login');
    expect(find.byKey(const Key('auth-brand')), findsOneWidget);
    // The large mark and the lettering only: the full logo repeated the
    // mark (owner 2026-12-08).
    final assets = tester
        .widgetList<Image>(
          find.descendant(
            of: find.byKey(const Key('auth-brand')),
            matching: find.byType(Image),
          ),
        )
        .map((image) => (image.image as AssetImage).assetName)
        .toList();
    expect(assets, [
      'assets/brand/mark-dark.png',
      'assets/brand/wordmark-dark.png',
    ]);
    expect(
      Theme.of(tester.element(find.byKey(const Key('login-email')))).brightness,
      Brightness.dark,
    );
  });

  testWidgets('the other auth screens keep the app theme, no brand header', (
    tester,
  ) async {
    await open(tester, '/register');
    expect(find.byKey(const Key('auth-brand')), findsNothing);
  });

  testWidgets('Premium carries the brand gradient outline; Pro a plain one', (
    tester,
  ) async {
    await open(tester, '/subscription');
    const premium = Key('billing-package-PREMIUM_MONTHLY');
    await tester.scrollUntilVisible(
      find.byKey(premium),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.ancestor(
        of: find.byKey(premium),
        matching: find.byType(GradientBorder),
      ),
      findsOneWidget,
    );
    expect(
      find.ancestor(
        of: find.byKey(const Key('billing-package-PRO_MONTHLY')),
        matching: find.byType(GradientBorder),
      ),
      findsNothing,
    );
  });

  for (final route in [
    '/login',
    '/register',
    '/forgot-password',
    '/subscription',
    '/subscription/payments',
  ]) {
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
