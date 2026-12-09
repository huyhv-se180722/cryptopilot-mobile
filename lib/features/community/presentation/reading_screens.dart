import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/cp_tokens.dart';
import '../../../core/auth/session_controller.dart';
import '../../../core/errors/api_failure.dart';
import '../../../core/errors/message_text.dart';
import '../../../core/format/age_format.dart';
import '../../../core/format/decimal_format.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/cp_colors.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/sign_in_prompt.dart';
import '../../market/data/market_repository.dart';
import '../../market/domain/market.dart';
import '../../market/presentation/market_widgets.dart';
import '../application/reading_controllers.dart';
import '../domain/community.dart';
import 'community_widgets.dart';

/// The community pages of the web's "More" (D-99, T-161), pushed from the
/// feed; a guest reads them too.
abstract final class CommunityPages {
  static const topics = '/community/topics';
  static const articles = '/community/articles';
  static const rules = '/community/rules';
}

/// The feed of one coin, as a Topics card opens it.
String coinFeedLocation(String symbol) =>
    '/community?coin=${Uri.encodeQueryComponent(symbol)}';

/// The feed's "More" menu: Topics, Articles and the rules.
class CommunityMoreMenu extends StatelessWidget {
  const CommunityMoreMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return PopupMenuButton<String>(
      key: const Key('community-more'),
      tooltip: l.communityMenu,
      icon: const Icon(Icons.more_vert),
      onSelected: (path) => unawaited(context.push(path)),
      itemBuilder: (_) => [
        PopupMenuItem(
          key: const Key('community-more-topics'),
          value: CommunityPages.topics,
          child: Text(l.communityNavTopics),
        ),
        PopupMenuItem(
          key: const Key('community-more-articles'),
          value: CommunityPages.articles,
          child: Text(l.communityNavArticles),
        ),
        PopupMenuItem(
          key: const Key('community-more-rules'),
          value: CommunityPages.rules,
          child: Text(l.communityNavRules),
        ),
      ],
    );
  }
}

class _ErrorBody extends StatelessWidget {
  const _ErrorBody({required this.failure, required this.onRetry});

  final ApiFailure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 96),
        Icon(Icons.cloud_off, size: 40, color: context.cp.muted),
        const SizedBox(height: 12),
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(failureText(l, failure), textAlign: TextAlign.center),
          ),
        ),
        Center(
          child: TextButton(onPressed: onRetry, child: Text(l.commonRetry)),
        ),
      ],
    );
  }
}

class _Subtitle extends StatelessWidget {
  const _Subtitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(CpSpace.page, 12, CpSpace.page, 8),
    child: Text(
      text,
      style: Theme.of(
        context,
      ).textTheme.bodySmall?.copyWith(color: context.cp.muted),
    ),
  );
}

/// Topics (D-99): the coins this week's posts tag, ranked; each opens its
/// feed. Price and 24h change come from the Spot market when it lists the
/// coin.
class TopicsScreen extends ConsumerWidget {
  const TopicsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final trending = ref.watch(trendingCoinsProvider);
    Future<void> reload() => ref.refresh(trendingCoinsProvider.future);
    return Scaffold(
      appBar: AppBar(title: Text(l.communityNavTopics)),
      body: RefreshIndicator(
        onRefresh: reload,
        child: switch (trending) {
          AsyncData(:final value) when value.isEmpty => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              _Subtitle(l.communityTopicsSubtitle),
              EmptyState(
                key: const Key('topics-empty'),
                icon: Icons.tag,
                message: l.communityTopicsEmpty,
              ),
            ],
          ),
          AsyncData(:final value) => ListView.builder(
            key: const Key('topics-list'),
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: value.length + 1,
            itemBuilder: (_, i) => i == 0
                ? _Subtitle(l.communityTopicsSubtitle)
                : _TopicCard(coin: value[i - 1], rank: i),
          ),
          AsyncError(:final error) => _ErrorBody(
            failure: toApiFailure(error),
            onRetry: () => unawaited(reload()),
          ),
          _ => const ListSkeleton(),
        },
      ),
    );
  }
}

class _TopicCard extends ConsumerWidget {
  const _TopicCard({required this.coin, required this.rank});

  final CoinDiscussion coin;
  final int rank;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    final text = Theme.of(context).textTheme;
    final pair = ref.watch(
      marketRepositoryProvider(Market.spot).select(
        (s) => s.pairs?.where((p) => p.baseAsset == coin.symbol).firstOrNull,
      ),
    );
    final ticker = pair == null
        ? null
        : ref.watch(
            marketRepositoryProvider(
              Market.spot,
            ).select((s) => s.tickers[pair.symbol]),
          );
    final now = ref.watch(clockProvider)();
    final last = coin.lastPostAt;
    return Padding(
      padding: const EdgeInsets.fromLTRB(CpSpace.page, 4, CpSpace.page, 8),
      child: Material(
        color: cp.surface,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: cp.border),
          borderRadius: BorderRadius.circular(CpRadius.group),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: Key('topic-${coin.symbol}'),
          onTap: () => unawaited(context.push(coinFeedLocation(coin.symbol))),
          child: Semantics(
            button: true,
            label: l.communityTopicsOpen(coin.symbol),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 28,
                        child: Text(
                          '#$rank',
                          style: text.bodySmall?.copyWith(color: cp.muted),
                        ),
                      ),
                      CoinLogo(symbol: coin.symbol, url: pair?.logoUrl),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '\$${coin.symbol}',
                              overflow: TextOverflow.ellipsis,
                              style: text.titleSmall,
                            ),
                            Text(
                              coin.name,
                              overflow: TextOverflow.ellipsis,
                              style: text.bodySmall?.copyWith(color: cp.muted),
                            ),
                          ],
                        ),
                      ),
                      if (ticker?.displayPrice != null)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '\$${formatPrice(ticker!.displayPrice, pair!.tickSize)}',
                              style: text.bodySmall?.copyWith(
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            if (ticker.changePercent24h != null)
                              ChangeText(percent: ticker.changePercent24h),
                          ],
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _Stat(
                        label: l.communityDiscussionDay,
                        value: '${coin.postsLastDay}',
                      ),
                      const SizedBox(width: 8),
                      _Stat(
                        label: l.communityDiscussionWeek,
                        value: '${coin.postsLastWeek}',
                      ),
                      const SizedBox(width: 8),
                      _Stat(
                        label: l.communityDiscussionLast,
                        value: last == null ? '--' : formatAge(l, last, now),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final cp = context.cp;
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        decoration: BoxDecoration(
          color: cp.raised,
          borderRadius: BorderRadius.circular(CpRadius.chip),
        ),
        child: Column(
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.labelSmall?.copyWith(color: cp.muted),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String categoryName(AppLocalizations l, OfficialCategory category) =>
    switch (category) {
      OfficialCategory.announcement => l.communityCategoryAnnouncement,
      OfficialCategory.platformUpdate => l.communityCategoryPlatformUpdate,
      OfficialCategory.education => l.communityCategoryEducation,
    };

/// Articles (D-99): the CryptoPilot team's official posts by category
/// (UC-44, BR-61), in the web's order of chips.
class ArticlesScreen extends ConsumerWidget {
  const ArticlesScreen({super.key});

  static const _categories = [
    OfficialCategory.education,
    OfficialCategory.platformUpdate,
    OfficialCategory.announcement,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(articlesProvider);
    final controller = ref.read(articlesProvider.notifier);
    Future<void> react(Future<ApiFailure?> Function() action) async {
      if (!ensureSignedIn(
        context,
        ref,
        title: l.communitySignInTitle,
        body: l.communitySignInBody,
      )) {
        return;
      }
      final failure = await action();
      if (failure == null || !context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(failureText(l, failure))));
    }

    final chips = SingleChildScrollView(
      key: const Key('articles-categories'),
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(CpSpace.page, 0, CpSpace.page, 8),
      child: Row(
        children: [
          for (final category in [null, ..._categories])
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                key: Key('articles-${category?.wire ?? 'ALL'}'),
                label: Text(
                  category == null
                      ? l.communityArticlesAll
                      : categoryName(l, category),
                ),
                selected: state.category == category,
                onSelected: (_) => controller.setCategory(category),
              ),
            ),
        ],
      ),
    );
    final items = state.items;
    final Widget body;
    if (items == null && state.failure != null) {
      body = _ErrorBody(failure: state.failure!, onRetry: controller.load);
    } else if (items == null) {
      body = const ListSkeleton();
    } else if (items.isEmpty) {
      body = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          EmptyState(
            key: const Key('articles-empty'),
            icon: Icons.menu_book_outlined,
            message: l.communityArticlesEmpty,
          ),
        ],
      );
    } else {
      body = NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.metrics.extentAfter < 400) unawaited(controller.loadMore());
          return false;
        },
        child: ListView.separated(
          key: const Key('articles-list'),
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: items.length + (state.loadingMore ? 1 : 0),
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (_, i) {
            if (i == items.length) {
              return const Padding(
                padding: EdgeInsets.all(CpSpace.lg),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final post = items[i];
            return PostCard(
              post: post,
              onLike: () => unawaited(react(() => controller.toggleLike(post))),
              onSave: () => unawaited(react(() => controller.toggleSave(post))),
            );
          },
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(l.communityNavArticles)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Subtitle(l.communityArticlesSubtitle),
          chips,
          Expanded(
            child: RefreshIndicator(onRefresh: controller.load, child: body),
          ),
        ],
      ),
    );
  }
}

/// Community Rules (D-99), the web's article: what belongs here, how to
/// report and what the moderators do (UC-42, UC-43). Anyone reads it.
class RulesScreen extends StatelessWidget {
  const RulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    final text = Theme.of(context).textTheme;
    final sections = <(String, String, List<(String, String)>)>[
      (l.communityRulesNotAdviceTitle, l.communityRulesNotAdviceBody, []),
      (l.communityRulesIpTitle, l.communityRulesIpBody, []),
      (
        l.communityRulesRespectTitle,
        l.communityRulesRespectBody,
        [
          (l.communityRulesThreatsTitle, l.communityRulesThreatsBody),
          (l.communityRulesInsultsTitle, l.communityRulesInsultsBody),
          (l.communityRulesHarassmentTitle, l.communityRulesHarassmentBody),
          (l.communityRulesVulgarTitle, l.communityRulesVulgarBody),
        ],
      ),
      (l.communityRulesPromotionTitle, l.communityRulesPromotionBody, []),
      (l.communityRulesSpamTitle, l.communityRulesSpamBody, []),
      (l.communityRulesScamsTitle, l.communityRulesScamsBody, []),
      (l.communityRulesManipulationTitle, l.communityRulesManipulationBody, []),
      (l.communityRulesIllegalTitle, l.communityRulesIllegalBody, []),
      (l.communityRulesBotsTitle, l.communityRulesBotsBody, []),
      (l.communityRulesSourcesTitle, l.communityRulesSourcesBody, []),
      (l.communityRulesPersonalTitle, l.communityRulesPersonalBody, []),
    ];
    final body = text.bodyMedium?.copyWith(height: 1.5);
    final related = [
      (l.communityRulesRelatedArticles, CommunityPages.articles),
      (l.communityRulesRelatedTopics, CommunityPages.topics),
      (l.communityRulesRelatedAcademy, '/academy'),
      (l.communityRulesRelatedGlossary, '/academy/glossary'),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l.communityNavRules)),
      body: ListView(
        key: const Key('rules'),
        padding: const EdgeInsets.fromLTRB(CpSpace.page, 16, CpSpace.page, 32),
        children: [
          Row(
            children: [
              Icon(Icons.verified_user_outlined, size: 16, color: cp.primary),
              const SizedBox(width: 6),
              Text(
                'CryptoPilot',
                style: text.labelMedium?.copyWith(color: cp.primary),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Semantics(
            header: true,
            child: Text(l.communityRulesTitle, style: text.titleLarge),
          ),
          Text(
            l.communityRulesUpdated,
            style: text.bodySmall?.copyWith(color: cp.muted),
          ),
          const SizedBox(height: 16),
          Text(l.communityRulesIntro, style: body),
          const SizedBox(height: 12),
          _Notice(text: l.communityRulesEnforcement),
          for (final (i, (title, sectionBody, items)) in sections.indexed) ...[
            const SizedBox(height: 24),
            Semantics(
              header: true,
              child: Text('${i + 1}. $title', style: text.titleMedium),
            ),
            const SizedBox(height: 6),
            Text(sectionBody, style: body),
            if (items.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.only(left: 12),
                decoration: BoxDecoration(
                  border: Border(left: BorderSide(color: cp.primary, width: 2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final (itemTitle, itemBody) in items) ...[
                      const SizedBox(height: 6),
                      Text(
                        itemTitle,
                        style: text.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(itemBody, style: body),
                    ],
                  ],
                ),
              ),
          ],
          const SizedBox(height: 28),
          Container(
            key: const Key('rules-report'),
            padding: const EdgeInsets.all(CpSpace.lg),
            decoration: BoxDecoration(
              color: cp.raised,
              borderRadius: BorderRadius.circular(CpRadius.group),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.flag_outlined, size: 18, color: cp.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          l.communityRulesReportTitle,
                          style: text.titleSmall,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(l.communityRulesReportBody, style: body),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.gavel, size: 16, color: cp.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l.communityRulesNextTitle,
                        style: text.titleSmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(l.communityRulesEnforcement, style: body),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Semantics(
            header: true,
            child: Text(
              l.communityRulesRelated,
              style: text.labelLarge?.copyWith(color: cp.muted),
            ),
          ),
          for (final (label, path) in related)
            ListTile(
              key: Key('rules-related-$path'),
              contentPadding: EdgeInsets.zero,
              title: Text(label),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => unawaited(context.push(path)),
            ),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final cp = context.cp;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: cp.warning.withValues(alpha: 0.12),
        border: Border.all(color: cp.warning.withValues(alpha: 0.5)),
        borderRadius: BorderRadius.circular(CpRadius.input),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5),
      ),
    );
  }
}
