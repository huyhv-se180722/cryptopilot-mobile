// T-168 (D-169): every screen of the accessibility run in Vietnamese, the
// app's default language, at 360 dp in light and dark: no overflow (the
// Vietnamese copy is longer than the English), and the same guidelines as
// test/a11y/a11y_guidelines_test.dart with the same accepted gaps.
import 'package:cryptopilot_mobile/app.dart';
import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:cryptopilot_mobile/core/router/app_router.dart';
import 'package:cryptopilot_mobile/core/settings/settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/chart_fakes.dart';
import '../support/fakes.dart';

const _screens = {
  'SCR-04 sign in': '/login',
  'SCR-05 forgot password': '/forgot-password',
  'SCR-02 register': '/register',
  'SCR-08 home': '/home',
  'SCR-09 markets': '/markets',
  'Trade': '/trade',
  'Assets': '/assets',
  'Demo PnL': '/assets/pnl',
  'SCR-13 alerts': '/alerts',
  'SCR-16 plans': '/plans',
  'SCR-17 plan form': '/plan/new',
  'SCR-22 manual trade': '/journal/new',
  'SCR-23 performance': '/performance',
  'SCR-15 notifications': '/notifications',
  'Academy': '/academy',
  'SCR-07 account': '/account',
  'SCR-07 profile': '/profile',
  'Community': '/community',
  'SCR-29 AI assistant': '/ai',
  'SCR-28 news': '/news',
  'SCR-28 article': '/news/a1',
  'SCR-30 plans': '/subscription',
  'SCR-31 payment result':
      '/subscription/payment-result?orderCode=CP2612060001',
  'SCR-32 payment history': '/subscription/payments',
  'Community topics': '/community/topics',
  'Community articles': '/community/articles',
  'Community rules': '/community/rules',
  'Guest pages': '/guest',
};

const _signedOut = {'/login', '/forgot-password', '/register', '/guest'};

final _guidelines = <String, AccessibilityGuideline>{
  'tap target 48 dp (Android)': androidTapTargetGuideline,
  'labelled tap targets': labeledTapTargetGuideline,
  'text contrast': textContrastGuideline,
};

/// The order book rows of Trade, accepted by the FE owner (T-155).
bool _known(String screen, String guideline) =>
    screen == 'Trade' && guideline == 'tap target 48 dp (Android)';

Future<void> _pump(WidgetTester tester, String route, Brightness b) async {
  tester.view.physicalSize = const Size(360, 800) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final settings = MemorySettingsStore()
    ..values['theme_mode'] = b == Brightness.dark ? 'dark' : 'light';
  await tester.pumpWidget(
    ProviderScope(
      overrides: baseOverrides(
        store: _signedOut.contains(route)
            ? MemoryTokenStore()
            : MemoryTokenStore(storedFor('saved')),
        tokens: FakeAuthTokenApi(),
        chart: FakeChartSurface(),
        settings: settings,
        locale: 'vi',
      ),
      retry: (_, _) => null,
      child: const CryptoPilotApp(),
    ),
  );
  await _frames(tester);
  ProviderScope.containerOf(
    tester.element(find.byType(CryptoPilotApp)),
  ).read(appRouterProvider).go(route);
  await _frames(tester);
}

Future<void> _frames(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  for (final brightness in Brightness.values) {
    group('Vietnamese, ${brightness.name} theme, 360 dp', () {
      for (final MapEntry(key: screen, value: route) in _screens.entries) {
        testWidgets(screen, (tester) async {
          final handle = tester.ensureSemantics();
          await _pump(tester, route, brightness);
          expect(
            Localizations.localeOf(tester.element(find.byType(Scaffold).first)),
            const Locale('vi'),
          );
          final failures = <String>[];
          final overflow = tester.takeException();
          if (overflow != null) {
            failures.add('$screen · overflow: $overflow');
          }
          for (final MapEntry(key: name, value: guideline)
              in _guidelines.entries) {
            if (_known(screen, name)) continue;
            final result = await guideline.evaluate(tester);
            if (!result.passed) {
              failures.add(
                '$screen · ${brightness.name} · $name: ${result.reason}',
              );
            }
          }
          handle.dispose();
          expect(failures, isEmpty, reason: failures.join(' | '));
        });
      }
    });
  }
}
