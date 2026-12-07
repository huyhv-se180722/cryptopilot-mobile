import 'dart:convert';
import 'dart:io';

import 'package:cryptopilot_mobile/app.dart';
import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:cryptopilot_mobile/core/i18n/app_localizations.dart';
import 'package:cryptopilot_mobile/core/theme/cp_colors.dart';
import 'package:cryptopilot_mobile/features/chart/presentation/chart_surface.dart';
import 'package:cryptopilot_mobile/features/subscription/presentation/billing_format.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

import '../support/fakes.dart';
import '../support/realtime_fakes.dart';

Map<String, Object?> _arb(String locale) =>
    jsonDecode(File('lib/core/i18n/app_$locale.arb').readAsStringSync())
        as Map<String, Object?>;

void main() {
  group('D-169: the Vietnamese copy', () {
    final en = _arb('en');
    final vi = _arb('vi');
    final keys = en.keys.where((k) => !k.startsWith('@')).toList();

    test('has every English key and nothing else', () {
      expect(vi['@@locale'], 'vi');
      expect(vi.keys.where((k) => !k.startsWith('@')).toSet(), keys.toSet());
    });

    test('keeps every placeholder of the English copy', () {
      final missing = <String>[];
      for (final key in keys) {
        final meta = en['@$key'];
        if (meta is! Map || meta['placeholders'] is! Map) continue;
        final text = vi[key]! as String;
        for (final name in (meta['placeholders'] as Map).keys) {
          if (!text.contains('{$name}') && !text.contains('{$name,')) {
            missing.add('$key: $name');
          }
        }
      }
      expect(missing, isEmpty);
    });

    test('is a translation: the English text stays only for names, codes '
        'and terms the web keeps in English', () {
      final same = [
        for (final key in keys)
          if (!key.startsWith('academy') && vi[key] == en[key]) key,
      ];
      // Product, coin and order-type names, tickers, units (web vi.ts).
      expect(same.length, lessThan(keys.length ~/ 10), reason: '$same');
    });

    test('loads as the vi locale with Vietnamese words', () async {
      final l = await AppLocalizations.delegate.load(const Locale('vi'));
      expect(l.localeName, 'vi');
      expect(l.navHome, 'Trang chủ');
      expect(l.commonRetry, isNot('Try again'));
      expect(l.homeOpenPositions(3), '3 vị thế đang mở');
    });

    tearDown(() => Intl.defaultLocale = null);

    testWidgets('dates follow the app language, never the device', (
      tester,
    ) async {
      for (final (locale, month) in [('vi', 'thg 12'), ('en', 'Dec')]) {
        final transport = FakeTransport();
        await tester.pumpWidget(
          ProviderScope(
            overrides: baseOverrides(
              store: MemoryTokenStore(),
              tokens: FakeAuthTokenApi(),
              transport: transport,
              locale: locale,
            ),
            retry: (_, _) => null,
            child: const CryptoPilotApp(),
          ),
        );
        await tester.pump();
        expect(Intl.defaultLocale, locale);
        expect(billingDay(DateTime(2026, 12, 7, 12)), contains(month));
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 31));
      }
    });

    test('the chart is told the app language', () {
      final theme = ChartTheme.of(CpColors.dark, locale: 'vi');
      expect(theme.toJson()['locale'], 'vi');
      expect(theme == ChartTheme.of(CpColors.dark), isFalse);
      expect(
        File('assets/chart/chart.js').readAsStringSync(),
        contains("localization: { locale: t.locale || 'en' }"),
      );
      expect(
        File('assets/chart/metrics.js').readAsStringSync(),
        contains("localization: { locale: t.locale || 'en' }"),
      );
    });

    testWidgets('the app reads in Vietnamese when nothing was chosen', (
      tester,
    ) async {
      final transport = FakeTransport();
      await tester.pumpWidget(
        ProviderScope(
          overrides: baseOverrides(
            store: MemoryTokenStore(storedFor('saved')),
            tokens: FakeAuthTokenApi(),
            transport: transport,
            locale: null,
          ),
          retry: (_, _) => null,
          child: const CryptoPilotApp(),
        ),
      );
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      transport.last.onConnected();
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Trang chủ'),
        ),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 31));
    });
  });
}
