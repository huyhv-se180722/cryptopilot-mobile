import 'package:cryptopilot_mobile/app.dart';
import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:cryptopilot_mobile/core/router/app_router.dart';
import 'package:cryptopilot_mobile/core/settings/settings.dart';
import 'package:cryptopilot_mobile/core/widgets/plan_track.dart';
import 'package:cryptopilot_mobile/features/journal/data/journal_api.dart';
import 'package:cryptopilot_mobile/features/plans/data/plan_detail_api.dart';
import 'package:cryptopilot_mobile/features/plans/data/plan_form_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/chart_fakes.dart';
import '../support/fakes.dart';
import '../support/plans_fakes.dart';
import '../support/realtime_fakes.dart';

/// T-167 P6: Plans, the plan pages and the journal in visual language v4.
void main() {
  group('planTrackPlacement', () {
    test('a long plan: SL left, TP right, the price between, the loss zone '
        'up to the entry', () {
      final t = planTrackPlacement(
        stop: '90',
        entry: '100',
        target: '140',
        now: '120',
        short: false,
      )!;
      expect(t.position, 0.6);
      expect(t.loss, 0.2);
      expect(t.short, isFalse);
    });

    test(
      'a short plan reads TP on the left; no price puts it at the entry',
      () {
        final t = planTrackPlacement(
          stop: '110',
          entry: '100',
          target: '60',
          short: true,
        )!;
        expect(t.position, 0.8);
        expect(t.loss, closeTo(0.2, 1e-9));
      },
    );

    test('a level that is not a number, or SL on TP, draws no track', () {
      expect(
        planTrackPlacement(stop: null, entry: '1', target: '2', short: false),
        isNull,
      );
      expect(
        planTrackPlacement(stop: '2', entry: '1', target: '2', short: false),
        isNull,
      );
    });
  });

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
            chart: FakeChartSurface(),
            metricChart: FakeMetricSurface(),
            settings: settings,
            locale: locale,
          ),
          journalApiProvider.overrideWithValue(FakeJournalApi()),
          planDetailApiProvider.overrideWithValue(FakePlanDetailApi()),
          planFormApiProvider.overrideWithValue(FakePlanFormApi()),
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

  testWidgets('a plan of the lists carries its track', (tester) async {
    await open(tester, '/plans');
    expect(find.byType(PlanTrack), findsWidgets);
    await unmount(tester);
  });

  for (final route in [
    '/plans',
    '/plan/new',
    '/plan/p1',
    '/journal/new',
    '/journal/j1',
    '/performance',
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
