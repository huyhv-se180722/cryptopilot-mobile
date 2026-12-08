import 'dart:async';

import 'package:cryptopilot_mobile/app.dart';
import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:cryptopilot_mobile/core/media/media_picker.dart';
import 'package:cryptopilot_mobile/core/router/app_router.dart';
import 'package:cryptopilot_mobile/core/settings/settings.dart';
import 'package:cryptopilot_mobile/core/theme/app_theme.dart';
import 'package:cryptopilot_mobile/features/ai/data/ai_api.dart';
import 'package:cryptopilot_mobile/features/ai/presentation/ai_chat_screen.dart';
import 'package:cryptopilot_mobile/features/journal/data/journal_api.dart';
import 'package:cryptopilot_mobile/features/journal/domain/journal.dart';
import 'package:cryptopilot_mobile/features/journal/presentation/journal_entry_screen.dart';
import 'package:cryptopilot_mobile/features/market/domain/market.dart';
import 'package:cryptopilot_mobile/features/plans/data/plan_detail_api.dart';
import 'package:cryptopilot_mobile/features/plans/domain/plan.dart';
import 'package:cryptopilot_mobile/features/plans/presentation/plan_detail_screen.dart';
import 'package:cryptopilot_mobile/features/plans/presentation/plan_form_screen.dart';
import 'package:cryptopilot_mobile/features/plans/presentation/plan_widgets.dart';
import 'package:cryptopilot_mobile/features/plans/presentation/plans_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/ai_fakes.dart';
import '../support/community_fakes.dart' show FakeMediaPicker;
import '../support/fakes.dart';
import '../support/plans_fakes.dart';
import '../support/realtime_fakes.dart';

/// `GET /plans` by tab, as the backend filters it.
class TabPlanApi extends FakePlanApi {
  final Map<PlanTab, List<PlanSummary>> byTab = {
    PlanTab.active: [planOf('p1', market: Market.futures, leverage: 5)],
    PlanTab.draft: [planOf('d1', status: PlanStatus.draft)],
    PlanTab.executed: [
      planOf(
        'p2',
        market: Market.futures,
        leverage: 5,
        status: PlanStatus.executed,
        position: PositionState.open,
      ),
      planOf(
        'p3',
        base: 'ETH',
        status: PlanStatus.executed,
        position: PositionState.closed,
      ),
    ],
    PlanTab.cancelledExpired: [planOf('c1', status: PlanStatus.cancelled)],
  };

  @override
  Future<PlanPage> list({PlanTab? tab, int page = 1, int pageSize = 20}) async {
    calls.add('${tab?.wire} $pageSize');
    final rows = byTab[tab] ?? const [];
    return PlanPage(items: rows.take(pageSize).toList(), total: rows.length);
  }
}

void main() {
  late TabPlanApi plans;
  late FakePlanDetailApi details;
  late FakeJournalApi journal;
  late FakeWebLinks web;
  late FakeTransport transport;
  late FakeMediaPicker picker;

  Future<void> frames(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  ProviderContainer containerOf(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(CryptoPilotApp)));

  Future<void> open(
    WidgetTester tester,
    String location, {
    Brightness brightness = Brightness.light,
  }) async {
    transport = FakeTransport();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...baseOverrides(
            store: MemoryTokenStore(storedFor('saved')),
            tokens: FakeAuthTokenApi(),
            transport: transport,
            plans: plans,
            web: web,
          ),
          planDetailApiProvider.overrideWithValue(details),
          journalApiProvider.overrideWithValue(journal),
          aiApiProvider.overrideWithValue(FakeAiApi()),
          mediaPickerProvider.overrideWithValue(picker),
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
    if (location == '/plans') {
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

  /// Scrolls SCR-21 until [key] is built (the list builds lazily).
  Future<void> reach(WidgetTester tester, String key) async {
    await tester.scrollUntilVisible(
      find.byKey(Key(key)),
      300,
      scrollable: find
          .descendant(
            of: find.byKey(const Key('journal-entry')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pump();
  }

  // The tab bar scrolls: at 360 dp Journal starts off screen, and a tap
  // there left the first tab shown (T-167), so scroll to it first and make
  // sure it is the one chosen.
  Future<void> tab(WidgetTester tester, String key) async {
    await tester.ensureVisible(find.byKey(Key(key)));
    await tester.pump();
    await tester.tap(find.byKey(Key(key)));
    await frames(tester);
    final tabs = find.byKey(const Key('plans-tabs'));
    final controller = DefaultTabController.of(tester.element(tabs));
    const order = [
      'plans-tab-positions',
      'plans-tab-active',
      'plans-tab-history',
      'plans-tab-journal',
    ];
    expect(controller.index, order.indexOf(key), reason: key);
  }

  setUp(() {
    plans = TabPlanApi();
    details = FakePlanDetailApi();
    journal = FakeJournalApi();
    web = FakeWebLinks();
    picker = FakeMediaPicker()
      ..nextImages = const [
        PickedFile(path: '/tmp/chart.png', name: 'chart.png', size: 1000),
      ];
  });

  group('Plans tab (A-61)', () {
    testWidgets('Positions, Active with drafts, History by chip; a row opens '
        'SCR-18', (tester) async {
      await open(tester, '/plans');
      expect(find.byType(PlansScreen), findsOneWidget);
      expect(find.byKey(const Key('plan-row-p2')), findsOneWidget);
      expect(find.byKey(const Key('plan-row-p3')), findsNothing);
      expect(find.text('Open'), findsOneWidget);

      await tab(tester, 'plans-tab-active');
      expect(find.byKey(const Key('plan-row-p1')), findsOneWidget);
      expect(find.text('DRAFTS'), findsOneWidget);
      expect(find.byKey(const Key('plan-row-d1')), findsOneWidget);

      await tab(tester, 'plans-tab-history');
      expect(find.byKey(const Key('plan-row-p3')), findsOneWidget);
      await tester.tap(find.byKey(const Key('plans-history-cancelled')));
      await frames(tester);
      expect(find.byKey(const Key('plan-row-c1')), findsOneWidget);

      await tab(tester, 'plans-tab-positions');
      await tester.tap(find.byKey(const Key('plan-row-p2')));
      await frames(tester);
      expect(find.byType(PlanDetailScreen), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('/plans?tab=journal (an Academy link) opens the journal', (
      tester,
    ) async {
      await open(tester, '/plans');
      containerOf(tester).read(appRouterProvider).go('/plans?tab=journal');
      await frames(tester);
      expect(find.byKey(const Key('journal-row-j1')), findsOneWidget);
      await unmount(tester);
    });

    // T-157 (D-166): Create opened `/plans/new` on the web until SCR-17 came
    // to the app.
    testWidgets('empty Positions explain where plans come from; Create opens '
        'the plan form', (tester) async {
      plans.byTab[PlanTab.executed] = [];
      await open(tester, '/plans');
      expect(
        find.byKey(const Key('plans-empty-openPositions')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('plan-create')));
      await frames(tester);
      expect(find.byType(PlanFormScreen), findsOneWidget);
      expect(web.opened, isEmpty);
      await unmount(tester);
    });
  });

  group('SCR-18', () {
    testWidgets('an open position: server uPnL, distances, Set SL/TP and Close '
        'position', (tester) async {
      await open(tester, '/plan/p2');
      expect(find.byKey(const Key('plan-position')), findsOneWidget);
      expect(find.text('+6.15 USDT'), findsOneWidget);
      expect(find.text('Simulated position'), findsOneWidget);
      expect(find.textContaining('Liquidation'), findsWidgets);
      expect(find.byKey(const Key('plan-set-levels')), findsOneWidget);
      expect(find.byKey(const Key('plan-close')), findsOneWidget);
      expect(find.byKey(const Key('plan-activate')), findsNothing);
      await unmount(tester);
    });

    testWidgets('Futures: the liquidation distance goes by the mark price '
        '(SRS 3.5.3)', (tester) async {
      await open(tester, '/plan/p2');
      transport.last.push('/topic/overview.FUTURES', {
        'market': 'FUTURES',
        'tickers': [
          {
            'market': 'FUTURES',
            'symbol': 'BTCUSDT',
            'lastPrice': '67210.00',
            'markPrice': '67000.00',
          },
        ],
      });
      await frames(tester);
      expect(find.text('Mark price'), findsOneWidget);
      // (60,150 − 67,000) / 67,000 = −10.22 %, not the −10.50 % of the last
      // price.
      expect(find.textContaining('−10.22%'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('an executed plan links its journal entry; Ask AI opens a '
        'plan chat on it (SRS 3.9.1)', (tester) async {
      await open(tester, '/plan/p2');
      expect(find.byKey(const Key('plan-journal-entry')), findsOneWidget);
      expect(
        journal.calls.firstWhere((c) => c.startsWith('list')),
        startsWith('list SIMULATED'),
      );
      await tester.tap(find.byKey(const Key('plan-journal-entry')));
      await frames(tester);
      expect(find.byType(JournalEntryScreen), findsOneWidget);
      await tester.pageBack();
      await frames(tester);

      await tester.tap(find.byKey(const Key('plan-ask-ai')));
      await frames(tester);
      expect(find.byType(AiChatScreen), findsOneWidget);
      expect(find.text('Plan BTCUSDT Long'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('SCR-19: the estimate, MSG21 and the close', (tester) async {
      await open(tester, '/plan/p2');
      await tester.tap(find.byKey(const Key('plan-close')));
      await frames(tester);
      expect(find.byKey(const Key('plan-close-sheet')), findsOneWidget);
      expect(find.byKey(const Key('plan-msg21')), findsOneWidget);
      expect(find.textContaining('Estimated P/L: +4.85'), findsOneWidget);
      await tester.tap(find.byKey(const Key('plan-close-confirm')));
      await frames(tester);
      expect(details.calls, contains('close p2'));
      expect(find.text('Position closed.'), findsOneWidget);
      expect(find.byKey(const Key('plan-close')), findsNothing);
      await unmount(tester);
    });

    testWidgets('Set SL/TP: a wrong-side level shows MSG16 under its field', (
      tester,
    ) async {
      details.failNext['levels'] = problem(
        400,
        'VALIDATION_FAILED',
        'MSG16',
        fields: {'stopLoss': 'MSG16'},
      );
      await open(tester, '/plan/p2');
      await tester.tap(find.byKey(const Key('plan-set-levels')));
      await frames(tester);
      await tester.enterText(find.byKey(const Key('plan-stop-field')), '70000');
      await tester.tap(find.byKey(const Key('plan-levels-save')));
      await frames(tester);
      expect(
        find.text(
          'For LONG positions: stop loss below the last price, take profit '
          'above it.',
        ),
        findsOneWidget,
      );
      await tester.enterText(find.byKey(const Key('plan-stop-field')), '66200');
      await tester.tap(find.byKey(const Key('plan-levels-save')));
      await frames(tester);
      expect(details.calls, contains('levels p2 66200 null'));
      expect(find.byKey(const Key('plan-levels-sheet')), findsNothing);
      await unmount(tester);
    });

    testWidgets('a draft: MSG51 asks, then MSG19', (tester) async {
      details.failNext['activate'] = problem(
        400,
        'ENTRY_DEVIATION_CONFIRMATION_REQUIRED',
        'MSG51',
        args: ['0.4', '0.0142', '2.05'],
      );
      await open(tester, '/plan/d1');
      // T-157: Edit opens SCR-17 in the app (it opened the web before).
      expect(find.byKey(const Key('plan-edit')), findsOneWidget);
      await tester.tap(find.byKey(const Key('plan-activate')));
      await frames(tester);
      expect(find.byKey(const Key('plan-msg51')), findsOneWidget);
      expect(find.textContaining('moved 0.4R'), findsOneWidget);
      await tester.tap(find.byKey(const Key('plan-msg51-confirm')));
      await frames(tester);
      expect(details.calls, contains('activate d1 true'));
      expect(find.text('Trading plan activated.'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('a refused activation (MSG18) is a dialog; Cancel asks MSG20', (
      tester,
    ) async {
      details.failNext['activate'] = problem(
        409,
        'TRADING_BLOCKING_WARNING',
        'MSG18',
      );
      await open(tester, '/plan/d1');
      await tester.tap(find.byKey(const Key('plan-activate')));
      await frames(tester);
      expect(find.byKey(const Key('plan-refused')), findsOneWidget);
      expect(
        find.text('This plan has blocking warnings and cannot be activated.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Close'));
      await frames(tester);
      await tester.tap(find.byKey(const Key('plan-cancel')));
      await frames(tester);
      expect(
        find.text('Cancel this trading plan? This action cannot be undone.'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('plan-cancel-confirm')));
      await frames(tester);
      expect(details.calls, contains('cancel d1'));
      await unmount(tester);
    });

    testWidgets('MSG41 for a plan the Trader does not have', (tester) async {
      await open(tester, '/plan/gone');
      expect(find.byKey(const Key('plan-detail-failure')), findsOneWidget);
      expect(find.text('No results found.'), findsOneWidget);
      await unmount(tester);
    });
  });

  group('SCR-20 and SCR-21', () {
    testWidgets('T-151: entry and exit are joined by an arrow icon read as '
        '"to", not a character', (tester) async {
      await open(tester, '/plans');
      await tab(tester, 'plans-tab-journal');
      final row = find.byKey(const Key('journal-row-j1'));
      expect(
        find.descendant(of: row, matching: find.byIcon(Icons.arrow_forward)),
        findsOneWidget,
      );
      expect(
        tester
            .widget<Icon>(
              find.descendant(
                of: row,
                matching: find.byIcon(Icons.arrow_forward),
              ),
            )
            .semanticLabel,
        'to',
      );
      expect(
        find.descendant(of: row, matching: find.textContaining('→')),
        findsNothing,
      );
      await unmount(tester);
    });

    testWidgets('the journal in the Plans tab: rows with results, the filter '
        'and a trade', (tester) async {
      await open(tester, '/plans');
      await tab(tester, 'plans-tab-journal');
      expect(find.byKey(const Key('journal-row-j1')), findsOneWidget);
      expect(find.text('Win'), findsOneWidget);
      expect(find.text('Loss'), findsOneWidget);
      expect(find.text('+18.40'), findsOneWidget);

      await tester.tap(find.byKey(const Key('journal-filter')));
      await frames(tester);
      final manual = find.descendant(
        of: find.byKey(const Key('journal-filter-sheet')),
        matching: find.widgetWithText(ChoiceChip, 'Manual'),
      );
      await tester.ensureVisible(manual);
      await tester.pump();
      await tester.tap(manual);
      await tester.pump();
      await tester.ensureVisible(find.byKey(const Key('journal-filter-apply')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('journal-filter-apply')));
      await frames(tester);
      expect(
        journal.calls.lastWhere((c) => c.startsWith('list')),
        startsWith('list MANUAL'),
      );
      expect(find.byKey(const Key('journal-row-j1')), findsNothing);
      expect(find.byKey(const Key('journal-row-j2')), findsOneWidget);

      await tester.tap(find.byKey(const Key('journal-row-j2')));
      await frames(tester);
      expect(find.byType(JournalEntryScreen), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('a demo order trade (backend #120): listed as Demo order, '
        'its own filter chip, no delete', (tester) async {
      journal.entries = [
        ...journal.entries,
        journalOf('d1', source: TradeSource.demoOrder, base: 'ETH'),
      ];
      await open(tester, '/plans');
      await tab(tester, 'plans-tab-journal');
      expect(find.byKey(const Key('journal-row-d1')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('journal-row-d1')),
          matching: find.textContaining('Demo order'),
        ),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('journal-filter')));
      await frames(tester);
      final demo = find.descendant(
        of: find.byKey(const Key('journal-filter-sheet')),
        matching: find.widgetWithText(ChoiceChip, 'Demo order'),
      );
      await tester.ensureVisible(demo);
      await tester.pump();
      await tester.tap(demo);
      await tester.pump();
      await tester.ensureVisible(find.byKey(const Key('journal-filter-apply')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('journal-filter-apply')));
      await frames(tester);
      expect(
        journal.calls.lastWhere((c) => c.startsWith('list')),
        startsWith('list DEMO_ORDER'),
      );
      expect(find.byKey(const Key('journal-row-j1')), findsNothing);
      await tester.tap(find.byKey(const Key('journal-row-d1')));
      await frames(tester);
      expect(find.byType(JournalEntryScreen), findsOneWidget);
      expect(find.byKey(const Key('journal-menu')), findsNothing);
      await unmount(tester);
    });

    testWidgets('the filter narrows to one pair of the chosen market', (
      tester,
    ) async {
      journal.entries = [journalOf('j1'), journalOf('e1', base: 'ETH')];
      await open(tester, '/plans');
      await tab(tester, 'plans-tab-journal');
      await tester.tap(find.byKey(const Key('journal-filter')));
      await frames(tester);
      final futures = find.descendant(
        of: find.byKey(const Key('journal-filter-sheet')),
        matching: find.widgetWithText(ChoiceChip, 'Futures'),
      );
      await tester.tap(futures);
      await frames(tester);
      await tester.ensureVisible(find.byKey(const Key('journal-filter-pair')));
      await tester.tap(find.byKey(const Key('journal-filter-pair')));
      await frames(tester);
      await tester.tap(find.text('ETHUSDT').last);
      await frames(tester);
      await tester.ensureVisible(find.byKey(const Key('journal-filter-apply')));
      await tester.tap(find.byKey(const Key('journal-filter-apply')));
      await frames(tester);
      expect(find.byKey(const Key('journal-row-e1')), findsOneWidget);
      expect(find.byKey(const Key('journal-row-j1')), findsNothing);
      await unmount(tester);
    });

    testWidgets('SCR-21: the review is saved with MSG14; a simulated trade '
        'opens its plan', (tester) async {
      await open(tester, '/journal/j1');
      expect(find.byKey(const Key('journal-menu')), findsNothing);
      await reach(tester, 'journal-lessonsLearned');
      await tester.enterText(
        find.byKey(const Key('journal-lessonsLearned')),
        'Wait for the close.',
      );
      await reach(tester, 'journal-save');
      await tester.tap(find.byKey(const Key('journal-save')));
      await frames(tester);
      expect(journal.reviews.single['lessonsLearned'], 'Wait for the close.');
      expect(find.text('Saved successfully.'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(const Key('journal-open-plan')),
        -300,
        scrollable: find
            .descendant(
              of: find.byKey(const Key('journal-entry')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.tap(find.byKey(const Key('journal-open-plan')));
      await frames(tester);
      expect(find.byType(PlanDetailScreen), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('a trade with a chart image keeps its review read only '
        '(Q-97)', (tester) async {
      journal.details['j1'] = JournalDetail(
        entry: journalOf('j1'),
        setupDescription: 'Breakout',
        chartImageUrl: 'https://res.cloudinary.com/x/chart.png',
      );
      await open(tester, '/journal/j1');
      await reach(tester, 'journal-review-locked');
      expect(find.byKey(const Key('journal-review-locked')), findsOneWidget);
      await reach(tester, 'journal-setupDescription');
      expect(find.byKey(const Key('journal-save')), findsNothing);
      expect(
        tester
            .widget<TextField>(
              find.byKey(const Key('journal-setupDescription')),
            )
            .enabled,
        isFalse,
      );
      await unmount(tester);
    });

    testWidgets('a manual trade: edit on the web, or delete', (tester) async {
      await open(tester, '/journal/j2');
      await tester.tap(find.byKey(const Key('journal-menu')));
      await frames(tester);
      await tester.tap(find.byKey(const Key('journal-delete')));
      await frames(tester);
      await tester.tap(find.byKey(const Key('journal-delete-confirm')));
      await frames(tester);
      expect(journal.calls, contains('delete j2'));
      expect(find.byType(JournalEntryScreen), findsNothing);
      await unmount(tester);
    });

    FilledButton save(WidgetTester tester) =>
        tester.widget<FilledButton>(find.byKey(const Key('journal-save')));

    testWidgets('SCR-21 chart image: added, uploading, then saved by its '
        'key (SRS 3.6.1)', (tester) async {
      await open(tester, '/journal/j1');
      await reach(tester, 'journal-image-pick');
      expect(find.text('Add chart image'), findsOneWidget);
      expect(find.text('One image: JPG, PNG or WEBP, up to 5 MB.'), findsOne);
      expect(find.byKey(const Key('journal-upload-web')), findsNothing);
      journal.holdUpload = Completer<void>();
      await tester.tap(find.byKey(const Key('journal-image-pick')));
      await frames(tester);
      expect(find.text('Uploading 50%'), findsOneWidget);
      await reach(tester, 'journal-save');
      expect(save(tester).onPressed, isNull);

      journal.holdUpload!.complete();
      await frames(tester);
      expect(find.byKey(const Key('journal-image-progress')), findsNothing);
      expect(find.byKey(const Key('journal-image-picked')), findsOneWidget);
      expect(find.text('Replace image'), findsOneWidget);
      await reach(tester, 'journal-save');
      await tester.tap(find.byKey(const Key('journal-save')));
      await frames(tester);
      expect(
        journal.reviews.single['chartImagePublicId'],
        journal.uploads.single,
      );
      expect(find.text('Saved successfully.'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('SCR-21 chart image: MSG32 for a file over 5 MB, which is '
        'removed', (tester) async {
      picker.nextImages = const [
        PickedFile(path: '/tmp/big.png', name: 'big.png', size: 6 << 20),
      ];
      await open(tester, '/journal/j1');
      await reach(tester, 'journal-image-pick');
      await tester.tap(find.byKey(const Key('journal-image-pick')));
      await frames(tester);
      expect(
        find.text('File type or size is not supported (maximum 5 MB).'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('journal-image-retry')), findsNothing);
      expect(journal.calls.where((c) => c.startsWith('upload')), isEmpty);
      await reach(tester, 'journal-save');
      expect(save(tester).onPressed, isNull);

      await reach(tester, 'journal-image-remove');
      await tester.tap(find.byKey(const Key('journal-image-remove')));
      await frames(tester);
      expect(find.byKey(const Key('journal-image-error')), findsNothing);
      expect(find.text('Add chart image'), findsOneWidget);
      await reach(tester, 'journal-save');
      expect(save(tester).onPressed, isNotNull);
      await unmount(tester);
    });

    testWidgets('SCR-21 chart image: a refused upload is tried again', (
      tester,
    ) async {
      journal.refuseUploads = true;
      await open(tester, '/journal/j1');
      await reach(tester, 'journal-image-pick');
      await tester.tap(find.byKey(const Key('journal-image-pick')));
      await frames(tester);
      expect(find.byKey(const Key('journal-image-error')), findsOneWidget);
      journal.refuseUploads = false;
      await reach(tester, 'journal-image-retry');
      await tester.tap(find.byKey(const Key('journal-image-retry')));
      await frames(tester);
      expect(find.byKey(const Key('journal-image-error')), findsNothing);
      expect(find.byKey(const Key('journal-image-retry')), findsNothing);
      expect(journal.uploads, hasLength(1));
      await unmount(tester);
    });

    testWidgets('SCR-21 chart image: a stored one is kept, MSG32 of the '
        'save shows under it, and removing it saves no key (Q-97)', (
      tester,
    ) async {
      const stored =
          'cryptopilot/journal/owner/0b6f1c2e-1111-4222-8333-444455556666';
      journal.details['j1'] = JournalDetail(
        entry: journalOf('j1'),
        chartImageUrl: '${FakeJournalApi.storageBase}/v3/$stored.png',
      );
      journal.failNext['review'] = problem(
        400,
        'MEDIA_INVALID',
        'MSG32',
        fields: const {'chartImagePublicId': 'MSG32'},
      );
      await open(tester, '/journal/j1');
      await reach(tester, 'journal-image');
      expect(find.byKey(const Key('journal-chart-image')), findsOneWidget);
      expect(find.byKey(const Key('journal-review-locked')), findsNothing);
      expect(find.text('Replace image'), findsOneWidget);
      await reach(tester, 'journal-save');
      await tester.tap(find.byKey(const Key('journal-save')));
      await frames(tester);
      expect(journal.reviews, isEmpty);
      expect(
        find.text('File type or size is not supported (maximum 5 MB).'),
        findsOneWidget,
      );

      await reach(tester, 'journal-image-remove');
      await tester.tap(find.byKey(const Key('journal-image-remove')));
      await frames(tester);
      expect(find.byKey(const Key('journal-image-error')), findsNothing);
      await reach(tester, 'journal-save');
      await tester.tap(find.byKey(const Key('journal-save')));
      await frames(tester);
      expect(journal.reviews.single.containsKey('chartImagePublicId'), isFalse);
      expect(find.text('Add chart image'), findsOneWidget);
      await unmount(tester);
    });
  });

  for (final brightness in Brightness.values) {
    testWidgets('360 dp, ${brightness.name}: Plans, SCR-18, SCR-19, the '
        'journal and SCR-21 do not overflow', (tester) async {
      tester.view
        ..physicalSize = const Size(360 * 3, 760 * 3)
        ..devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await open(tester, '/plans', brightness: brightness);
      expect(tester.takeException(), isNull);
      expect(
        Theme.of(tester.element(find.byType(PlansScreen))).brightness,
        brightness,
      );
      await tab(tester, 'plans-tab-journal');
      expect(tester.takeException(), isNull);

      final router = containerOf(tester).read(appRouterProvider);
      unawaited(router.push('/plan/p2'));
      await frames(tester);
      expect(tester.takeException(), isNull);
      await tester.drag(
        find.byKey(const Key('plan-detail')),
        const Offset(0, -800),
      );
      await frames(tester);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const Key('plan-close')));
      await frames(tester);
      expect(tester.takeException(), isNull);
      await tester.tapAt(const Offset(10, 10));
      await frames(tester);

      unawaited(router.push('/journal/j1'));
      await frames(tester);
      expect(tester.takeException(), isNull);
      await unmount(tester);
    });
  }

  for (final brightness in Brightness.values) {
    testWidgets('360 dp, ${brightness.name}: the journal filter and the Set '
        'SL/TP sheets fit', (tester) async {
      tester.view
        ..physicalSize = const Size(360 * 3, 760 * 3)
        ..devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await open(tester, '/plans', brightness: brightness);
      // The last tab sits past the edge of a 360 dp tab bar.
      await tester.ensureVisible(find.byKey(const Key('plans-tab-journal')));
      await frames(tester);
      await tab(tester, 'plans-tab-journal');
      expect(find.byKey(const Key('journal-row-j1')), findsOneWidget);
      await tester.tap(find.byKey(const Key('journal-filter')));
      await frames(tester);
      expect(find.byKey(const Key('journal-filter-sheet')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tapAt(const Offset(10, 10));
      await frames(tester);

      final router = containerOf(tester).read(appRouterProvider);
      unawaited(router.push('/plan/p2'));
      await frames(tester);
      await tester.ensureVisible(find.byKey(const Key('plan-set-levels')));
      await frames(tester);
      await tester.tap(find.byKey(const Key('plan-set-levels')));
      await frames(tester);
      expect(find.byKey(const Key('plan-levels-sheet')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await unmount(tester);
    });
  }

  for (final brightness in Brightness.values) {
    testWidgets('360 dp, ${brightness.name}: the chart image of SCR-21 '
        'with its error fits', (tester) async {
      tester.view
        ..physicalSize = const Size(360 * 3, 760 * 3)
        ..devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      journal.refuseUploads = true;
      await open(tester, '/journal/j1', brightness: brightness);
      await reach(tester, 'journal-image-pick');
      await tester.tap(find.byKey(const Key('journal-image-pick')));
      await frames(tester);
      await reach(tester, 'journal-image-retry');
      expect(find.byKey(const Key('journal-image-picked')), findsOneWidget);
      expect(
        Theme.of(
          tester.element(find.byKey(const Key('journal-image'))),
        ).brightness,
        brightness,
      );
      expect(tester.takeException(), isNull);
      await unmount(tester);
    });
  }

  testWidgets('MSG42 under the plan lists and SCR-18 (BR-60)', (tester) async {
    const msg42 =
        'Information on CryptoPilot is for reference and education only and '
        'is not investment advice.';
    await open(tester, '/plans');
    final listDisclaimer = find.byKey(
      const Key('plans-disclaimer'),
      skipOffstage: false,
    );
    expect(listDisclaimer, findsOneWidget);
    expect(
      find.descendant(of: listDisclaimer, matching: find.text(msg42)),
      findsOneWidget,
    );

    final router = containerOf(tester).read(appRouterProvider);
    unawaited(router.push('/plan/p2'));
    await frames(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('plan-detail-disclaimer')),
      300,
      scrollable: find
          .descendant(
            of: find.byKey(const Key('plan-detail')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.byKey(const Key('plan-detail-disclaimer')), findsOneWidget);
    await unmount(tester);
  });

  group('SCR-18 summary (T-150, D-163)', () {
    Finder detailList() => find
        .descendant(
          of: find.byKey(const Key('plan-detail')),
          matching: find.byType(Scrollable),
        )
        .first;

    testWidgets('risk-reward, the loss at the stop, the ladder and the levels; '
        'the last price adds Now; Plan inputs open', (tester) async {
      await open(tester, '/plan/p1');
      final summary = find.byKey(const Key('plan-summary'));
      expect(summary, findsOneWidget);
      expect(find.text('1 : 2.20'), findsOneWidget);
      // No loss at the stop in the snapshot: the risk amount, signed.
      expect(find.text('−15.00 USDT'), findsOneWidget);
      expect(find.byKey(const Key('plan-ladder')), findsOneWidget);
      for (final label in ['Stop loss', 'Entry', 'Take profit', 'Quantity']) {
        expect(
          find.descendant(of: summary, matching: find.text(label)),
          findsOneWidget,
          reason: label,
        );
      }
      expect(
        find.descendant(of: summary, matching: find.text('Liquidation')),
        findsOneWidget,
      );
      // No initial margin in the snapshot: no Margin cell at all.
      expect(find.text('Margin (USDT)'), findsNothing);
      expect(find.byKey(const Key('plan-ladder-now')), findsNothing);

      transport.last.push('/topic/overview.FUTURES', {
        'market': 'FUTURES',
        'tickers': [
          {
            'market': 'FUTURES',
            'symbol': 'BTCUSDT',
            'lastPrice': '67210.00',
            'markPrice': '67000.00',
          },
        ],
      });
      await frames(tester);
      expect(find.byKey(const Key('plan-ladder-now')), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(const Key('plan-inputs')),
        300,
        scrollable: detailList(),
      );
      await tester.pump();
      expect(find.text('Entry type'), findsOneWidget);
      // The form's name, not the wire value (release check 2026-12-08).
      expect(
        find.descendant(
          of: find.byKey(const Key('plan-inputs')),
          matching: find.text('Limit'),
        ),
        findsOneWidget,
      );
      expect(find.text('LIMIT'), findsNothing);
      await unmount(tester);
    });

    testWidgets('an open position comes before the summary', (tester) async {
      // A tall view so that both cards are built at once.
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await open(tester, '/plan/p2');
      expect(
        tester.getTopLeft(find.byKey(const Key('plan-position'))).dy,
        lessThan(tester.getTopLeft(find.byKey(const Key('plan-summary'))).dy),
      );
      await unmount(tester);
    });

    for (final brightness in Brightness.values) {
      testWidgets('360 dp, ${brightness.name}: the summary with Now fits', (
        tester,
      ) async {
        tester.view
          ..physicalSize = const Size(360 * 3, 760 * 3)
          ..devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        await open(tester, '/plan/p1', brightness: brightness);
        transport.last.push('/topic/overview.FUTURES', {
          'market': 'FUTURES',
          'tickers': [
            {'market': 'FUTURES', 'symbol': 'BTCUSDT', 'lastPrice': '69500.00'},
          ],
        });
        await frames(tester);
        expect(find.byKey(const Key('plan-summary')), findsOneWidget);
        expect(find.byKey(const Key('plan-ladder-now')), findsOneWidget);
        expect(tester.takeException(), isNull);
        await unmount(tester);
      });
    }

    testWidgets('the ladder shows nothing without all three levels', (
      tester,
    ) async {
      Widget ladder(String? stop) => MaterialApp(
        theme: appTheme(Brightness.light),
        home: Scaffold(
          body: PriceLadder(
            stop: stop,
            entry: '66800',
            target: '69000',
            now: null,
            nowLabel: 'Now',
            semantics: 'ladder',
          ),
        ),
      );
      await tester.pumpWidget(ladder('65800'));
      expect(find.byKey(const Key('plan-ladder')), findsOneWidget);
      await tester.pumpWidget(ladder(null));
      expect(find.byKey(const Key('plan-ladder')), findsNothing);
    });
  });
}
