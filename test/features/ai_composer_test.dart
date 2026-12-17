import 'dart:async';

import 'package:cryptopilot_mobile/app.dart';
import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:cryptopilot_mobile/core/router/app_router.dart';
import 'package:cryptopilot_mobile/core/settings/settings.dart';
import 'package:cryptopilot_mobile/core/theme/cp_colors.dart';
import 'package:cryptopilot_mobile/features/ai/data/ai_api.dart';
import 'package:cryptopilot_mobile/features/ai/domain/ai.dart';
import 'package:cryptopilot_mobile/features/ai/presentation/ai_chat_screen.dart';
import 'package:cryptopilot_mobile/features/plans/data/plan_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/ai_fakes.dart';
import '../support/fakes.dart';
import '../support/realtime_fakes.dart';

/// T-175: the chat's input. The context panel is open on every entry, folds
/// once a question is sent or the messages are scrolled, and opens again on
/// focus or the context button; one rounded bar holds the context button,
/// the field and Send, on one centre line (design
/// `D:\CryptoPilot_Design\ai-composer\index.html`). One screen serves every
/// way in and every topic, so each topic and state is checked here.
void main() {
  late FakeAiApi api;
  late FakeTransport transport;

  Future<void> frames(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> open(
    WidgetTester tester,
    String location, {
    Object? extra,
    Brightness brightness = Brightness.light,
    String locale = 'en',
    PlanApi? plans,
  }) async {
    transport = FakeTransport();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...baseOverrides(
            store: MemoryTokenStore(storedFor('saved')),
            tokens: FakeAuthTokenApi(),
            transport: transport,
            web: FakeWebLinks(),
            locale: locale,
            plans: plans,
          ),
          aiApiProvider.overrideWithValue(api),
        ],
        retry: (_, _) => null,
        child: const CryptoPilotApp(),
      ),
    );
    await frames(tester);
    transport.last.onConnected();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(CryptoPilotApp)),
    );
    if (brightness == Brightness.dark) {
      unawaited(
        container.read(themeModeProvider.notifier).select(ThemeMode.dark),
      );
    }
    unawaited(container.read(appRouterProvider).push(location, extra: extra));
    await frames(tester);
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 31));
  }

  Finder panel() => find.byKey(const Key('ai-context-panel'));
  Finder missing() => find.byKey(const Key('ai-context-missing'));

  bool sendEnabled(WidgetTester tester) =>
      tester.widget<IconButton>(find.byKey(const Key('ai-send'))).onPressed !=
      null;

  /// A conversation long enough to scroll.
  void longConversation() {
    api.messagesOf['c1'] = [
      for (var i = 0; i < 12; i++) ...[
        messageOf(
          'q$i',
          role: AiSenderRole.user,
          content: 'Question $i?',
          at: aiNow.subtract(Duration(minutes: 30 - 2 * i)),
        ),
        messageOf(
          'a$i',
          content: 'Answer $i. ' * 20,
          at: aiNow.subtract(Duration(minutes: 29 - 2 * i)),
        ),
      ],
    ];
  }

  setUp(() {
    api = FakeAiApi()
      ..conversationList = [
        conversationOf('c1', pairId: 'pair-BTC'),
        conversationOf(
          'c2',
          topic: ConversationTopic.myTrading,
          title: 'Risk of my ETH plan',
        ),
        conversationOf(
          'c3',
          topic: ConversationTopic.general,
          title: 'Stop-loss',
        ),
      ];
  });

  testWidgets('an old conversation opens with the panel; scrolling the '
      'messages folds it; the context button and focus open it again', (
    tester,
  ) async {
    longConversation();
    await open(tester, '/ai/c/c1', extra: api.conversationList.first);
    expect(panel(), findsOneWidget);
    expect(find.byKey(const Key('ai-context-pair')), findsOneWidget);

    await tester.drag(
      find.byKey(const Key('ai-messages')),
      const Offset(0, 300),
    );
    await frames(tester);
    expect(panel(), findsNothing);
    // The input stays, and the pair is still what the question reads.
    expect(find.byKey(const Key('ai-input')), findsOneWidget);
    expect(missing(), findsNothing);

    await tester.tap(find.byKey(const Key('ai-context-toggle')));
    await frames(tester);
    expect(panel(), findsOneWidget);
    await tester.tap(find.byKey(const Key('ai-context-hide')));
    await frames(tester);
    expect(panel(), findsNothing);

    await tester.tap(find.byKey(const Key('ai-input')));
    await frames(tester);
    expect(panel(), findsOneWidget);
    // Hide while typing keeps it folded; the handle folds it as well.
    await tester.tap(find.byKey(const Key('ai-context-hide')));
    await frames(tester);
    expect(panel(), findsNothing);
    await tester.tap(find.byKey(const Key('ai-context-toggle')));
    await frames(tester);
    await tester.drag(
      find.byKey(const Key('ai-context-handle')),
      const Offset(0, 80),
    );
    await frames(tester);
    expect(panel(), findsNothing);
    await unmount(tester);
  });

  // T-176: a Trader with no plan and no performance (below PREMIUM) is the
  // one left with nothing to ask about; otherwise the context is filled in.
  testWidgets('My plan & performance with nothing to pick: the missing plan '
      'is marked; the privacy line is in the panel', (tester) async {
    await open(
      tester,
      '/ai/new?topic=${ConversationTopic.myTrading.wire}',
      plans: FakePlanApi()..active = [],
    );
    expect(panel(), findsOneWidget);
    expect(find.byKey(const Key('ai-privacy')), findsOneWidget);
    expect(missing(), findsOneWidget);
    final cp = tester.element(panel()).cp;
    expect(
      tester
          .widget<ActionChip>(find.byKey(const Key('ai-context-plan')))
          .side
          ?.color,
      cp.warning,
    );
    expect(find.text('Choose a context to ask…'), findsOneWidget);
    expect(find.byKey(const Key('ai-notice')), findsNothing);

    await tester.enterText(find.byKey(const Key('ai-input')), 'Risks?');
    await frames(tester);
    expect(
      find.text('Pick a plan or tick the performance to ask.'),
      findsOneWidget,
    );
    expect(sendEnabled(tester), isFalse);
    await unmount(tester);
  });

  testWidgets('My plan & performance: sending folds the panel; a tap in the '
      'field opens it again unless it was hidden while typing', (tester) async {
    await open(tester, '/ai/new?topic=${ConversationTopic.myTrading.wire}');
    // The Trader's ACTIVE plan is filled in (T-176, as the web).
    expect(find.text('Plan BTCUSDT Long'), findsOneWidget);
    expect(missing(), findsNothing);
    expect(find.byKey(const Key('ai-privacy')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('ai-input')), 'Risks?');
    await frames(tester);
    expect(find.byKey(const Key('ai-notice')), findsNothing);
    expect(sendEnabled(tester), isTrue);

    await tester.tap(find.byKey(const Key('ai-send')));
    await frames(tester);
    expect(api.asked.single.toJson(), {'question': 'Risks?', 'planId': 'p1'});
    expect(panel(), findsNothing);
    expect(find.byKey(const Key('ai-privacy')), findsNothing);
    expect(find.byKey(const Key('ai-typing')), findsOneWidget);

    // The field kept its focus: a tap in it to ask the next question opens
    // the panel again (design step 4)…
    await tester.tap(find.byKey(const Key('ai-input')));
    await frames(tester);
    expect(panel(), findsOneWidget);
    // …but after Hide while typing, a tap in the field leaves it folded
    // (step 5); the context button still opens it.
    await tester.tap(find.byKey(const Key('ai-context-hide')));
    await frames(tester);
    await tester.tap(find.byKey(const Key('ai-input')));
    await frames(tester);
    expect(panel(), findsNothing);
    await tester.tap(find.byKey(const Key('ai-context-toggle')));
    await frames(tester);
    expect(panel(), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('Market from Ask AI: pair and timeframe in the panel, nothing '
      'missing; a new Market chat marks the coin', (tester) async {
    await open(
      tester,
      '/ai/new?topic=MARKET&pair=pair-ETH&symbol=ETHUSDT&market=SPOT&tf=4h',
    );
    expect(panel(), findsOneWidget);
    expect(find.text('ETHUSDT · Spot'), findsOneWidget);
    expect(find.text('4h'), findsOneWidget);
    expect(find.byKey(const Key('ai-privacy')), findsNothing);
    expect(missing(), findsNothing);
    expect(find.text('Ask about ETHUSDT…'), findsOneWidget);
    await unmount(tester);

    await open(tester, '/ai/new?topic=MARKET');
    expect(missing(), findsOneWidget);
    expect(
      tester.widget<ActionChip>(find.byKey(const Key('ai-context-pair'))).side,
      isNotNull,
    );
    expect(find.byKey(const Key('ai-context-timeframe')), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('General: the panel says the assistant reads no market data', (
    tester,
  ) async {
    await open(tester, '/ai/c/c3', extra: api.conversationList.last);
    expect(panel(), findsOneWidget);
    expect(find.byKey(const Key('ai-context-general')), findsOneWidget);
    expect(missing(), findsNothing);
    expect(find.text('Ask anything about trading…'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('MSG30 stays in view with the panel folded; the input is off', (
    tester,
  ) async {
    api.quotaValue = quotaOf(remaining: 0, used: 20, canAsk: false);
    await open(tester, '/ai/c/c1', extra: api.conversationList.first);
    await tester.tap(find.byKey(const Key('ai-context-hide')));
    await frames(tester);
    expect(panel(), findsNothing);
    expect(find.byKey(const Key('ai-notice')), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byKey(const Key('ai-input'))).enabled,
      isFalse,
    );
    await unmount(tester);
  });

  testWidgets('the counter shows once there is text', (tester) async {
    await open(tester, '/ai/c/c1', extra: api.conversationList.first);
    expect(find.byKey(const Key('ai-counter')), findsNothing);
    await tester.enterText(find.byKey(const Key('ai-input')), 'Where?');
    await frames(tester);
    expect(find.text('6/1000'), findsOneWidget);
    await unmount(tester);
  });

  for (final brightness in Brightness.values) {
    testWidgets(
      '${brightness.name}: tap targets and text contrast of the open panel and the bar',
      (tester) async {
        final handle = tester.ensureSemantics();
        await open(
          tester,
          '/ai/new?topic=${ConversationTopic.myTrading.wire}',
          brightness: brightness,
        );
        expect(panel(), findsOneWidget);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await unmount(tester);
        handle.dispose();
      },
    );
  }

  for (final locale in ['en', 'vi']) {
    testWidgets(
      '$locale: keyboard up on a short screen, text ×1.3, panel open, five '
      'lines typed: the screen does not overflow and the messages keep room',
      (tester) async {
        tester.view
          ..physicalSize = const Size(360 * 3, 640 * 3)
          ..devicePixelRatio = 3
          ..viewInsets = const FakeViewPadding(bottom: 280 * 3);
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        longConversation();
        await open(
          tester,
          '/ai/new?topic=${ConversationTopic.myTrading.wire}',
          locale: locale,
        );
        await tester.enterText(
          find.byKey(const Key('ai-input')),
          List.filled(6, 'A longer question about the plan').join('\n'),
        );
        await frames(tester);
        expect(panel(), findsOneWidget);
        expect(tester.takeException(), isNull);
        final bar = tester.getRect(find.byKey(const Key('ai-input-bar')));
        // Above the keyboard.
        expect(bar.bottom, lessThanOrEqualTo(640 - 280));
        expect(
          tester.getRect(find.byKey(const Key('ai-chat-empty'))).height,
          greaterThan(0),
        );
        await unmount(tester);
      },
    );
  }

  for (final locale in ['en', 'vi']) {
    for (final brightness in Brightness.values) {
      testWidgets('360 dp, text ×1.3, $locale, ${brightness.name}: no '
          'overflow; folded, the bar is one line and its parts share a '
          'centre line; long text keeps the buttons at its foot', (
        tester,
      ) async {
        tester.view
          ..physicalSize = const Size(360 * 3, 760 * 3)
          ..devicePixelRatio = 3;
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        longConversation();
        await open(
          tester,
          '/ai/new?topic=${ConversationTopic.myTrading.wire}',
          brightness: brightness,
          locale: locale,
        );
        expect(find.byType(AiChatScreen), findsOneWidget);
        expect(panel(), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.tap(find.byKey(const Key('ai-context-hide')));
        await frames(tester);
        final bar = tester.getRect(find.byKey(const Key('ai-input-bar')));
        // One line at ×1.3: the 48 dp targets plus a little.
        expect(bar.height, lessThan(56));
        final field = tester.getRect(find.byKey(const Key('ai-input')));
        final toggle = tester.getCenter(
          find.byKey(const Key('ai-context-toggle')),
        );
        final send = tester.getCenter(find.byKey(const Key('ai-send')));
        expect((toggle.dy - send.dy).abs(), lessThan(0.5));
        expect((field.center.dy - send.dy).abs(), lessThan(2));

        await tester.enterText(
          find.byKey(const Key('ai-input')),
          List.filled(6, 'A longer question about the plan').join('\n'),
        );
        await frames(tester);
        expect(tester.takeException(), isNull);
        final tall = tester.getRect(find.byKey(const Key('ai-input-bar')));
        expect(tall.height, greaterThan(bar.height * 2));
        final foot = tester.getCenter(find.byKey(const Key('ai-send')));
        expect(tall.bottom - foot.dy, lessThan(bar.height / 2 + 1));
        await unmount(tester);
      });
    }
  }
}
