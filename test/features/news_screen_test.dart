// T-159: SCR-28 News Feed and the article page in the app (SRS 3.8.1,
// UC-34; D-129, D-130; BR-48; MSG15, MSG41), from Account, Home and an
// article's coin tags, at 360 dp in light and dark.
import 'dart:async';

import 'package:cryptopilot_mobile/app.dart';
import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:cryptopilot_mobile/core/router/app_router.dart';
import 'package:cryptopilot_mobile/core/settings/settings.dart';
import 'package:cryptopilot_mobile/features/news/application/news_controller.dart';
import 'package:cryptopilot_mobile/features/news/data/news_api.dart';
import 'package:cryptopilot_mobile/features/news/domain/news.dart';
import 'package:cryptopilot_mobile/features/news/presentation/news_article_screen.dart';
import 'package:cryptopilot_mobile/features/news/presentation/news_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';
import '../support/realtime_fakes.dart';

NewsArticle _article(
  int n, {
  NewsSentiment? sentiment = NewsSentiment.bullish,
  List<String> coins = const ['BTC'],
  String? summary = 'Funding cools while spot demand holds.',
  bool aiSummarized = true,
}) => NewsArticle(
  id: 'n$n',
  title: 'Headline $n',
  originalTitle: n == 1 ? 'Bitcoin holds above 75,000' : 'Headline $n',
  source: 'CoinDesk',
  originalUrl: 'https://www.coindesk.com/markets/n$n',
  publishedAt: now.subtract(Duration(hours: n)),
  summary: summary,
  aiSummarized: aiSummarized,
  sentiment: sentiment,
  coins: coins,
);

void main() {
  late FakeNewsApi news;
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
    String? location, {
    Brightness brightness = Brightness.light,
  }) async {
    tester.view.physicalSize = const Size(360, 780) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    transport = FakeTransport();
    await tester.pumpWidget(
      ProviderScope(
        overrides: baseOverrides(
          store: MemoryTokenStore(storedFor('saved')),
          tokens: FakeAuthTokenApi(),
          transport: transport,
          web: web,
          news: news,
        ),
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
    if (location != null) {
      unawaited(container.read(appRouterProvider).push(location));
    }
    await frames(tester);
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 31));
  }

  Finder list() => find.descendant(
    of: find.byKey(const Key('news-list')),
    matching: find.byType(Scrollable),
  );

  setUp(() {
    news = FakeNewsApi()
      ..feedArticles = [
        _article(1, coins: const ['BTC', 'ETH']),
        _article(2, sentiment: NewsSentiment.bearish, coins: const ['ETH']),
        _article(3, sentiment: null, summary: null, aiSummarized: false),
      ];
    web = FakeWebLinks();
  });

  testWidgets('Account opens the feed: headline, summary, source and age, '
      'sentiment, coin tags and the disclaimer; 7 days by default', (
    tester,
  ) async {
    await open(tester, '/account');
    await tester.scrollUntilVisible(find.byKey(const Key('open-news')), 200);
    await tester.tap(find.byKey(const Key('open-news')));
    await frames(tester);
    expect(find.byType(NewsScreen), findsOneWidget);
    expect(news.feedCalls, ['{range: 7d} 1']);
    final card = find.byKey(const Key('news-card-n1'));
    expect(
      find.descendant(of: card, matching: find.text('Headline 1')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: card,
        matching: find.text('Funding cools while spot demand holds.'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text('CoinDesk · 1h ago')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text('Bullish')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text('ETH')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('news-card-n2')),
        matching: find.text('Bearish'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('news-disclaimer')), findsOneWidget);
    expect(find.byKey(const Key('news-clear')), findsNothing);
    expect(web.opened, isEmpty);
    await unmount(tester);
  });

  testWidgets('filters: sentiment, a typed coin and the period read again; '
      'Clear filters goes back; nothing found says so', (tester) async {
    await open(tester, '/news');
    await tester.tap(find.byKey(const Key('news-sentiment-BEARISH')));
    await frames(tester);
    expect(news.feedCalls.last, '{sentiment: BEARISH, range: 7d} 1');
    expect(find.byKey(const Key('news-card-n2')), findsOneWidget);
    expect(find.byKey(const Key('news-card-n1')), findsNothing);

    await tester.enterText(find.byKey(const Key('news-coin')), r' $btc');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await frames(tester);
    expect(news.feedCalls.last, '{coin: BTC, sentiment: BEARISH, range: 7d} 1');
    expect(find.text('No article matches these filters.'), findsOneWidget);

    await tester.tap(find.text('30 days'));
    await frames(tester);
    expect(
      news.feedCalls.last,
      '{coin: BTC, sentiment: BEARISH, range: 30d} 1',
    );

    await tester.tap(find.byKey(const Key('news-clear')));
    await frames(tester);
    expect(news.feedCalls.last, '{range: 7d} 1');
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('news-coin')))
          .controller!
          .text,
      '',
    );
    expect(find.byKey(const Key('news-card-n1')), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('the next page is read near the end, each article once', (
    tester,
  ) async {
    news.feedArticles = [for (var n = 1; n <= 25; n++) _article(n)];
    await open(tester, '/news');
    expect(news.feedCalls, ['{range: 7d} 1']);
    await tester.scrollUntilVisible(
      find.byKey(const Key('news-card-n25')),
      300,
      scrollable: list().first,
    );
    await frames(tester);
    expect(news.feedCalls, ['{range: 7d} 1', '{range: 7d} 2']);
    final state = containerOf(tester).read(newsFeedControllerProvider(null));
    expect(state.items!.map((a) => a.id).toSet(), hasLength(25));
    expect(state.hasMore, isFalse);
    await unmount(tester);
  });

  testWidgets('a refused next page keeps the rows and offers Try again', (
    tester,
  ) async {
    news.feedArticles = [for (var n = 1; n <= 25; n++) _article(n)];
    await open(tester, '/news');
    news.feedError = networkDown;
    await tester.scrollUntilVisible(
      find.byKey(const Key('news-more-failure')),
      300,
      scrollable: list().first,
    );
    expect(find.byKey(const Key('news-card-n20')), findsOneWidget);
    news.feedError = null;
    final retry = find.descendant(
      of: find.byKey(const Key('news-more-failure')),
      matching: find.text('Try again'),
    );
    await tester.ensureVisible(retry);
    await tester.pump();
    await tester.tap(retry);
    await frames(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('news-card-n25')),
      300,
      scrollable: list().first,
    );
    expect(find.byKey(const Key('news-more-failure')), findsNothing);
    await unmount(tester);
  });

  testWidgets('a refused feed says why and reads again; an empty one says '
      'when articles come', (tester) async {
    news.feedError = networkDown;
    await open(tester, '/news');
    expect(find.byKey(const Key('news-failure')), findsOneWidget);
    expect(
      find.text(
        'Unable to reach the server. Check your connection and try again.',
      ),
      findsOneWidget,
    );
    news
      ..feedError = null
      ..feedArticles = [];
    await tester.tap(find.text('Try again'));
    await frames(tester);
    expect(find.byKey(const Key('news-empty')), findsOneWidget);
    expect(
      find.text(
        'No news yet\n'
        'Articles appear a few minutes after the sources publish them.',
      ),
      findsOneWidget,
    );
    await unmount(tester);
  });

  testWidgets('an article: its paragraphs, the outlet\'s headline, coin tags '
      'to their news, the original at the outlet and the AI note', (
    tester,
  ) async {
    news.bodies['n1'] = 'First paragraph.\n\nSecond paragraph.';
    await open(tester, '/news');
    await tester.tap(find.byKey(const Key('news-card-n1')));
    await frames(tester);
    expect(find.byType(NewsArticleScreen), findsOneWidget);
    expect(news.articleCalls, ['n1']);
    expect(find.text('Headline 1'), findsOneWidget);
    expect(
      find.text('Original headline: Bitcoin holds above 75,000'),
      findsOneWidget,
    );
    expect(find.textContaining('Published 6 Nov 2026'), findsOneWidget);
    expect(find.text('First paragraph.'), findsOneWidget);
    expect(find.text('Second paragraph.'), findsOneWidget);
    expect(find.byKey(const Key('news-body-note')), findsNothing);

    await tester.scrollUntilVisible(
      find.byKey(const Key('news-ai-note')),
      200,
      scrollable: find
          .descendant(
            of: find.byKey(const Key('news-article')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.byKey(const Key('news-read-original')));
    expect(web.opened, ['https://www.coindesk.com/markets/n1']);

    await tester.scrollUntilVisible(
      find.byKey(const Key('news-coin-ETH')),
      -200,
      scrollable: find
          .descendant(
            of: find.byKey(const Key('news-article')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.byKey(const Key('news-coin-ETH')));
    await frames(tester);
    expect(news.feedCalls.last, '{coin: ETH, range: 7d} 1');
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('news-coin')))
          .controller!
          .text,
      'ETH',
    );
    await unmount(tester);
  });

  testWidgets('an article not written yet shows its excerpt and says so', (
    tester,
  ) async {
    await open(tester, '/news/n3');
    expect(
      find.text(
        'AI has not edited this article yet; here is the excerpt from the '
        'source. Read the original for the whole story.',
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('news-ai-note')), findsNothing);
    expect(find.textContaining('Original headline'), findsNothing);
    await unmount(tester);
  });

  testWidgets('a summarized article without its body yet shows the summary', (
    tester,
  ) async {
    await open(tester, '/news/n2');
    expect(
      find.text(
        'The full article is still being written; here is its summary for '
        'now.',
      ),
      findsOneWidget,
    );
    expect(find.text('Funding cools while spot demand holds.'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('a gone article (404 MSG41) says it is not available; All news '
      'goes back', (tester) async {
    await open(tester, '/news');
    unawaited(containerOf(tester).read(appRouterProvider).push('/news/gone'));
    await frames(tester);
    expect(find.byKey(const Key('news-article-gone')), findsOneWidget);
    expect(
      find.text(
        'This article is not available\n'
        'It may have been removed from the feed.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('news-all')));
    await frames(tester);
    expect(find.byType(NewsArticleScreen), findsNothing);
    expect(find.byType(NewsScreen), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('a refused article says why and reads again', (tester) async {
    news.articleError = networkDown;
    await open(tester, '/news/n1');
    expect(find.byKey(const Key('news-article-failure')), findsOneWidget);
    news.articleError = null;
    await tester.tap(find.text('Try again'));
    await frames(tester);
    expect(find.byKey(const Key('news-article')), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('Home: See all opens the feed and an article its page', (
    tester,
  ) async {
    news.articles = [_article(1)];
    await open(tester, null);
    await tester.scrollUntilVisible(find.byKey(const Key('home-news')), 300);
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('home-news')),
        matching: find.text('See all'),
      ),
    );
    await frames(tester);
    expect(find.byType(NewsScreen), findsOneWidget);
    containerOf(tester).read(appRouterProvider).pop();
    await frames(tester);
    await tester.scrollUntilVisible(find.byKey(const Key('home-news-n1')), 100);
    await tester.tap(find.byKey(const Key('home-news-n1')));
    await frames(tester);
    expect(find.byType(NewsArticleScreen), findsOneWidget);
    expect(web.opened, isEmpty);
    await unmount(tester);
  });

  test('a newer filter drops the answer of the one before', () async {
    final fake = FakeNewsApi()
      ..feedArticles = [
        _article(1),
        _article(2, sentiment: NewsSentiment.bearish),
      ];
    final container = ProviderContainer(
      overrides: [newsApiProvider.overrideWithValue(fake)],
    );
    addTearDown(container.dispose);
    final sub = container.listen(newsFeedControllerProvider(null), (_, _) {});
    addTearDown(sub.close);
    await Future<void>.delayed(Duration.zero);
    final controller = container.read(
      newsFeedControllerProvider(null).notifier,
    );
    final gate = Completer<void>();
    fake.holdFeed = gate;
    controller.setFilter(const NewsFilter(range: NewsRange.day));
    controller.setFilter(const NewsFilter(sentiment: NewsSentiment.bearish));
    await Future<void>.delayed(Duration.zero);
    gate.complete();
    await Future<void>.delayed(Duration.zero);
    final state = container.read(newsFeedControllerProvider(null));
    expect(state.filter.sentiment, NewsSentiment.bearish);
    expect(state.items!.map((a) => a.id), ['n2']);
  });

  for (final brightness in Brightness.values) {
    testWidgets('360 dp, ${brightness.name}: the feed and an article fit', (
      tester,
    ) async {
      news.bodies['n1'] = 'One.\n\nTwo.';
      await open(tester, '/news', brightness: brightness);
      await tester.tap(find.byKey(const Key('news-sentiment-NEUTRAL')));
      await frames(tester);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const Key('news-sentiment-any')));
      await frames(tester);
      await tester.tap(find.byKey(const Key('news-card-n1')));
      await frames(tester);
      expect(tester.takeException(), isNull);
      expect(
        Theme.of(tester.element(find.byType(NewsArticleScreen))).brightness,
        brightness,
      );
      await unmount(tester);
    });
  }
}
