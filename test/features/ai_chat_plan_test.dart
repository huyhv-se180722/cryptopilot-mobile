import 'dart:async';
import 'dart:convert';

import 'package:cryptopilot_mobile/app.dart';
import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:cryptopilot_mobile/core/router/app_router.dart';
import 'package:cryptopilot_mobile/core/settings/settings.dart';
import 'package:cryptopilot_mobile/features/ai/application/ai_context.dart';
import 'package:cryptopilot_mobile/features/ai/application/ai_plans.dart';
import 'package:cryptopilot_mobile/features/ai/data/ai_api.dart';
import 'package:cryptopilot_mobile/features/ai/data/ai_chat_memory.dart';
import 'package:cryptopilot_mobile/features/ai/domain/ai.dart';
import 'package:cryptopilot_mobile/features/plans/domain/plan.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/ai_fakes.dart';
import '../support/fakes.dart';
import '../support/realtime_fakes.dart';

/// T-176: the backend returns no plan with a conversation, so a MY_TRADING
/// chat starts from what this device remembers of it, else as the web does
/// (`AiAssistantPage`): the first ACTIVE plan, else the first plan, else the
/// performance when the subscription includes it.
void main() {
  late FakeAiApi api;
  late FakePlanApi plans;
  late MemorySettingsStore settings;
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
            plans: plans,
            settings: settings,
          ),
          aiApiProvider.overrideWithValue(api),
        ],
        retry: (_, _) => null,
        child: const CryptoPilotApp(),
      ),
    );
    await frames(tester);
    transport.last.onConnected();
    unawaited(
      ProviderScope.containerOf(
        tester.element(find.byType(CryptoPilotApp)),
      ).read(appRouterProvider).push(location, extra: extra),
    );
    await frames(tester);
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 31));
  }

  Future<void> openMine(WidgetTester tester) =>
      open(tester, '/ai/c/c2', extra: api.conversationList.last);

  Map<String, Object?> stored() {
    final text = settings.values[AiChatMemory.key];
    if (text == null) return const {};
    final json = jsonDecode(text);
    return json is Map<String, Object?> ? json : const {};
  }

  bool sendEnabled(WidgetTester tester) =>
      tester.widget<IconButton>(find.byKey(const Key('ai-send'))).onPressed !=
      null;

  setUp(() {
    api = FakeAiApi()
      ..conversationList = [
        conversationOf('c1', pairId: 'pair-BTC'),
        conversationOf(
          'c2',
          topic: ConversationTopic.myTrading,
          title: 'Risk of my ETH plan',
        ),
      ];
    plans = FakePlanApi()
      ..active = [
        planOf('d1', base: 'SOL', status: PlanStatus.draft),
        planOf('p1'),
        planOf('x1', base: 'ETH', status: PlanStatus.executed),
      ];
    settings = MemorySettingsStore();
  });

  group('as the web', () {
    testWidgets('a reopened conversation takes the first ACTIVE plan', (
      tester,
    ) async {
      await openMine(tester);
      expect(find.text('Plan BTCUSDT Long'), findsOneWidget);
      expect(find.byKey(const Key('ai-context-missing')), findsNothing);
      await tester.enterText(find.byKey(const Key('ai-input')), 'Risks?');
      await frames(tester);
      expect(sendEnabled(tester), isTrue);
      await tester.tap(find.byKey(const Key('ai-send')));
      await frames(tester);
      expect(api.asked.single.toJson(), {'question': 'Risks?', 'planId': 'p1'});
      await unmount(tester);
    });

    testWidgets('no ACTIVE plan: the first plan', (tester) async {
      plans.active = [
        planOf('d1', base: 'SOL', status: PlanStatus.draft),
        planOf('x1', base: 'ETH', status: PlanStatus.executed),
      ];
      await openMine(tester);
      expect(find.text('Plan SOLUSDT Long'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('no plan on PREMIUM: the performance is ticked', (
      tester,
    ) async {
      plans.active = [];
      api.quotaValue = quotaOf(performance: true);
      await openMine(tester);
      expect(
        tester
            .widget<FilterChip>(find.byKey(const Key('ai-context-performance')))
            .selected,
        isTrue,
      );
      expect(find.byKey(const Key('ai-context-missing')), findsNothing);
      await unmount(tester);
    });

    testWidgets('no plan below PREMIUM: nothing to fill, the missing plan '
        'is marked', (tester) async {
      plans.active = [];
      await openMine(tester);
      expect(find.text('One of my plans'), findsOneWidget);
      expect(find.byKey(const Key('ai-context-missing')), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('Ask AI on a plan (SCR-18) keeps that plan', (tester) async {
      final asked = planOf('x1', base: 'ETH', status: PlanStatus.executed);
      await open(
        tester,
        '/ai/new',
        extra: const AiContext(
          topic: ConversationTopic.myTrading,
        ).withPlan(asked),
      );
      expect(find.text('Plan ETHUSDT Long'), findsOneWidget);
      expect(find.text('Plan BTCUSDT Long'), findsNothing);
      await unmount(tester);
    });

    testWidgets('a choice of the Trader is not filled in again', (
      tester,
    ) async {
      await openMine(tester);
      expect(find.text('Plan BTCUSDT Long'), findsOneWidget);
      await tester.tap(find.byKey(const Key('ai-context-plan')));
      await frames(tester);
      await tester.tap(find.byKey(const Key('ai-plan-none')));
      await frames(tester);
      expect(find.text('One of my plans'), findsOneWidget);
      // The plans read again (as after a reconnection): still none.
      ProviderScope.containerOf(
        tester.element(find.byType(CryptoPilotApp)),
      ).invalidate(aiPlansProvider);
      await frames(tester);
      expect(find.text('One of my plans'), findsOneWidget);
      await unmount(tester);
    });
  });

  group('remembered on this device', () {
    testWidgets('asking remembers the plan; the conversation opens on it '
        'again, before the ACTIVE one', (tester) async {
      await open(tester, '/ai/new?topic=${ConversationTopic.myTrading.wire}');
      await tester.tap(find.byKey(const Key('ai-context-plan')));
      await frames(tester);
      await tester.tap(find.byKey(const Key('ai-plan-x1')));
      await frames(tester);
      await tester.enterText(find.byKey(const Key('ai-input')), 'Why?');
      await frames(tester);
      await tester.tap(find.byKey(const Key('ai-send')));
      await frames(tester);
      expect(api.asked.single.planId, 'x1');
      expect(stored(), {
        'new1': {'planId': 'x1', 'performance': false},
      });
      await unmount(tester);

      await open(tester, '/ai/c/new1', extra: api.conversationList.first);
      expect(find.text('Plan ETHUSDT Long'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('a remembered plan that is gone: the web choice', (
      tester,
    ) async {
      await AiChatMemory(
        settings,
      ).remember('c2', const AiChatChoice(planId: 'deleted'));
      await openMine(tester);
      expect(find.text('Plan BTCUSDT Long'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('the remembered performance comes back on PREMIUM', (
      tester,
    ) async {
      api.quotaValue = quotaOf(performance: true);
      await AiChatMemory(
        settings,
      ).remember('c2', const AiChatChoice(performance: true));
      await openMine(tester);
      expect(
        tester
            .widget<FilterChip>(find.byKey(const Key('ai-context-performance')))
            .selected,
        isTrue,
      );
      // Not the ACTIVE plan: the question was about the performance alone.
      expect(find.text('One of my plans'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('deleting the conversation forgets it', (tester) async {
      await AiChatMemory(
        settings,
      ).remember('c2', const AiChatChoice(planId: 'x1'));
      await openMine(tester);
      expect(find.text('Plan ETHUSDT Long'), findsOneWidget);
      await tester.tap(find.byKey(const Key('ai-chat-menu')));
      await frames(tester);
      await tester.tap(find.byKey(const Key('ai-chat-delete')));
      await frames(tester);
      await tester.tap(find.byKey(const Key('ai-delete-confirm')));
      await frames(tester);
      expect(api.calls, contains('delete c2'));
      expect(stored(), isEmpty);
      await unmount(tester);
    });
  });

  group('AiChatMemory', () {
    test('what cannot be read is left out', () async {
      final memory = AiChatMemory(settings);
      settings.values[AiChatMemory.key] = 'not json';
      expect(await memory.read('c2'), isNull);
      settings.values[AiChatMemory.key] = jsonEncode({
        'c1': {'planId': 7, 'performance': 'yes'},
        'c2': {'planId': 'p1', 'performance': true},
        'c3': 'p1',
        'c4': {'planId': ''},
      });
      expect(await memory.read('c1'), isNull);
      expect(
        await memory.read('c2'),
        const AiChatChoice(planId: 'p1', performance: true),
      );
      expect(await memory.read('c3'), isNull);
      expect(await memory.read('c4'), isNull);
    });

    test('the newest 200 conversations are kept', () async {
      final memory = AiChatMemory(settings);
      for (var i = 0; i < AiChatMemory.keep + 5; i++) {
        await memory.remember('c$i', AiChatChoice(planId: 'p$i'));
      }
      expect(await memory.read('c0'), isNull);
      expect(await memory.read('c4'), isNull);
      expect(await memory.read('c5'), const AiChatChoice(planId: 'p5'));
      // Asked again: the newest, so it outlives the older ones.
      await memory.remember('c5', const AiChatChoice(planId: 'p5'));
      await memory.remember('new', const AiChatChoice(planId: 'n'));
      expect(await memory.read('c5'), isNotNull);
      expect(await memory.read('c6'), isNull);
    });
  });
}
