import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/api_failure.dart';
import '../../../core/http/http_providers.dart';
import '../domain/news.dart';

/// `NewsController` (`/api/v1/news`, checked on backend develop `0631362b`):
/// the feed newest first, the last 7 days by default, and one article for
/// its page in the app (D-129). Every plan reads the same (D-130).
abstract interface class NewsApi {
  /// The newest few for Home and the analysis screens; [coin] keeps the
  /// articles tagged with that coin symbol ("BTC").
  Future<List<NewsArticle>> latest({int pageSize = 3, String? coin});

  /// One page of SCR-28 (SRS 3.8.1): 400 MSG15 on a bad filter.
  Future<NewsPage> feed(NewsFilter filter, {int page = 1, int pageSize = 20});

  /// One article: 404 MSG41 when it is gone or hidden.
  Future<NewsArticleDetail> article(String id);
}

class DioNewsApi implements NewsApi {
  const DioNewsApi(this._dio);

  final Dio _dio;

  @override
  Future<List<NewsArticle>> latest({int pageSize = 3, String? coin}) => apiCall(
    () => _dio.get<Object?>(
      'news',
      queryParameters: {'page': 1, 'pageSize': pageSize, 'coin': ?coin},
    ),
    decodeNewsPage,
  );

  @override
  Future<NewsPage> feed(NewsFilter filter, {int page = 1, int pageSize = 20}) =>
      apiCall(
        () => _dio.get<Object?>(
          'news',
          queryParameters: {
            ...filter.query,
            'page': page,
            'pageSize': pageSize,
          },
        ),
        decodeNewsFeed,
      );

  @override
  Future<NewsArticleDetail> article(String id) => apiCall(
    () => _dio.get<Object?>('news/${Uri.encodeComponent(id)}'),
    decodeNewsArticleDetail,
  );
}

final newsApiProvider = Provider<NewsApi>(
  (ref) => DioNewsApi(ref.watch(apiDioProvider)),
);
