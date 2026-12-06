// T-158: SCR-22 Record or Edit a Manual Trade in the app (SRS 3.6.2, UC-24;
// BR-22, BR-40; MSG01, MSG14, MSG16), from the journal (SCR-20) and a
// manual trade (SCR-21), at 360 dp in light and dark.
import 'dart:async';

import 'package:cryptopilot_mobile/app.dart';
import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:cryptopilot_mobile/core/media/media_picker.dart';
import 'package:cryptopilot_mobile/core/router/app_router.dart';
import 'package:cryptopilot_mobile/core/settings/settings.dart';
import 'package:cryptopilot_mobile/features/ai/data/ai_api.dart';
import 'package:cryptopilot_mobile/features/journal/application/manual_trade_controller.dart';
import 'package:cryptopilot_mobile/features/journal/data/journal_api.dart';
import 'package:cryptopilot_mobile/features/journal/presentation/journal_entry_screen.dart';
import 'package:cryptopilot_mobile/features/journal/presentation/manual_trade_screen.dart';
import 'package:cryptopilot_mobile/features/market/domain/market.dart';
import 'package:cryptopilot_mobile/features/plans/data/plan_detail_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/ai_fakes.dart';
import '../support/community_fakes.dart' show FakeMediaPicker;
import '../support/fakes.dart';
import '../support/plans_fakes.dart';
import '../support/realtime_fakes.dart';

void main() {
  late FakeJournalApi journal;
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
  }) async {
    tester.view.physicalSize = const Size(360, 780) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    transport = FakeTransport();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...baseOverrides(
            store: MemoryTokenStore(storedFor('saved')),
            tokens: FakeAuthTokenApi(),
            transport: transport,
            web: web,
          ),
          journalApiProvider.overrideWithValue(journal),
          planDetailApiProvider.overrideWithValue(FakePlanDetailApi()),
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
    if (location.startsWith('/plans')) {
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
    of: find.byKey(const Key('manual-form')),
    matching: find.byType(Scrollable),
  );

  Future<void> reach(WidgetTester tester, String key) async {
    tester.state<ScrollableState>(form().first).position.jumpTo(0);
    await tester.pump();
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

  ManualTradeController controllerOf(WidgetTester tester, [String? id]) =>
      containerOf(tester).read(manualTradeControllerProvider(id).notifier);

  /// The pair, the prices and the entry time of an open Spot trade; the
  /// time pickers are the platform's, so the time is set on the form.
  Future<void> fillOpen(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('manual-pair-SPOT')));
    await frames(tester, 4);
    await tester.tap(find.text('BTCUSDT').last);
    await frames(tester, 4);
    await type(tester, 'manual-entry-price', '66800');
    await type(tester, 'manual-quantity', '0.015');
    final form = controllerOf(tester);
    final state = containerOf(tester).read(manualTradeControllerProvider(null));
    form.change(
      state.draft.copyWith(entryTime: now.subtract(const Duration(days: 1))),
    );
    await tester.pump();
  }

  setUp(() {
    journal = FakeJournalApi();
    web = FakeWebLinks();
  });

  testWidgets('from the journal: Record trade opens the form; the trade is '
      'recorded, MSG14 and its own screen (SCR-21)', (tester) async {
    await open(tester, '/plans?tab=journal');
    await tester.tap(find.byKey(const Key('journal-record')));
    await frames(tester);
    expect(find.byType(ManualTradeScreen), findsOneWidget);
    expect(find.text('Record a manual trade'), findsOneWidget);
    expect(find.byKey(const Key('manual-spot-long')), findsOneWidget);

    await fillOpen(tester);
    await reach(tester, 'manual-setup');
    await tester.enterText(
      find.byKey(const Key('manual-setup')),
      'Range breakout',
    );
    await tester.tap(find.byKey(const Key('manual-save')));
    await frames(tester);
    expect(journal.calls, contains('record pair-BTC'));
    final sent = journal.recorded!.toJson();
    expect(sent['market'], 'SPOT');
    expect(sent['entryPrice'], '66800');
    expect(sent['quantity'], '0.015');
    expect(sent['exitPrice'], isNull);
    expect(sent['setupDescription'], 'Range breakout');
    expect(find.text('Saved successfully.'), findsOneWidget);
    expect(find.byType(JournalEntryScreen), findsOneWidget);
    expect(web.opened, isEmpty);
    await unmount(tester);
  });

  testWidgets('an empty form says what is required (MSG01) and sends '
      'nothing', (tester) async {
    await open(tester, '/journal/new');
    await tester.tap(find.byKey(const Key('manual-save')));
    await frames(tester, 4);
    expect(find.text('The Pair field is required.'), findsOneWidget);
    await reach(tester, 'manual-quantity');
    expect(find.text('The Quantity field is required.'), findsOneWidget);
    expect(journal.calls.where((c) => c.startsWith('record')), isEmpty);
    await unmount(tester);
  });

  testWidgets('a stop loss on the wrong side says the BR-22 rule (MSG16); '
      'an exit price needs its time', (tester) async {
    await open(tester, '/journal/new');
    await fillOpen(tester);
    await type(tester, 'manual-stop-loss', '67000');
    await type(tester, 'manual-exit-price', '69000');
    await tester.tap(find.byKey(const Key('manual-save')));
    await frames(tester, 4);
    await reach(tester, 'manual-stop-loss');
    expect(
      find.text(
        'For long positions: stop loss below the entry price, take profit '
        'above it.',
      ),
      findsOneWidget,
    );
    await reach(tester, 'manual-exit-time');
    expect(find.text('The Exit time field is required.'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('a server field error shows on its field', (tester) async {
    journal.failNext['save'] = problem(
      400,
      'VALIDATION_FAILED',
      'MSG15',
      fields: {'quantity': 'MSG15'},
    );
    await open(tester, '/journal/new');
    await fillOpen(tester);
    await tester.tap(find.byKey(const Key('manual-save')));
    await frames(tester);
    await reach(tester, 'manual-quantity');
    expect(find.text('Quantity is out of range.'), findsOneWidget);
    expect(find.byType(ManualTradeScreen), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('Futures: Long/Short, leverage and funding', (tester) async {
    await open(tester, '/journal/new');
    await tester.tap(find.text('Futures'));
    await frames(tester, 4);
    expect(find.byKey(const Key('manual-direction')), findsOneWidget);
    expect(find.byKey(const Key('manual-leverage')), findsOneWidget);
    await reach(tester, 'manual-funding');
    expect(find.text('In USDT: + received, - paid.'), findsOneWidget);
    expect(
      containerOf(
        tester,
      ).read(manualTradeControllerProvider(null)).draft.market,
      Market.futures,
    );
    await unmount(tester);
  });

  testWidgets('SCR-21 Edit opens the manual trade filled in; Save replaces '
      'it and goes back', (tester) async {
    await open(tester, '/journal/j2');
    await tester.tap(find.byKey(const Key('journal-menu')));
    await frames(tester, 4);
    await tester.tap(find.byKey(const Key('journal-edit')));
    await frames(tester);
    expect(find.byType(ManualTradeScreen), findsOneWidget);
    expect(find.text('Edit a manual trade'), findsOneWidget);
    await reach(tester, 'manual-entry-price');
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('manual-entry-price')))
          .controller!
          .text,
      '66800',
    );
    await tester.tap(find.byKey(const Key('manual-save')));
    await frames(tester);
    expect(journal.calls, contains('edit j2'));
    expect(find.text('Saved successfully.'), findsOneWidget);
    expect(find.byType(JournalEntryScreen), findsOneWidget);
    expect(find.byType(ManualTradeScreen), findsNothing);
    await unmount(tester);
  });

  testWidgets('a simulated trade is not edited (BR-40)', (tester) async {
    await open(tester, '/journal/j1/edit');
    expect(find.byKey(const Key('manual-not-manual')), findsOneWidget);
    expect(find.text('Only a manual trade can be edited.'), findsOneWidget);
    expect(find.byKey(const Key('manual-save')), findsNothing);
    await unmount(tester);
  });

  for (final brightness in Brightness.values) {
    testWidgets('360 dp, ${brightness.name}: the whole form fits', (
      tester,
    ) async {
      await open(tester, '/journal/new', brightness: brightness);
      await tester.tap(find.text('Futures'));
      await frames(tester, 4);
      await tester.tap(find.byKey(const Key('manual-save')));
      await frames(tester, 4);
      await reach(tester, 'manual-mistakes');
      expect(tester.takeException(), isNull);
      expect(
        Theme.of(tester.element(find.byType(ManualTradeScreen))).brightness,
        brightness,
      );
      await unmount(tester);
    });
  }
}
