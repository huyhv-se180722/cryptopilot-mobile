import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:cryptopilot_mobile/core/i18n/app_localizations.dart';
import 'package:cryptopilot_mobile/core/theme/app_theme.dart';
import 'package:cryptopilot_mobile/core/widgets/empty_state.dart';
import 'package:cryptopilot_mobile/features/alerts/domain/alert.dart';
import 'package:cryptopilot_mobile/features/alerts/presentation/alerts_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';
import '../support/realtime_fakes.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    List<Alert>? alerts,
    Brightness brightness = Brightness.light,
    Locale locale = const Locale('en'),
  }) async {
    final api = FakeAlertApi();
    if (alerts != null) api.alerts = alerts;
    await tester.pumpWidget(
      ProviderScope(
        overrides: baseOverrides(
          store: MemoryTokenStore(storedFor('saved')),
          tokens: FakeAuthTokenApi(),
          transport: FakeTransport(),
          watchlist: FakeWatchlistApi(),
          alerts: api,
          locale: locale.languageCode,
        ),
        retry: (_, _) => null,
        child: MaterialApp(
          theme: appTheme(brightness),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const AlertsScreen(),
        ),
      ),
    );
    for (var i = 0; i < 6; i++) {
      await tester.pump();
    }
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 31));
  }

  testWidgets('no alerts: the v4 empty state explains and offers New alert', (
    tester,
  ) async {
    await pump(tester, alerts: const []);
    expect(find.byType(EmptyState), findsOneWidget);
    expect(find.text('No alerts yet.'), findsOneWidget);
    expect(
      find.text('Create one from a pair in Markets, or here.'),
      findsOneWidget,
    );
    expect(find.text('New alert'), findsOneWidget);
    await unmount(tester);
  });

  for (final locale in const [Locale('en'), Locale('vi')]) {
    for (final brightness in Brightness.values) {
      testWidgets('360 dp at 130 % text, ${locale.languageCode}, '
          '${brightness.name}: the list fits with labelled 48 dp targets '
          'and readable text', (tester) async {
        tester.view
          ..physicalSize = const Size(360 * 3, 760 * 3)
          ..devicePixelRatio = 3;
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        final handle = tester.ensureSemantics();
        await pump(tester, brightness: brightness, locale: locale);
        expect(find.byKey(const Key('alert-row-a1')), findsOneWidget);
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
