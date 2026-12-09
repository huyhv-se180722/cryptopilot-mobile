import 'package:cryptopilot_mobile/app.dart';
import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:cryptopilot_mobile/core/router/app_router.dart';
import 'package:cryptopilot_mobile/core/settings/settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/chart_fakes.dart';
import '../support/fakes.dart';

void main() {
  late MemorySettingsStore settings;

  Future<void> frames(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> open(
    WidgetTester tester,
    String route, {
    bool signedIn = true,
  }) async {
    tester.view.physicalSize = const Size(360, 800) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: baseOverrides(
          store: signedIn
              ? MemoryTokenStore(storedFor('saved'))
              : MemoryTokenStore(),
          tokens: FakeAuthTokenApi(),
          chart: FakeChartSurface(),
          settings: settings,
          locale: null,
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

  Locale appLocale(WidgetTester tester) =>
      Localizations.localeOf(tester.element(find.byType(Scaffold).first));

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 31));
  }

  setUp(() => settings = MemorySettingsStore());

  testWidgets('sign in: VI by default, EN switches the screen at once and '
      'is remembered', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester, '/login', signedIn: false);
    expect(appLocale(tester), const Locale('vi'));
    expect(find.text('Đăng nhập'), findsWidgets);
    // Each short form is named in its own language for a screen reader.
    expect(find.byTooltip('Tiếng Việt'), findsOneWidget);
    expect(find.byTooltip('English'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Ngôn ngữ')), findsWidgets);

    await tester.tap(find.byKey(const Key('language-en')));
    await frames(tester);
    expect(appLocale(tester), const Locale('en'));
    expect(find.text('Sign in'), findsWidgets);
    expect(settings.values['locale'], 'en');
    handle.dispose();
    await unmount(tester);
  });

  testWidgets('account: the switch sits under Language beside the theme and '
      'brings Vietnamese back', (tester) async {
    await open(tester, '/account');
    await tester.ensureVisible(find.byKey(const Key('language-switch')));
    await tester.tap(find.byKey(const Key('language-en')));
    await frames(tester);
    expect(appLocale(tester), const Locale('en'));
    expect(find.text('LANGUAGE'), findsOneWidget);
    expect(find.text('Tiếng Việt'), findsOneWidget);

    await tester.tap(find.byKey(const Key('language-vi')));
    await frames(tester);
    expect(appLocale(tester), const Locale('vi'));
    expect(find.text('NGÔN NGỮ'), findsOneWidget);
    expect(settings.values['locale'], 'vi');
    await unmount(tester);
  });
}
