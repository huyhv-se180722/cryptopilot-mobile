import 'dart:convert';
import 'dart:io';

import 'package:cryptopilot_mobile/app.dart';
import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:cryptopilot_mobile/core/router/app_router.dart';
import 'package:cryptopilot_mobile/core/settings/settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

import '../support/fakes.dart';
import '../support/realtime_fakes.dart';

/// Vietnamese copy (2026-12-03): every English key has its Vietnamese text,
/// and Account › Language switches the app and is remembered.
void main() {
  Future<void> frames(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Map<String, Object?> arb(String name) =>
      jsonDecode(File('lib/core/i18n/$name').readAsStringSync())
          as Map<String, Object?>;

  test('app_vi.arb has every message of app_en.arb, none left empty', () {
    final en = arb('app_en.arb');
    final vi = arb('app_vi.arb');
    final keys = en.keys.where((k) => !k.startsWith('@'));
    for (final key in keys) {
      expect(vi[key], isA<String>(), reason: key);
      expect((vi[key]! as String).trim(), isNotEmpty, reason: key);
    }
    expect(vi.keys.where((k) => !k.startsWith('@')).toSet(), keys.toSet());
  });

  Future<(MemorySettingsStore, ProviderContainer)> open(
    WidgetTester tester, {
    String? saved,
  }) async {
    final settings = MemorySettingsStore();
    if (saved != null) settings.values['app_language'] = saved;
    final transport = FakeTransport();
    await tester.pumpWidget(
      ProviderScope(
        overrides: baseOverrides(
          store: MemoryTokenStore(storedFor('saved')),
          tokens: FakeAuthTokenApi(),
          transport: transport,
          settings: settings,
        ),
        retry: (_, _) => null,
        child: const CryptoPilotApp(),
      ),
    );
    await frames(tester);
    transport.last.onConnected();
    await frames(tester);
    return (
      settings,
      ProviderScope.containerOf(tester.element(find.byType(CryptoPilotApp))),
    );
  }

  List<String> tabs(WidgetTester tester) => [
    for (final d
        in tester
            .widget<NavigationBar>(find.byType(NavigationBar))
            .destinations)
      (d as NavigationDestination).label,
  ];

  testWidgets('a saved Vietnamese choice opens the app in Vietnamese', (
    tester,
  ) async {
    await open(tester, saved: 'vi');
    expect(tabs(tester), [
      'Trang chủ',
      'Thị trường',
      'Giao dịch',
      'Plan',
      'Tài sản',
    ]);
    expect(Intl.defaultLocale, 'vi');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Account › Language switches to Vietnamese and back, '
      'remembered on the device', (tester) async {
    final (settings, container) = await open(tester);
    expect(tabs(tester).first, 'Home');
    container.read(appRouterProvider).go('/account');
    await frames(tester);

    final language = find.byKey(const Key('account-language'));
    await tester.scrollUntilVisible(language, 200);
    await tester.tap(find.text('Tiếng Việt'));
    await frames(tester);
    expect(settings.values['app_language'], 'vi');
    // The segments speak the new language at once.
    expect(find.text('Theo hệ thống'), findsOneWidget);
    expect(Intl.defaultLocale, 'vi');

    await tester.tap(find.text('English'));
    await frames(tester);
    expect(find.text('System'), findsOneWidget);
    expect(settings.values['app_language'], 'en');

    await tester.tap(find.text('System'));
    await frames(tester);
    expect(settings.values['app_language'], 'system');
    expect(container.read(appLocaleProvider), isNull);
    expect(Intl.defaultLocale, 'en');
    await tester.pumpWidget(const SizedBox());
  });
}
