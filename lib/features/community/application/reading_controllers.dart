import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/api_failure.dart';
import '../../../core/state/load_after_build.dart';
import '../data/community_api.dart';
import '../domain/community.dart';

/// The Topics page (D-99, T-161): the coins this week's posts tag, at most
/// 20, as the web reads them.
final trendingCoinsProvider = FutureProvider.autoDispose<List<CoinDiscussion>>(
  (ref) => ref.watch(communityApiProvider).trendingCoins(limit: 20),
);

@immutable
class ArticlesState {
  const ArticlesState({
    this.category,
    this.items,
    this.more = false,
    this.failure,
    this.loadingMore = false,
  });

  /// Null is All.
  final OfficialCategory? category;

  /// Null until the first page arrives.
  final List<Post>? items;
  final bool more;
  final ApiFailure? failure;
  final bool loadingMore;

  bool get hasMore => items != null && more;

  ArticlesState copyWith({
    List<Post>? items,
    bool? more,
    ApiFailure? failure,
    bool? loadingMore,
  }) => ArticlesState(
    category: category,
    items: items ?? this.items,
    more: more ?? this.more,
    failure: failure ?? this.failure,
    loadingMore: loadingMore ?? this.loadingMore,
  );
}

final articlesProvider =
    NotifierProvider.autoDispose<ArticlesController, ArticlesState>(
      ArticlesController.new,
    );

/// The Articles page (D-99, T-161): the team's official posts by category
/// (UC-44, BR-61), 20 a page. Likes and saves as on the feed.
class ArticlesController extends Notifier<ArticlesState> {
  static const pageSize = 20;

  int _generation = 0;
  int _page = 0;

  @override
  ArticlesState build() {
    ref.loadAfterBuild(load);
    return const ArticlesState();
  }

  CommunityApi get _api => ref.read(communityApiProvider);

  void setCategory(OfficialCategory? category) {
    if (category == state.category && state.items != null) return;
    state = ArticlesState(category: category);
    unawaited(load());
  }

  Future<void> load() async {
    final generation = ++_generation;
    final category = state.category;
    try {
      final page = await _api.pinned(category: category, pageSize: pageSize);
      if (!ref.mounted || generation != _generation) return;
      _page = 1;
      state = ArticlesState(
        category: category,
        items: page.items,
        more: page.hasMore,
      );
    } on ApiFailure catch (failure) {
      if (!ref.mounted || generation != _generation) return;
      state = ArticlesState(
        category: category,
        items: state.items,
        failure: failure,
      );
    }
  }

  Future<void> loadMore() async {
    if (!state.hasMore || state.loadingMore) return;
    final generation = _generation;
    state = state.copyWith(loadingMore: true);
    try {
      final page = await _api.pinned(
        category: state.category,
        page: _page + 1,
        pageSize: pageSize,
      );
      if (!ref.mounted || generation != _generation) return;
      _page += 1;
      final known = {for (final p in state.items!) p.id};
      state = state.copyWith(
        items: [
          ...state.items!,
          for (final p in page.items)
            if (!known.contains(p.id)) p,
        ],
        more: page.hasMore,
        loadingMore: false,
      );
    } on ApiFailure {
      if (!ref.mounted || generation != _generation) return;
      state = state.copyWith(loadingMore: false);
    }
  }

  void _replace(Post post) {
    final items = state.items;
    if (items == null) return;
    state = state.copyWith(
      items: [for (final p in items) p.id == post.id ? post : p],
    );
  }

  /// Applied at once; null when the server agreed, its refusal otherwise.
  Future<ApiFailure?> toggleLike(Post post) => _toggle(
    post,
    optimistic: post.copyWith(
      likedByMe: !post.likedByMe,
      likeCount: post.likeCount + (post.likedByMe ? -1 : 1),
    ),
    send: () => _api.likePost(post.id, like: !post.likedByMe),
    settle: (e) => post.copyWith(likedByMe: e.active, likeCount: e.count),
  );

  Future<ApiFailure?> toggleSave(Post post) => _toggle(
    post,
    optimistic: post.copyWith(savedByMe: !post.savedByMe),
    send: () => _api.savePost(post.id, save: !post.savedByMe),
    settle: (e) => post.copyWith(savedByMe: e.active),
  );

  Future<ApiFailure?> _toggle(
    Post post, {
    required Post optimistic,
    required Future<Engagement> Function() send,
    required Post Function(Engagement) settle,
  }) async {
    _replace(optimistic);
    try {
      final engagement = await send();
      if (ref.mounted) _replace(settle(engagement));
      return null;
    } on ApiFailure catch (failure) {
      if (ref.mounted) _replace(post);
      return failure;
    }
  }
}
