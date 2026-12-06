import 'dart:async';

import 'package:cryptopilot_mobile/app.dart';
import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:cryptopilot_mobile/core/router/app_router.dart';
import 'package:cryptopilot_mobile/core/settings/settings.dart';
import 'package:cryptopilot_mobile/features/community/domain/community.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/community_fakes.dart';
import '../support/fakes.dart';
import '../support/realtime_fakes.dart';

/// T-161: the community's Topics, Articles and rules pages (D-99).
void main() {
  late FakeCommunityApi api;
  late FakeTransport transport;

  Future<void> frames(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> open(
    WidgetTester tester,
    String location, {
    Brightness brightness = Brightness.light,
  }) async {
    transport = FakeTransport();
    await tester.pumpWidget(
      ProviderScope(
        overrides: baseOverrides(
          store: MemoryTokenStore(storedFor('saved')),
          tokens: FakeAuthTokenApi(),
          transport: transport,
          settings: MemorySettingsStore(),
          clock: () => communityNow,
          community: api,
        ),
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
    unawaited(container.read(appRouterProvider).push(location));
    await frames(tester);
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 31));
  }

  setUp(() => api = FakeCommunityApi());

  group('Topics', () {
    testWidgets('More opens Topics; a coin opens its feed', (tester) async {
      await open(tester, '/community');
      await tester.tap(find.byKey(const Key('community-more')));
      await frames(tester);
      await tester.tap(find.byKey(const Key('community-more-topics')));
      await frames(tester);

      expect(api.calls, contains('trending-coins 20'));
      expect(
        find.text('The coins the community talks about this week.'),
        findsOneWidget,
      );
      expect(find.text('\$BTC'), findsOneWidget);
      expect(find.text('Bitcoin'), findsOneWidget);
      expect(find.text('#1'), findsOneWidget);
      expect(find.text('Posts in 24h'), findsNWidgets(2));
      expect(find.text('40'), findsOneWidget);
      expect(find.text('3m ago'), findsOneWidget);
      // No post yet: no age.
      expect(find.text('--'), findsOneWidget);

      api.calls.clear();
      await tester.tap(find.byKey(const Key('topic-BTC')));
      await frames(tester);
      expect(api.calls.first, startsWith('feed LATEST coin=BTC'));
      await unmount(tester);
    });

    testWidgets('no coin this week, and an error with Try again', (
      tester,
    ) async {
      api.trending = [];
      await open(tester, CommunityPathsForTest.topics);
      expect(find.text('No coin was tagged this week.'), findsOneWidget);
      await unmount(tester);

      api = FakeCommunityApi()
        ..failNext['trending-coins'] = problem(500, 'INTERNAL', 'MSG50');
      await open(tester, CommunityPathsForTest.topics);
      expect(find.text('Try again'), findsOneWidget);
      await tester.tap(find.text('Try again'));
      await frames(tester);
      expect(find.text('\$BTC'), findsOneWidget);
      await unmount(tester);
    });
  });

  group('Articles', () {
    testWidgets('official posts by category; a like is sent', (tester) async {
      api.pinnedItems = [
        postOf(
          'o1',
          title: 'Platform update 2.4',
          official: true,
          category: OfficialCategory.platformUpdate,
        ),
        postOf(
          'o2',
          title: 'Reading a candle',
          official: true,
          category: OfficialCategory.education,
        ),
      ];
      await open(tester, CommunityPathsForTest.articles);

      expect(
        api.pinnedReads,
        contains((category: null, page: 1, pageSize: 20)),
      );
      expect(find.text('Platform update 2.4'), findsOneWidget);
      expect(find.text('Reading a candle'), findsOneWidget);

      await tester.tap(find.byKey(const Key('articles-EDUCATION')));
      await frames(tester);
      expect(api.pinnedReads.last, (
        category: OfficialCategory.education,
        page: 1,
        pageSize: 20,
      ));
      expect(find.text('Platform update 2.4'), findsNothing);
      expect(find.text('Reading a candle'), findsOneWidget);

      await tester.tap(find.byTooltip('Like').first);
      await frames(tester);
      expect(api.calls, contains('like o2 true'));
      await unmount(tester);
    });

    testWidgets('no article yet, and an error with Try again', (tester) async {
      await open(tester, CommunityPathsForTest.articles);
      expect(find.text('No articles yet.'), findsOneWidget);
      await unmount(tester);

      api = FakeCommunityApi()
        ..pinnedItems = [postOf('o1', title: 'Back online', official: true)]
        ..failAlways['pinned'] = problem(500, 'INTERNAL', 'MSG50');
      await open(tester, CommunityPathsForTest.articles);
      api.failAlways.clear();
      await tester.tap(find.text('Try again'));
      await frames(tester);
      expect(find.text('Back online'), findsOneWidget);
      await unmount(tester);
    });
  });

  testWidgets('the rules page reads as the web and links onward', (
    tester,
  ) async {
    await open(tester, '/community');
    await tester.tap(find.byKey(const Key('community-more')));
    await frames(tester);
    await tester.tap(find.byKey(const Key('community-more-rules')));
    await frames(tester);

    expect(find.text('Community Rules'), findsOneWidget);
    expect(find.text('1. Not investment advice'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Reporting a post or a comment'),
      400,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.scrollUntilVisible(
      find.text('Announcements and guides from the team'),
      400,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Announcements and guides from the team'));
    await frames(tester);
    expect(api.pinnedReads, contains((category: null, page: 1, pageSize: 20)));
    await unmount(tester);
  });

  for (final brightness in Brightness.values) {
    testWidgets('360 dp, ${brightness.name}: Topics, Articles and the rules '
        'fit', (tester) async {
      tester.view
        ..physicalSize = const Size(360 * 3, 760 * 3)
        ..devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      api
        ..trending = [
          const CoinDiscussion(
            symbol: 'SHIBAINU',
            name: 'A coin with a very long name that wraps on a phone',
            postsLastDay: 123456,
            postsLastWeek: 1234567,
            totalPosts: 9999999,
          ),
        ]
        ..pinnedItems = [
          postOf(
            'o1',
            title: 'A long official announcement title that wraps on a phone',
            official: true,
          ),
        ];
      for (final path in [
        CommunityPathsForTest.topics,
        CommunityPathsForTest.articles,
        CommunityPathsForTest.rules,
      ]) {
        await open(tester, path, brightness: brightness);
        expect(tester.takeException(), isNull, reason: path);
        await unmount(tester);
      }
    });
  }
}

/// The paths of the pages, as the router has them.
abstract final class CommunityPathsForTest {
  static const topics = '/community/topics';
  static const articles = '/community/articles';
  static const rules = '/community/rules';
}
