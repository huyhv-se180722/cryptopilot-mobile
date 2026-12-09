import 'package:cryptopilot_mobile/app.dart';
import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:cryptopilot_mobile/core/router/app_router.dart';
import 'package:cryptopilot_mobile/core/settings/settings.dart';
import 'package:cryptopilot_mobile/core/theme/app_theme.dart';
import 'package:cryptopilot_mobile/core/theme/cp_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';
import '../support/realtime_fakes.dart';

/// WCAG contrast ratio of two opaque colours.
double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return ((la > lb ? la : lb) + 0.05) / ((la > lb ? lb : la) + 0.05);
}

/// T-155: the gaps the accessibility guidelines found in T-154. The order
/// book rows and the tick menu stay dense (D-163, FE owner 2026-12-05), so
/// the guideline test skips Trade; the rest of its form is held here.
void main() {
  for (final (name, cp, brightness) in [
    ('light', CpColors.light, Brightness.light),
    ('dark', CpColors.dark, Brightness.dark),
  ]) {
    test(
      '$name: text on a primary fill reaches 4.5:1 and the theme uses it',
      () {
        expect(_contrast(cp.onPrimary, cp.primary), greaterThanOrEqualTo(4.5));
        expect(appTheme(brightness).colorScheme.onPrimary, cp.onPrimary);
      },
    );
  }

  Future<void> frames(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  void atLeast48(WidgetTester tester, Finder finder) {
    expect(finder, findsWidgets);
    final size = tester.getSize(finder.first);
    expect(
      size.height >= 48 && size.width >= 48,
      isTrue,
      reason: '${finder.describeMatch(Plurality.one)}: $size',
    );
  }

  Finder field(String key) => find.descendant(
    of: find.byKey(Key(key)),
    matching: find.byType(TextField),
  );

  testWidgets('360 dp: the Spot and Futures order forms are 48 dp tap '
      'targets (sides, menus, −/+, fields, order button, tabs)', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final transport = FakeTransport();
    await tester.pumpWidget(
      ProviderScope(
        overrides: baseOverrides(
          store: MemoryTokenStore(storedFor('saved')),
          tokens: FakeAuthTokenApi(),
          transport: transport,
          settings: MemorySettingsStore(),
        ),
        retry: (_, _) => null,
        child: const CryptoPilotApp(),
      ),
    );
    await frames(tester);
    transport.last.onConnected();
    ProviderScope.containerOf(
      tester.element(find.byType(CryptoPilotApp)),
    ).read(appRouterProvider).go('/trade');
    await frames(tester);

    for (final key in [
      'trade-side-BUY',
      'trade-side-SELL',
      'trade-kind',
      'trade-tif',
      'trade-minus-price',
      'trade-plus-price',
      'trade-submit',
    ]) {
      atLeast48(tester, find.byKey(Key(key)));
    }
    atLeast48(tester, field('trade-field-price'));
    for (final tab in ['Futures', 'Open orders']) {
      atLeast48(
        tester,
        find.ancestor(
          of: find.textContaining(tab),
          matching: find.byType(InkWell),
        ),
      );
    }

    await tester.tap(find.text('Futures'));
    await frames(tester);
    for (final key in ['futures-kind', 'futures-tif', 'futures-plus-size']) {
      atLeast48(tester, find.byKey(Key(key)));
    }
    atLeast48(tester, field('futures-field-size'));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 31));
  });
}
