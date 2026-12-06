import 'package:flutter/foundation.dart';

import '../../../core/json/json_read.dart';

enum NewsSentiment {
  bullish('BULLISH'),
  neutral('NEUTRAL'),
  bearish('BEARISH');

  const NewsSentiment(this.wire);

  final String wire;

  static NewsSentiment decode(String value) => values.firstWhere(
    (sentiment) => sentiment.wire == value,
    orElse: () => throw DecodeException('sentiment $value is unknown'),
  );
}

/// The periods of SCR-28 (SRS 3.8.1); the backend counts 7 days by default.
enum NewsRange {
  day('24h'),
  week('7d'),
  month('30d');

  const NewsRange(this.wire);

  final String wire;

  static NewsRange? of(String? value) {
    for (final range in values) {
      if (range.wire == value) return range;
    }
    return null;
  }
}

/// The filters of the SCR-28 feed: a coin symbol, a sentiment, a period.
@immutable
class NewsFilter {
  const NewsFilter({this.coin, this.sentiment, this.range = NewsRange.week});

  /// A coin symbol such as `BTC`; null for every coin.
  final String? coin;
  final NewsSentiment? sentiment;
  final NewsRange range;

  bool get active =>
      coin != null || sentiment != null || range != NewsRange.week;

  /// The query of `GET /news`; the default period is sent too.
  Map<String, Object> get query => {
    'coin': ?coin,
    'sentiment': ?sentiment?.wire,
    'range': range.wire,
  };

  NewsFilter copyWith({
    String? coin,
    bool clearCoin = false,
    NewsSentiment? sentiment,
    bool clearSentiment = false,
    NewsRange? range,
  }) => NewsFilter(
    coin: clearCoin ? null : coin ?? this.coin,
    sentiment: clearSentiment ? null : sentiment ?? this.sentiment,
    range: range ?? this.range,
  );

  @override
  bool operator ==(Object other) =>
      other is NewsFilter &&
      other.coin == coin &&
      other.sentiment == sentiment &&
      other.range == range;

  @override
  int get hashCode => Object.hash(coin, sentiment, range);
}

/// What the Trader typed in the coin field as a symbol: `$btc ` → `BTC`;
/// null when nothing is left.
String? coinSymbolOf(String typed) {
  var symbol = typed.trim().toUpperCase();
  if (symbol.startsWith(r'$')) symbol = symbol.substring(1).trim();
  return symbol.isEmpty ? null : symbol;
}

/// One article of `GET /news` (`NewsArticleResponse`), the same for every
/// plan (D-130). The title and summary are the AI's once the article is
/// summarized, else the outlet's headline and the feed's excerpt.
class NewsArticle {
  const NewsArticle({
    required this.id,
    required this.title,
    required this.source,
    required this.publishedAt,
    required this.coins,
    this.sentiment,
    String? originalTitle,
    this.originalUrl,
    this.summary,
    this.aiSummarized = false,
    this.imageUrl,
  }) : originalTitle = originalTitle ?? title;

  final String id;
  final String title;

  /// The headline as the outlet wrote it.
  final String originalTitle;
  final String source;

  /// The article at the outlet, http(s) only.
  final String? originalUrl;
  final DateTime publishedAt;
  final NewsSentiment? sentiment;

  /// The AI summary, else the excerpt; null when there is neither.
  final String? summary;
  final bool aiSummarized;

  /// The outlet's cover image, shown from the outlet (D-129); null for the
  /// placeholder.
  final String? imageUrl;

  /// Coin symbols, the primary one first.
  final List<String> coins;

  bool get translated => title != originalTitle;
}

/// One article on its own page (`NewsArticleDetailResponse`, D-129): the
/// article written again by the AI, never the original text (BR-48).
class NewsArticleDetail {
  const NewsArticleDetail({required this.article, this.body});

  final NewsArticle article;

  /// Paragraphs separated by a blank line; null while there is none.
  final String? body;

  /// The body's paragraphs, empty ones dropped.
  List<String> get paragraphs => [
    for (final paragraph in (body ?? '').split(RegExp(r'\n\s*\n')))
      if (paragraph.trim().isNotEmpty) paragraph.trim(),
  ];
}

/// One page of the feed, newest first.
class NewsPage {
  const NewsPage({
    required this.items,
    required this.page,
    required this.total,
  });

  final List<NewsArticle> items;
  final int page;
  final int total;
}

/// An address the app opens or loads: http(s) and absolute only, so a feed
/// never hands it a `javascript:` or `data:` address.
String? _webAddress(String? value) {
  if (value == null) return null;
  final uri = Uri.tryParse(value);
  if (uri == null || !uri.hasAuthority) return null;
  return uri.scheme == 'https' || uri.scheme == 'http' ? value : null;
}

int _count(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is int && value >= 0) return value;
  throw DecodeException('$key is not a count');
}

NewsArticle decodeNewsArticle(Object? body) {
  final json = asJsonObject(body, 'news article');
  final sentiment = readOptionalString(json, 'sentiment');
  final coins = json['coins'];
  final url = readOptionalString(json, 'originalUrl');
  final originalUrl = _webAddress(url);
  if (url != null && originalUrl == null) {
    throw const DecodeException('originalUrl is not an http(s) address');
  }
  final summarized = json['aiSummarized'];
  return NewsArticle(
    id: readString(json, 'articleId'),
    title: readString(json, 'title'),
    originalTitle: readOptionalString(json, 'originalTitle'),
    source: readString(json, 'source'),
    originalUrl: originalUrl,
    publishedAt: readInstant(json, 'publishedAt'),
    summary: readOptionalString(json, 'summary'),
    aiSummarized: summarized is bool && summarized,
    sentiment: sentiment == null ? null : NewsSentiment.decode(sentiment),
    imageUrl: switch (json['imageUrl']) {
      final String url => _webAddress(url),
      _ => null,
    },
    coins: coins is List
        ? [
            for (final coin in coins)
              readString(asJsonObject(coin, 'coin'), 'symbol'),
          ]
        : const [],
  );
}

NewsArticleDetail decodeNewsArticleDetail(Object? body) {
  final json = asJsonObject(body, 'news article');
  return NewsArticleDetail(
    article: decodeNewsArticle(json),
    body: readOptionalString(json, 'body'),
  );
}

List<NewsArticle> decodeNewsPage(Object? body) => decodeNewsFeed(body).items;

NewsPage decodeNewsFeed(Object? body) {
  final json = asJsonObject(body, 'news page');
  final items = json['items'];
  if (items is! List) throw const DecodeException('items is not a list');
  return NewsPage(
    items: [for (final item in items) decodeNewsArticle(item)],
    page: _count(json, 'page'),
    total: _count(json, 'total'),
  );
}
