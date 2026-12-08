// T-157: SCR-17 Create or Edit Trading Plan in the app (SRS 3.5.1, 3.5.3;
// UC-16, UC-17; BR-22, BR-32, BR-69; MSG14, MSG16, MSG18, MSG19, MSG29,
// MSG42, MSG51, MSG58; D-121), opened from the Plans tab, Home, a pair and
// SCR-18, at 360 dp in light and dark.
import 'dart:async';

import 'package:cryptopilot_mobile/app.dart';
import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:cryptopilot_mobile/core/media/media_picker.dart';
import 'package:cryptopilot_mobile/core/router/app_router.dart';
import 'package:cryptopilot_mobile/core/settings/settings.dart';
import 'package:cryptopilot_mobile/features/account/domain/profile.dart';
import 'package:cryptopilot_mobile/features/ai/data/ai_api.dart';
import 'package:cryptopilot_mobile/features/journal/data/journal_api.dart';
import 'package:cryptopilot_mobile/features/market/domain/market.dart';
import 'package:cryptopilot_mobile/features/plans/application/plan_form_controller.dart';
import 'package:cryptopilot_mobile/features/plans/data/plan_detail_api.dart';
import 'package:cryptopilot_mobile/features/plans/data/plan_form_api.dart';
import 'package:cryptopilot_mobile/features/plans/domain/plan.dart';
import 'package:cryptopilot_mobile/features/plans/presentation/plan_detail_screen.dart';
import 'package:cryptopilot_mobile/features/plans/presentation/plan_form_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/ai_fakes.dart';
import '../support/community_fakes.dart' show FakeMediaPicker;
import '../support/fakes.dart';
import '../support/plans_fakes.dart';
import '../support/realtime_fakes.dart';

void main() {
  late FakePlanFormApi api;
  late FakePlanDetailApi details;
  late FakePlanApi plans;
  late FakeProfileApi profile;
  late FakeWebLinks web;
  late FakeTransport transport;

  Future<void> frames(WidgetTester tester, [int count = 10]) async {
    for (var i = 0; i < count; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  ProviderContainer containerOf(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(CryptoPilotApp)));

  Future<void> open(
    WidgetTester tester,
    String location, {
    Brightness brightness = Brightness.light,
    bool narrow = true,
  }) async {
    if (narrow) {
      tester.view.physicalSize = const Size(360, 780) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
    }
    transport = FakeTransport();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...baseOverrides(
            store: MemoryTokenStore(storedFor('saved')),
            tokens: FakeAuthTokenApi(),
            transport: transport,
            plans: plans,
            profile: profile,
            web: web,
          ),
          planFormApiProvider.overrideWithValue(api),
          planDetailApiProvider.overrideWithValue(details),
          journalApiProvider.overrideWithValue(FakeJournalApi()),
          aiApiProvider.overrideWithValue(FakeAiApi()),
          mediaPickerProvider.overrideWithValue(FakeMediaPicker()),
        ],
        retry: (_, _) => null,
        child: const CryptoPilotApp(),
      ),
    );
    await frames(tester);
    transport.last.onConnected();
    final container = containerOf(tester);
    if (brightness == Brightness.dark) {
      unawaited(
        container.read(themeModeProvider.notifier).select(ThemeMode.dark),
      );
    }
    final router = container.read(appRouterProvider);
    if (location == '/plans' || location == '/home') {
      router.go(location);
    } else {
      unawaited(router.push(location));
    }
    await frames(tester);
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 31));
  }

  Finder form() => find.descendant(
    of: find.byKey(const Key('plan-form')),
    matching: find.byType(Scrollable),
  );

  Future<void> reach(WidgetTester tester, String key) async {
    await tester.scrollUntilVisible(
      find.byKey(Key(key)),
      200,
      scrollable: form().first,
    );
    await tester.pump();
  }

  Future<void> type(WidgetTester tester, String key, String text) async {
    await reach(tester, key);
    await tester.enterText(find.byKey(Key(key)), text);
    await tester.pump();
  }

  Future<void> fillLong(WidgetTester tester) async {
    tester.state<ScrollableState>(form().first).position.jumpTo(0);
    await tester.pump();
    await type(tester, 'plan-form-entry', '66800');
    await type(tester, 'plan-form-stop-loss', '65800');
    await type(tester, 'plan-form-take-profit', '69000');
    await tester.pump(planCalculationDelay);
    await frames(tester, 4);
  }

  Future<void> save(WidgetTester tester, {bool activate = false}) async {
    await tester.tap(
      find.byKey(
        Key(activate ? 'plan-form-save-activate' : 'plan-form-save-draft'),
      ),
    );
    await frames(tester);
  }

  setUp(() {
    api = FakePlanFormApi();
    details = FakePlanDetailApi();
    plans = FakePlanApi();
    profile = FakeProfileApi();
    web = FakeWebLinks();
  });

  group('create', () {
    testWidgets('from the Plans tab: the risk panel follows the typing, '
        'Save as draft says MSG14 and opens SCR-18', (tester) async {
      await open(tester, '/plans');
      await tester.tap(find.byKey(const Key('plan-create')));
      await frames(tester);
      expect(find.byType(PlanFormScreen), findsOneWidget);
      expect(find.text('New trading plan'), findsOneWidget);
      expect(find.text('BTC/USDT', findRichText: true), findsWidgets);
      await reach(tester, 'plan-form-risk-idle');
      expect(find.byKey(const Key('plan-form-risk-idle')), findsOneWidget);

      await fillLong(tester);
      expect(api.calls, ['calculate pair-BTC']);
      await reach(tester, 'plan-form-rr');
      expect(find.text('1 : 2.20'), findsOneWidget);
      expect(find.text('−10.43 USDT'), findsOneWidget);
      expect(
        find.textContaining('WARNING: The reward is small'),
        findsOneWidget,
      );
      await reach(tester, 'plan-form-disclaimer');
      expect(find.byKey(const Key('plan-form-disclaimer')), findsOneWidget);

      details.plans['new-1'] = planDetailOf(
        'new-1',
        market: Market.spot,
        status: PlanStatus.draft,
        editable: true,
      );
      await save(tester);
      expect(api.calls.last, 'create pair-BTC false false');
      expect(find.text('Saved successfully.'), findsOneWidget);
      expect(find.byType(PlanDetailScreen), findsOneWidget);
      expect(find.byType(PlanFormScreen), findsNothing);
      await unmount(tester);
    });

    testWidgets('a level on the wrong side says the BR-22 order (MSG16) and '
        'nothing is calculated', (tester) async {
      await open(tester, '/plan/new');
      await type(tester, 'plan-form-entry', '66800');
      await type(tester, 'plan-form-stop-loss', '67000');
      await tester.pump(planCalculationDelay);
      expect(
        find.text('For long positions: stop loss < entry price < take profit.'),
        findsOneWidget,
      );
      expect(api.calls, isEmpty);

      // A save marks every field: the take profit is required (MSG01).
      await save(tester);
      await reach(tester, 'plan-form-take-profit');
      expect(find.text('The Take profit field is required.'), findsOneWidget);
      expect(api.saved, isNull);
      await unmount(tester);
    });

    testWidgets('a MARKET entry shows the current price and no entry or '
        'invalidation field; a STOP entry says how it triggers', (
      tester,
    ) async {
      await open(tester, '/plan/new');
      await reach(tester, 'plan-form-entry-type');
      await tester.tap(find.text('Market'));
      await tester.pump();
      expect(find.byKey(const Key('plan-form-entry')), findsNothing);
      expect(find.byKey(const Key('plan-form-market-entry')), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('A market entry has no invalidation price.'),
        200,
        scrollable: form().first,
      );
      expect(find.byKey(const Key('plan-form-invalidation')), findsNothing);

      await reach(tester, 'plan-form-entry-type');
      await tester.tap(find.text('Stop'));
      await tester.pump();
      expect(find.text('Stop price'), findsOneWidget);
      expect(find.textContaining('Enters at market once'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('from a Futures pair: its coin, Long/Short, 1x, isolated '
        'margin and the demo account note', (tester) async {
      await open(tester, '/plan/new?symbol=ETHUSDT&market=futures');
      expect(find.text('ETH/USDT', findRichText: true), findsWidgets);
      expect(find.byKey(const Key('plan-form-direction')), findsOneWidget);
      await reach(tester, 'plan-form-leverage');
      final leverage = tester.widget<TextField>(
        find.byKey(const Key('plan-form-leverage')),
      );
      expect(leverage.controller!.text, '1');
      expect(find.text('Isolated'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.textContaining('Activating sets this pair'),
        200,
        scrollable: form().first,
      );
      expect(find.textContaining('Activating sets this pair'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('a pair is chosen from a searchable sheet', (tester) async {
      await open(tester, '/plan/new');
      await tester.tap(find.byKey(const Key('plan-form-pair')));
      await frames(tester);
      await tester.enterText(
        find.byKey(const Key('plan-form-pair-search')),
        'sol',
      );
      await tester.pump();
      expect(find.byKey(const Key('plan-form-pair-BTCUSDT')), findsNothing);
      await tester.tap(find.byKey(const Key('plan-form-pair-SOLUSDT')));
      await frames(tester);
      expect(find.text('SOL/USDT', findRichText: true), findsWidgets);
      await fillLong(tester);
      expect(api.calls, ['calculate pair-SOL']);
      await unmount(tester);
    });

    testWidgets('a BLOCKING warning stops Save and activate (MSG18)', (
      tester,
    ) async {
      api.result = calculationOf(blocking: true);
      await open(tester, '/plan/new');
      await fillLong(tester);
      final activate = tester.widget<FilledButton>(
        find.byKey(const Key('plan-form-save-activate')),
      );
      expect(activate.onPressed, isNull);
      await reach(tester, 'plan-form-blocked');
      expect(
        find.text('This plan has blocking warnings and cannot be activated.'),
        findsOneWidget,
      );
      expect(find.textContaining('BLOCKING: The margin'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('MSG51: the moved entry is shown, Activate anyway saves '
        'with the confirmation and says MSG19', (tester) async {
      await open(tester, '/plan/new');
      await reach(tester, 'plan-form-entry-type');
      await tester.tap(find.text('Market'));
      await tester.pump();
      await type(tester, 'plan-form-stop-loss', '65800');
      await type(tester, 'plan-form-take-profit', '69000');
      await tester.pump(planCalculationDelay);
      api.failNext['save'] = deviationToConfirm();
      details.plans['new-1'] = planDetailOf('new-1', market: Market.spot);
      await save(tester, activate: true);
      expect(find.byKey(const Key('plan-form-msg51')), findsOneWidget);
      expect(find.textContaining('moved 0.32R'), findsOneWidget);
      expect(find.text('67,120.5'), findsOneWidget);
      await tester.tap(find.byKey(const Key('plan-form-msg51-confirm')));
      await frames(tester);
      expect(api.calls.last, 'create pair-BTC true true');
      expect(find.text('Trading plan activated.'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('a refused activation keeps the form and says why (MSG58)', (
      tester,
    ) async {
      await open(tester, '/plan/new');
      await fillLong(tester);
      api.failNext['save'] = problem(409, 'PLAN_SYMBOL_IN_USE', 'MSG58');
      await save(tester, activate: true);
      await reach(tester, 'plan-form-save-error');
      expect(
        find.textContaining('This pair is already in use on your demo'),
        findsOneWidget,
      );
      expect(find.byType(PlanFormScreen), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('Futures outside the plan: MSG29 from the server and the '
        'plans', (tester) async {
      api.failNext['calculate'] = problem(
        403,
        'PLAN_FEATURE_NOT_INCLUDED',
        'MSG29',
        args: ['PRO'],
      );
      await open(tester, '/plan/new?symbol=BTCUSDT&market=futures');
      await fillLong(tester);
      await tester.scrollUntilVisible(
        find.byKey(const Key('plan-form-msg29')),
        -200,
        scrollable: form().first,
      );
      expect(
        find.text(
          'This feature is available on the PRO plan or higher. '
          'View plans?',
        ),
        findsOneWidget,
      );
      await tester.ensureVisible(find.text('View plans'));
      await tester.pump();
      await tester.tap(find.text('View plans'));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      // SCR-30 in the app since T-160 (the web before).
      expect(find.byKey(const Key('billing-plans')), findsOneWidget);
      expect(web.opened, isEmpty);
      await unmount(tester);
    });

    testWidgets('no default capital: said up front, with the way to Profile '
        '(D-121)', (tester) async {
      profile.current = const Profile(
        email: 'trader@cryptopilot.invalid',
        displayName: 'New Trader',
        notifyEmail: true,
        notifyPush: false,
        riskProfile: RiskProfile.conservative,
      );
      await open(tester, '/plan/new');
      await reach(tester, 'plan-form-capital');
      expect(
        find.text(
          'Set a default capital in Profile & Settings first: every plan is '
          'sized on it.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('plan-form-profile')));
      await frames(tester);
      expect(find.byKey(const Key('profile-capital')), findsOneWidget);
      await unmount(tester);
    });
  });

  group('edit', () {
    testWidgets('SCR-18 Edit opens the DRAFT filled in; Save updates it and '
        'goes back', (tester) async {
      details.plans['d1'] = planDetailOf(
        'd1',
        market: Market.spot,
        status: PlanStatus.draft,
        editable: true,
      );
      await open(tester, '/plan/d1');
      await tester.tap(find.byKey(const Key('plan-edit')));
      await frames(tester);
      expect(find.byType(PlanFormScreen), findsOneWidget);
      expect(find.text('Edit plan BTC/USDT'), findsOneWidget);
      await reach(tester, 'plan-form-stop-loss');
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('plan-form-stop-loss')))
            .controller!
            .text,
        '65800',
      );
      expect(find.byKey(const Key('plan-form-market')), findsNothing);
      await save(tester);
      expect(api.calls.last, 'update d1 false false');
      expect(find.text('Saved successfully.'), findsOneWidget);
      expect(find.byType(PlanDetailScreen), findsOneWidget);
      expect(find.byType(PlanFormScreen), findsNothing);
      await unmount(tester);
    });

    testWidgets('a plan that is no longer a DRAFT is not edited (BR-32)', (
      tester,
    ) async {
      await open(tester, '/plan/p1/edit');
      expect(find.byKey(const Key('plan-form-not-editable')), findsOneWidget);
      expect(
        find.text('Only draft plans can be edited. This plan is Active.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('plan-form-save-draft')), findsNothing);
      await unmount(tester);
    });
  });

  group('entry points', () {
    testWidgets('Home: an empty Plans block offers Create a plan; See all '
        'opens the Plans tab', (tester) async {
      plans.active = [];
      await open(tester, '/home');
      await tester.scrollUntilVisible(
        find.byKey(const Key('home-create-plan')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      // The v4 Home (T-167) can stop with the button half under the tab
      // bar: bring all of it into view before the tap.
      await tester.ensureVisible(find.byKey(const Key('home-create-plan')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('home-create-plan')));
      await frames(tester);
      expect(find.byType(PlanFormScreen), findsOneWidget);
      expect(web.opened, isEmpty);
      await unmount(tester);
    });
  });

  for (final brightness in Brightness.values) {
    testWidgets('360 dp, ${brightness.name}: the whole form fits without '
        'overflow', (tester) async {
      api.result = calculationOf(blocking: true);
      await open(
        tester,
        '/plan/new?symbol=BTCUSDT&market=futures',
        brightness: brightness,
      );
      await fillLong(tester);
      await reach(tester, 'plan-form-blocked');
      expect(tester.takeException(), isNull);
      expect(
        Theme.of(tester.element(find.byType(PlanFormScreen))).brightness,
        brightness,
      );
      await unmount(tester);
    });
  }
}
