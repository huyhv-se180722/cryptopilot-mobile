// T-159: the requests of SCR-28 against NewsController `/api/v1/news` on
// backend `origin/develop` `0631362b`: the feed (`coin`, `sentiment`,
// `range`, `page`, `pageSize`) and one article (D-129), and the decoders of
// `NewsArticleResponse`, `NewsArticleDetailResponse` and `PageResponse`.
import 'package:cryptopilot_mobile/core/json/json_read.dart';
import 'package:cryptopilot_mobile/features/news/data/news_api.dart';
import 'package:cryptopilot_mobile/features/news/domain/news.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/contract.dart';

Map<String, Object?> _article({
  String id = 'a1',
  Object? originalUrl = 'https://www.coindesk.com/markets/a1',
  Object? imageUrl = 'https://cdn.coindesk.com/a1.jpg',
  Object? aiSummarized = true,
}) => {
  'articleId': id,
  'title': 'Bitcoin giữ trên 75.000 USD',
  'originalTitle': 'Bitcoin holds above 75,000',
  'source': 'CoinDesk',
  'originalUrl': originalUrl,
  'publishedAt': '2026-12-06T02:15:00Z',
  'summary': 'Funding cools while spot demand holds.',
  'aiSummarized': aiSummarized,
  'sentiment': 'BULLISH',
  'coins': [
    {'symbol': 'BTC', 'primary': true},
    {'symbol': 'ETH', 'primary': false},
  ],
  'imageUrl': imageUrl,
};

void main() {
  late Contract c;

  setUp(() => c = Contract());

  group('requests', () {
    test('the feed sends its filters, the period and the page', () async {
      final api = DioNewsApi(c.dio);
      const filter = NewsFilter(
        coin: 'BTC',
        sentiment: NewsSentiment.bearish,
        range: NewsRange.day,
      );
      expectRequest(
        await c.sent(
          () => api.feed(filter, page: 2),
          body: {
            'items': [_article()],
            'page': 2,
            'pageSize': 20,
            'total': 21,
          },
        ),
        'GET',
        'news',
        query: {
          'coin': 'BTC',
          'sentiment': 'BEARISH',
          'range': '24h',
          'page': 2,
          'pageSize': 20,
        },
      );
      expectRequest(
        await c.rejected(() => api.feed(const NewsFilter())),
        'GET',
        'news',
        query: {'range': '7d', 'page': 1, 'pageSize': 20},
      );
      await c.refused(
        () => api.feed(const NewsFilter()),
        status: 400,
        code: 'VALIDATION_FAILED',
        messageCode: 'MSG15',
      );
    });

    test('one article; 404 keeps MSG41', () async {
      final api = DioNewsApi(c.dio);
      expectRequest(
        await c.sent(
          () => api.article('a1'),
          body: {..._article(), 'body': 'One.\n\nTwo.'},
        ),
        'GET',
        'news/a1',
      );
      await c.rejected(() => api.article('a1'));
      await c.refused(
        () => api.article('gone'),
        status: 404,
        code: 'RESOURCE_NOT_FOUND',
        messageCode: 'MSG41',
      );
    });
  });

  group('decoders', () {
    test('an article with every field', () {
      final article = decodeNewsArticle(_article());
      expect(article.id, 'a1');
      expect(article.title, 'Bitcoin giữ trên 75.000 USD');
      expect(article.originalTitle, 'Bitcoin holds above 75,000');
      expect(article.translated, isTrue);
      expect(article.originalUrl, 'https://www.coindesk.com/markets/a1');
      expect(article.imageUrl, 'https://cdn.coindesk.com/a1.jpg');
      expect(article.summary, 'Funding cools while spot demand holds.');
      expect(article.aiSummarized, isTrue);
      expect(article.sentiment, NewsSentiment.bullish);
      expect(article.coins, ['BTC', 'ETH']);
      expect(article.publishedAt, DateTime.utc(2026, 12, 6, 2, 15));
    });

    test('a link that is not http(s) is refused; such an image is the '
        'placeholder', () {
      expect(
        () => decodeNewsArticle(_article(originalUrl: 'javascript:alert(1)')),
        throwsA(isA<DecodeException>()),
      );
      expect(
        decodeNewsArticle(
          _article(imageUrl: 'data:image/png;base64,AAAA'),
        ).imageUrl,
        isNull,
      );
      expect(decodeNewsArticle(_article(imageUrl: null)).imageUrl, isNull);
    });

    test('a page needs its items and counts', () {
      final page = decodeNewsFeed({
        'items': [_article(), _article(id: 'a2')],
        'page': 1,
        'pageSize': 20,
        'total': 2,
      });
      expect(page.items.map((a) => a.id), ['a1', 'a2']);
      expect(page.total, 2);
      expect(
        () => decodeNewsFeed({
          'items': const <Object?>[],
          'page': 1,
          'total': -1,
        }),
        throwsA(isA<DecodeException>()),
      );
      expect(
        () => decodeNewsFeed({'items': null, 'page': 1, 'total': 0}),
        throwsA(isA<DecodeException>()),
      );
    });

    test('the article body as paragraphs; none while it is not written', () {
      final detail = decodeNewsArticleDetail({
        ..._article(),
        'body': 'First paragraph.\n\n  \n\nSecond\nline.\n\n',
      });
      expect(detail.paragraphs, ['First paragraph.', 'Second\nline.']);
      expect(
        decodeNewsArticleDetail({..._article(), 'body': null}).paragraphs,
        isEmpty,
      );
    });
  });

  group('filters', () {
    test('a typed coin becomes its symbol', () {
      expect(coinSymbolOf(r' $btc '), 'BTC');
      expect(coinSymbolOf('eth'), 'ETH');
      expect(coinSymbolOf('  '), isNull);
    });

    test('the default filter is not active; a period is', () {
      expect(const NewsFilter().active, isFalse);
      expect(const NewsFilter(range: NewsRange.month).active, isTrue);
      expect(NewsRange.of('30d'), NewsRange.month);
      expect(NewsRange.of('1y'), isNull);
    });
  });
}
