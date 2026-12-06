import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/api_failure.dart';
import '../../../core/state/load_after_build.dart';
import '../data/news_api.dart';
import '../domain/news.dart';

@immutable
class NewsFeedState {
  const NewsFeedState({
    this.filter = const NewsFilter(),
    this.items,
    this.page = 0,
    this.total = 0,
    this.failure,
    this.loadingMore = false,
    this.moreFailure,
  });

  final NewsFilter filter;

  /// Null until the first page of [filter] arrives.
  final List<NewsArticle>? items;
  final int page;
  final int total;

  /// The first page was refused.
  final ApiFailure? failure;
  final bool loadingMore;

  /// The next page was refused; the shown rows stay.
  final ApiFailure? moreFailure;

  bool get hasMore => items != null && items!.length < total;

  NewsFeedState copyWith({
    NewsFilter? filter,
    List<NewsArticle>? items,
    bool clearItems = false,
    int? page,
    int? total,
    ApiFailure? failure,
    bool clearFailure = false,
    bool? loadingMore,
    ApiFailure? moreFailure,
    bool clearMoreFailure = false,
  }) => NewsFeedState(
    filter: filter ?? this.filter,
    items: clearItems ? null : items ?? this.items,
    page: page ?? this.page,
    total: total ?? this.total,
    failure: clearFailure ? null : failure ?? this.failure,
    loadingMore: loadingMore ?? this.loadingMore,
    moreFailure: clearMoreFailure ? null : moreFailure ?? this.moreFailure,
  );
}

/// SCR-28 by the coin it opened on (`/news?coin=BTC`); null for every coin.
final newsFeedControllerProvider = NotifierProvider.autoDispose
    .family<NewsFeedController, NewsFeedState, String?>(NewsFeedController.new);

/// SCR-28 News Feed (SRS 3.8.1, UC-34): newest first, 20 a page as the web
/// (CR-04), the next page read as the list nears its end. Another filter is
/// another list: its first page replaces the rows, and the answers of the
/// filter before are dropped.
class NewsFeedController extends Notifier<NewsFeedState> {
  NewsFeedController(this.coin);

  final String? coin;

  static const pageSize = 20;

  int _generation = 0;

  @override
  NewsFeedState build() {
    ref.loadAfterBuild(load);
    return NewsFeedState(filter: NewsFilter(coin: coinSymbolOf(coin ?? '')));
  }

  NewsApi get _api => ref.read(newsApiProvider);

  /// The first page of the current filter.
  Future<void> load() async {
    final generation = ++_generation;
    final filter = state.filter;
    state = state.copyWith(
      clearFailure: true,
      clearMoreFailure: true,
      loadingMore: false,
    );
    try {
      final page = await _api.feed(filter, pageSize: pageSize);
      if (!ref.mounted || generation != _generation) return;
      state = state.copyWith(items: page.items, page: 1, total: page.total);
    } on ApiFailure catch (failure) {
      if (!ref.mounted || generation != _generation) return;
      state = state.copyWith(failure: failure, clearItems: true);
    }
  }

  void setFilter(NewsFilter filter) {
    if (filter == state.filter) return;
    state = state.copyWith(filter: filter, clearItems: true);
    unawaited(load());
  }

  Future<void> loadMore() async {
    if (!state.hasMore || state.loadingMore || state.moreFailure != null) {
      return;
    }
    final generation = _generation;
    state = state.copyWith(loadingMore: true);
    try {
      final page = await _api.feed(
        state.filter,
        page: state.page + 1,
        pageSize: pageSize,
      );
      if (!ref.mounted || generation != _generation) return;
      // A newer article shifts the pages: one already shown is not repeated.
      final shown = {for (final article in state.items!) article.id};
      state = state.copyWith(
        items: [
          ...state.items!,
          for (final article in page.items)
            if (!shown.contains(article.id)) article,
        ],
        page: page.page,
        total: page.total,
        loadingMore: false,
      );
    } on ApiFailure catch (failure) {
      if (!ref.mounted || generation != _generation) return;
      state = state.copyWith(loadingMore: false, moreFailure: failure);
    }
  }

  void retryMore() {
    state = state.copyWith(clearMoreFailure: true);
    unawaited(loadMore());
  }
}

/// One article for its page in the app (D-129).
final newsArticleProvider = FutureProvider.autoDispose
    .family<NewsArticleDetail, String>(
      (ref, id) => ref.read(newsApiProvider).article(id),
    );
