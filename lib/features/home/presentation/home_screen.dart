import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/session_controller.dart';
import '../../../core/errors/api_failure.dart';
import '../../../core/errors/message_text.dart';
import '../../../core/format/age_format.dart';
import '../../../core/format/decimal_format.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/cp_colors.dart';
import '../../../core/theme/cp_tokens.dart';
import '../../academy/data/academy_progress_repository.dart';
import '../../community/domain/community.dart';
import '../../community/presentation/community_widgets.dart';
import '../../journal/domain/performance.dart';
import '../../paper/application/home_demo.dart';
import '../../paper/domain/paper.dart' as paper show EquityPoint, PaperEquity;
import '../../market/data/market_repository.dart';
import '../../market/domain/market.dart';
import '../../market/presentation/market_widgets.dart';
import '../../market/presentation/markets_screen.dart';
import '../../market/presentation/pair_actions.dart';
import '../../news/domain/news.dart';
import '../../notifications/presentation/notification_bell.dart';
import '../../notifications/presentation/notification_format.dart';
import '../../notifications/presentation/notifications_screen.dart';
import '../../plans/domain/plan.dart';
import '../../watchlist/application/watchlist_controller.dart';
import '../../watchlist/domain/watchlist.dart';
import '../../watchlist/presentation/add_pair_sheet.dart';
import '../../watchlist/presentation/watchlist_view.dart';
import '../application/home_providers.dart';
import '../../../core/widgets/account_button.dart';
import '../../../core/widgets/brand_surfaces.dart';
import '../../../core/widgets/cp_tag.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/list_row.dart';
import '../../../core/widgets/metric_strip.dart';
import '../../../core/widgets/pair_label.dart';
import '../../../core/widgets/plan_track.dart';
import '../../../core/widgets/score_ring.dart';
import '../../../core/widgets/section_header.dart';

/// SCR-08 Trader Dashboard, the home tab (SRS: watchlist snapshot, active
/// plans and open positions, recent notifications, performance summary,
/// latest news). Only what the backend provides is shown, as on the web;
/// each block loads, fails and empties on its own; pull to refresh.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.navHome),
        actions: [
          IconButton(
            key: const Key('home-search'),
            tooltip: l.homeSearch,
            icon: const Icon(Icons.search),
            onPressed: () {
              ref
                  .read(marketsSegmentRequestProvider.notifier)
                  .request(MarketsSegment.spot);
              context.go('/markets');
            },
          ),
          IconButton(
            key: const Key('open-ai'),
            tooltip: l.aiTitle,
            icon: const Icon(Icons.auto_awesome),
            onPressed: () => context.push('/ai'),
          ),
          const NotificationBell(),
          const AccountButton(),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            refreshHome(ref),
            ref.read(watchlistControllerProvider.notifier).load(),
            ref.read(academyProgressProvider.notifier).load(),
            ref.refresh(homeDemoProvider.future),
          ]);
        },
        child: ListView(
          padding: const EdgeInsets.only(bottom: CpSpace.xl),
          children: [
            // v4 (D-168): the Demo card is the screen's one brand moment;
            // flat sections under it, parted by bands.
            const Padding(
              padding: EdgeInsets.fromLTRB(
                CpSpace.page,
                CpSpace.sm,
                CpSpace.page,
                0,
              ),
              child: _DemoCard(),
            ),
            const _WatchlistBlock(),
            const SectionBand(),
            const _PlansBlock(),
            const _ScoresBlock(),
            const SectionBand(),
            const _NotificationsBlock(),
            const SectionBand(),
            const _PerformanceBlock(),
            const SectionBand(),
            const _NewsBlock(),
            const SectionBand(),
            const _CommunityBlock(),
            const SectionBand(),
            const _AcademyCard(),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                CpSpace.page,
                CpSpace.lg,
                CpSpace.page,
                0,
              ),
              child: Text(
                l.msg42,
                key: const Key('home-disclaimer'),
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: context.cp.muted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A block of the dashboard: an upper-case label, an optional "See all ›",
/// its content; a flat section, not a framed card (D-163, look of D-168).
class _Block extends StatelessWidget {
  const _Block({
    required this.title,
    required this.child,
    this.onSeeAll,
    this.blockKey,
  });

  final String title;
  final Widget child;
  final VoidCallback? onSeeAll;
  final Key? blockKey;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      key: blockKey,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title,
          padding: const EdgeInsets.fromLTRB(
            CpSpace.page,
            CpSpace.md,
            CpSpace.sm,
            0,
          ),
          action: onSeeAll == null
              ? null
              : TextButton(
                  onPressed: onSeeAll,
                  // 48 dp high, a whole tap target (T-155).
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    minimumSize: const Size(48, 48),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(l.homeSeeAll),
                      const Icon(Icons.chevron_right, size: 18),
                    ],
                  ),
                ),
        ),
        child,
        const SizedBox(height: CpSpace.sm),
      ],
    );
  }
}

/// Nothing in a block, with at most one way forward.
class _Note extends StatelessWidget {
  const _Note(this.text, {this.action, this.icon = Icons.inbox_outlined});

  final String text;
  final Widget? action;
  final IconData icon;

  @override
  Widget build(BuildContext context) =>
      EmptyState(message: text, icon: icon, inline: true, action: action);
}

/// A failed block: what went wrong and Try again.
class _Failed extends StatelessWidget {
  const _Failed(this.error, this.retry);

  final Object error;
  final VoidCallback retry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = switch (error) {
      final ApiFailure failure => failureText(l, failure),
      _ => l.msg43(l.errorUnknownReference),
    };
    return ErrorState(message: text, onRetry: retry, inline: true);
  }
}

/// A block still reading: two grey rows in the shape of a list row.
class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context).commonLoading,
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: CpSpace.page,
        vertical: CpSpace.md,
      ),
      child: Column(
        children: [
          for (var i = 0; i < 2; i++)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: CpSpace.sm),
              child: Row(
                children: [
                  SkeletonBlock(width: 32, height: 32, radius: 16),
                  SizedBox(width: CpSpace.md),
                  SkeletonBlock(width: 110),
                  Spacer(),
                  SkeletonBlock(width: 64),
                ],
              ),
            ),
        ],
      ),
    ),
  );
}

class _WatchlistBlock extends ConsumerWidget {
  const _WatchlistBlock();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(watchlistControllerProvider);
    final watchlist = state.watchlist;
    Widget child;
    if (watchlist == null && state.failure != null) {
      child = _Failed(
        state.failure!,
        ref.read(watchlistControllerProvider.notifier).load,
      );
    } else if (watchlist == null) {
      child = const _Loading();
    } else if (watchlist.items.isEmpty) {
      child = _Note(
        l.homeWatchlistEmpty,
        icon: Icons.star_border,
        action: TextButton.icon(
          onPressed: () => showAddPairSheet(context),
          icon: const Icon(Icons.add),
          label: Text(l.watchAddPair),
        ),
      );
    } else {
      final items = watchlist.items.take(homeRows).toList();
      child = Column(
        children: [
          for (final (i, item) in items.indexed)
            _WatchRow(item: item, divider: i < items.length - 1),
        ],
      );
    }
    return _Block(
      blockKey: const Key('home-watchlist'),
      title: l.homeWatchlist,
      onSeeAll: () {
        ref
            .read(marketsSegmentRequestProvider.notifier)
            .request(MarketsSegment.watchlist);
        context.go('/markets');
      },
      child: child,
    );
  }
}

class _WatchRow extends ConsumerWidget {
  const _WatchRow({required this.item, this.divider = true});

  final WatchItem item;
  final bool divider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pair = pairFor(ref, item);
    final spot = pair?.market == Market.spot;
    final ticker = ref.watch(
      marketRepositoryProvider(
        Market.spot,
      ).select((s) => spot ? s.tickers[item.symbol] : null),
    );
    final text = Theme.of(context).textTheme;
    return ListRow(
      key: Key('home-watch-${item.symbol}'),
      divider: divider,
      onTap: pair == null ? null : () => openPairAnalysis(context, pair),
      leading: CoinLogo(
        symbol: pair?.baseAsset ?? item.symbol,
        url: pair?.logoUrl,
        size: 32,
      ),
      title: pair == null
          ? PairLabel.symbol(item.symbol, style: text.titleSmall)
          : PairLabel(
              base: pair.baseAsset,
              quote: pair.quoteAsset,
              style: text.titleSmall,
            ),
      // A Futures-only pair has no Spot price (M-09): a dash. Price over
      // its change (D-163); the change is coloured text with its sign.
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            formatPrice(ticker?.lastPrice, pair?.tickSize),
            style: CpText.numbers(
              text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 2),
          ChangeText(percent: ticker?.changePercent24h),
        ],
      ),
    );
  }
}

class _PlansBlock extends ConsumerStatefulWidget {
  const _PlansBlock();

  @override
  ConsumerState<_PlansBlock> createState() => _PlansBlockState();
}

class _PlansBlockState extends ConsumerState<_PlansBlock> {
  PlanTab _tab = PlanTab.active;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final plans = ref.watch(homePlansProvider(_tab));
    final active = ref.watch(homePlansProvider(PlanTab.active));
    final positions = ref.watch(openPositionsProvider);
    final activeCount = active.value?.total;
    final open = positions.value;

    final Widget child = switch (plans) {
      AsyncValue(:final value?) when value.items.isEmpty => _Note(
        _tab == PlanTab.active
            ? l.homePlansEmptyActive
            : l.homePlansEmptyExecuted,
        action: TextButton(
          key: const Key('home-create-plan'),
          // SCR-17 in the app (T-157).
          onPressed: () => unawaited(context.push('/plan/new')),
          child: Text(l.homeCreatePlan),
        ),
      ),
      AsyncValue(:final value?) => Column(
        children: [
          for (final (i, plan) in value.items.indexed)
            _PlanRow(plan: plan, divider: i < value.items.length - 1),
        ],
      ),
      AsyncValue(:final error?) => _Failed(
        error,
        () => ref.invalidate(homePlansProvider(_tab)),
      ),
      _ => const _Loading(),
    };

    return _Block(
      blockKey: const Key('home-plans'),
      title: l.homePlans,
      // The Plans tab of the app (T-091), no longer the web.
      onSeeAll: () => context.go('/plans'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              CpSpace.page,
              CpSpace.xs,
              CpSpace.page,
              0,
            ),
            child: SegmentedButton<PlanTab>(
              key: const Key('home-plan-tab'),
              segments: [
                ButtonSegment(
                  value: PlanTab.active,
                  label: Text(
                    activeCount == null
                        ? l.homePlansActive
                        : l.homePlansActiveCount(activeCount),
                  ),
                ),
                ButtonSegment(
                  value: PlanTab.executed,
                  label: Text(l.homePlansExecuted),
                ),
              ],
              selected: {_tab},
              showSelectedIcon: false,
              onSelectionChanged: (value) =>
                  setState(() => _tab = value.single),
            ),
          ),
          if (open != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                CpSpace.page,
                CpSpace.sm,
                CpSpace.page,
                0,
              ),
              child: Text(
                open.more
                    ? l.homeOpenPositionsMore(open.open)
                    : l.homeOpenPositions(open.open),
                key: const Key('home-open-positions'),
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: context.cp.muted),
              ),
            ),
          child,
        ],
      ),
    );
  }
}

String _planStatus(AppLocalizations l, PlanSummary plan) =>
    switch (plan.positionState) {
      PositionState.open => l.homePositionOpen,
      PositionState.closed => l.homePositionClosed,
      null => switch (plan.status) {
        PlanStatus.draft => l.planStatusDraft,
        PlanStatus.active => l.planStatusActive,
        PlanStatus.executed => l.planStatusExecuted,
        PlanStatus.cancelled => l.planStatusCancelled,
        PlanStatus.expired => l.planStatusExpired,
        PlanStatus.invalidated => l.planStatusInvalidated,
      },
    };

/// Where [now] sits on a plan's track, the share of the track from SL to
/// the entry, and the side the track reads from (D-168): null when a level
/// is not a number or SL and TP coincide.
({double position, double loss, bool short})? _trackOf(
  PlanSummary plan,
  String? now,
) {
  final stop = double.tryParse(plan.stopLoss ?? '');
  final target = double.tryParse(plan.takeProfit ?? '');
  final entry = double.tryParse(plan.entryPrice ?? '');
  if (stop == null || target == null || entry == null || stop == target) {
    return null;
  }
  final short = plan.direction == PlanDirection.short;
  // A short plan reads TP on the left, SL on the right (PlanTrack).
  final left = short ? target : stop;
  final right = short ? stop : target;
  double share(double value) => ((value - left) / (right - left)).clamp(0, 1);
  final entryShare = share(entry);
  return (
    position: share(double.tryParse(now ?? '') ?? entry),
    loss: (short ? 1 - entryShare : entryShare).clamp(0.1, 0.6),
    short: short,
  );
}

class _PlanRow extends ConsumerWidget {
  const _PlanRow({required this.plan, this.divider = true});

  final PlanSummary plan;
  final bool divider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    final text = Theme.of(context).textTheme;
    final pair = ref.watch(
      marketRepositoryProvider(plan.market).select(
        (s) => s.pairs?.where((p) => p.pairId == plan.pairId).firstOrNull,
      ),
    );
    String price(String? value) => formatPrice(value, pair?.tickSize);
    // The last price for the track's marker, read one way from Market.
    final now = pair == null
        ? null
        : ref.watch(
            marketRepositoryProvider(
              plan.market,
            ).select((s) => s.tickers[pair.symbol]?.displayPrice),
          );
    final long = plan.direction == PlanDirection.long;
    final track = _trackOf(plan, now);
    return InkWell(
      key: Key('home-plan-${plan.id}'),
      // SCR-18 (T-091).
      onTap: () => context.push('/plan/${Uri.encodeComponent(plan.id)}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: CpSpace.page),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: divider
                ? Border(bottom: BorderSide(color: cp.border))
                : null,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: CpSpace.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CoinLogo(
                      symbol: pair?.baseAsset ?? '…',
                      url: pair?.logoUrl,
                      size: 32,
                    ),
                    const SizedBox(width: CpSpace.md),
                    // Pair and market shrink first on a narrow phone.
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            pair?.symbol ?? '…',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            [
                              plan.market == Market.spot
                                  ? l.marketSpot
                                  : l.marketFutures,
                              if (plan.leverage != null) '${plan.leverage}x',
                            ].join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.bodySmall?.copyWith(color: cp.muted),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: CpSpace.sm),
                    CpTag(
                      long ? l.homeDirectionLong : l.homeDirectionShort,
                      color: long ? cp.positive : cp.negative,
                    ),
                    const SizedBox(width: CpSpace.sm),
                    Flexible(
                      child: Text(
                        _planStatus(l, plan),
                        maxLines: 2,
                        textAlign: TextAlign.end,
                        style: text.bodySmall?.copyWith(color: cp.muted),
                      ),
                    ),
                  ],
                ),
                if (track != null) ...[
                  const SizedBox(height: CpSpace.md),
                  PlanTrack(
                    position: track.position,
                    short: track.short,
                    lossZone: track.loss,
                    profitZone: ((1 - track.loss) * 0.4).clamp(0.1, 0.4),
                    semanticLabel: l.planLadderLabel(
                      price(plan.stopLoss),
                      price(plan.entryPrice),
                      price(plan.takeProfit),
                      price(now),
                    ),
                  ),
                ],
                const SizedBox(height: CpSpace.sm - 2),
                Text(
                  l.homePlanLevels(
                    price(plan.entryPrice),
                    price(plan.stopLoss),
                    price(plan.takeProfit),
                  ),
                  style: CpText.numbers(
                    text.bodySmall?.copyWith(color: cp.faint),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The setup scores of the watched pairs (BR-13, D-53), read with the
/// watchlist; a ring each, a tap opens the pair's analysis. Hidden until a
/// pair has a score, so Home never asks for more than the watchlist does.
class _ScoresBlock extends ConsumerWidget {
  const _ScoresBlock();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(watchlistControllerProvider);
    final rows = [
      for (final item in state.items.take(homeRows))
        if (state.scores[item.symbol] case final score?) (item, score),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionBand(),
        _Block(
          blockKey: const Key('home-scores'),
          title: l.analysisScoreTitle,
          child: Column(
            children: [
              for (final (i, (item, score)) in rows.indexed)
                _ScoreRow(
                  item: item,
                  score: score.score,
                  divider: i < rows.length - 1,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ScoreRow extends ConsumerWidget {
  const _ScoreRow({
    required this.item,
    required this.score,
    required this.divider,
  });

  final WatchItem item;
  final int? score;
  final bool divider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final pair = pairFor(ref, item);
    final value = score;
    return ListRow(
      key: Key('home-score-${item.symbol}'),
      divider: divider,
      onTap: pair == null ? null : () => openPairAnalysis(context, pair),
      leading: ScoreRing(
        score: value,
        semanticLabel: value == null
            ? l.watchScoreInsufficient
            : l.analysisScoreLabel('$value'),
      ),
      title: pair == null
          ? PairLabel.symbol(item.symbol)
          : PairLabel(base: pair.baseAsset, quote: pair.quoteAsset),
      trailing: ExcludeSemantics(
        child: Icon(Icons.chevron_right, color: context.cp.faint),
      ),
    );
  }
}

class _NotificationsBlock extends ConsumerWidget {
  const _NotificationsBlock();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final latest = ref.watch(homeNotificationsProvider);
    final Widget child = switch (latest) {
      AsyncValue(:final value?) when value.isEmpty => _Note(
        l.notificationsEmpty,
        icon: Icons.notifications_none,
      ),
      AsyncValue(:final value?) => Column(
        children: [
          for (final notification in value)
            NotificationRow(
              notification: notification,
              padding: const EdgeInsets.symmetric(
                horizontal: CpSpace.page,
                vertical: CpSpace.sm + 2,
              ),
            ),
        ],
      ),
      AsyncValue(:final error?) => _Failed(
        error,
        () => ref.invalidate(homeNotificationsProvider),
      ),
      _ => const _Loading(),
    };
    return _Block(
      blockKey: const Key('home-notifications'),
      title: l.notificationsTitle,
      onSeeAll: () => context.push('/notifications'),
      child: child,
    );
  }
}

class _PerformanceBlock extends ConsumerWidget {
  const _PerformanceBlock();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final summary = ref.watch(homePerformanceProvider);
    final Widget child = switch (summary) {
      AsyncValue(:final value?) when value.trades == 0 => _Note(
        l.homePerformanceEmpty,
        icon: Icons.insights_outlined,
      ),
      AsyncValue(:final value?) => _PerformanceFigures(summary: value),
      // A backend without the performance API (before T-051) answers 404,
      // with or without a problem body.
      AsyncValue(:final error?) when _notThere(error) => _Note(
        l.homePerformanceUnavailable,
        icon: Icons.insights_outlined,
      ),
      AsyncValue(:final error?) => _Failed(
        error,
        () => ref.invalidate(homePerformanceProvider),
      ),
      _ => const _Loading(),
    };
    return _Block(
      blockKey: const Key('home-performance'),
      title: l.homePerformance,
      // SCR-23 in the app (T-158).
      onSeeAll: () => unawaited(context.push('/performance')),
      child: child,
    );
  }
}

bool _notThere(Object error) => switch (error) {
  ProblemFailure(:final problem) => problem.status == 404,
  UnexpectedFailure(:final status) => status == 404,
  _ => false,
};

class _PerformanceFigures extends StatelessWidget {
  const _PerformanceFigures({required this.summary});

  final PerformanceSummary summary;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        CpSpace.page,
        CpSpace.sm,
        CpSpace.page,
        CpSpace.xs,
      ),
      child: MetricStrip([
        Metric(l.homePerformanceTrades, '${summary.trades}'),
        Metric(l.homePerformanceWinRate, formatRatioAsPercent(summary.winRate)),
        Metric(
          l.homePerformanceNetPnl,
          formatSignedDecimal(summary.totalNetPnl),
          valueKey: const Key('home-net-pnl'),
          valueColor: switch (directionOf(summary.totalNetPnl)) {
            Direction.up => cp.positive,
            Direction.down => cp.negative,
            Direction.flat => null,
          },
        ),
      ]),
    );
  }
}

class _NewsBlock extends ConsumerWidget {
  const _NewsBlock();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final news = ref.watch(homeNewsProvider);
    final Widget child = switch (news) {
      AsyncValue(:final value?) when value.isEmpty => _Note(
        l.homeNewsEmpty,
        icon: Icons.newspaper_outlined,
      ),
      AsyncValue(:final value?) => Column(
        children: [
          for (final (i, article) in value.indexed)
            _NewsRow(article: article, divider: i < value.length - 1),
        ],
      ),
      AsyncValue(:final error?) => _Failed(
        error,
        () => ref.invalidate(homeNewsProvider),
      ),
      _ => const _Loading(),
    };
    return _Block(
      blockKey: const Key('home-news'),
      title: l.homeNews,
      onSeeAll: () => context.push('/news'),
      child: child,
    );
  }
}

/// The community (A-64): the newest pinned post and the newest posts; See
/// all opens SCR-24, a row SCR-25.
class _CommunityBlock extends ConsumerWidget {
  const _CommunityBlock();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final posts = ref.watch(homeCommunityProvider);
    final Widget child = switch (posts) {
      AsyncValue(:final value?) when value.isEmpty => _Note(
        l.communityEmpty,
        icon: Icons.forum_outlined,
      ),
      AsyncValue(:final value?) => Column(
        children: [
          for (final (i, post) in value.indexed)
            _CommunityRow(post: post, divider: i < value.length - 1),
        ],
      ),
      AsyncValue(:final error?) => _Failed(
        error,
        () => ref.invalidate(homeCommunityProvider),
      ),
      _ => const _Loading(),
    };
    return _Block(
      blockKey: const Key('home-community'),
      title: l.communityTitle,
      onSeeAll: () => context.push('/community'),
      child: child,
    );
  }
}

class _CommunityRow extends ConsumerWidget {
  const _CommunityRow({required this.post, this.divider = true});

  final Post post;
  final bool divider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final now = ref.read(clockProvider)();
    return ListRow(
      key: Key('home-post-${post.id}'),
      divider: divider,
      onTap: () => context.push(postLocation(post.id)),
      title: Row(
        children: [
          if (post.official) ...[
            OfficialBadge(label: l.communityOfficial),
            const SizedBox(width: 6),
          ],
          Expanded(
            child: Text(
              post.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      subtitle: Text(
        [
          post.author.displayName ?? l.communityUnknownAuthor,
          formatAge(l, post.createdAt, now),
          l.communityLikesCount(compactCount(post.likeCount)),
          l.communityCommentsShort(compactCount(post.commentCount)),
        ].join(' · '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

/// The demo account (plan 9.1) as the screen's brand card (D-168): its
/// worth, today's PnL and the last seven days, or an invitation before it
/// is opened; the figures lead to Assets. White text on the hero gradient
/// keeps 4.5:1 on every stop, so the PnL is white with its sign, not green
/// or red (colour is never the only cue, D-163).
class _DemoCard extends ConsumerWidget {
  const _DemoCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final paper.PaperEquity? equity = ref.watch(homeDemoProvider).value;
    final pnl = equity?.todayPnl;
    final percent = equity?.todayPnlPercent;
    String signed(String value) =>
        '${value.startsWith('-') ? '' : '+'}${formatDecimal(value, 2)}';
    final line = [
      for (final point in equity?.history ?? const <paper.EquityPoint>[])
        ?double.tryParse(point.totalEquity),
    ];
    return BrandHero(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            key: const Key('home-demo'),
            borderRadius: BorderRadius.circular(CpRadius.button),
            onTap: () => context.go('/assets'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.homeDemo.toUpperCase(),
                  style: CpText.label.copyWith(color: context.cp.onBrandFill),
                ),
                if (equity == null) ...[
                  const SizedBox(height: CpSpace.sm),
                  Text(
                    l.homeDemoStart,
                    style: text.titleMedium?.copyWith(
                      color: context.cp.onBrandFill,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: CpSpace.xs),
                ] else ...[
                  const SizedBox(height: CpSpace.xs + 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: formatDecimal(equity.totalEquity, 2),
                            style: CpText.display,
                          ),
                          TextSpan(
                            text: ' USDT',
                            style: text.titleSmall?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      style: TextStyle(color: context.cp.onBrandFill),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    // No snapshot yet today: the backend sends null.
                    l.homeDemoToday(
                      pnl == null
                          ? '--'
                          : '${signed(pnl)}${percent == null ? '' : ' (${signed(percent)}%)'}',
                    ),
                    style: CpText.numbers(
                      text.bodyMedium?.copyWith(
                        color: context.cp.onBrandFill,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  if (line.length >= 2)
                    Padding(
                      padding: const EdgeInsets.only(top: CpSpace.sm),
                      child: ExcludeSemantics(
                        child: SizedBox(
                          key: const Key('home-demo-line'),
                          height: 44,
                          child: CustomPaint(
                            painter: _EquityLine(
                              line,
                              color: context.cp.onBrandFill,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
          if (equity != null) ...[
            const SizedBox(height: CpSpace.md),
            Row(
              children: [
                _HeroAction(
                  key: const Key('home-demo-trade'),
                  icon: Icons.swap_horiz,
                  label: l.navTrade,
                  onTap: () => context.go('/trade'),
                ),
                const SizedBox(width: CpSpace.sm),
                _HeroAction(
                  key: const Key('home-demo-plan'),
                  icon: Icons.assignment_outlined,
                  label: l.homeCreatePlan,
                  onTap: () => unawaited(context.push('/plan/new')),
                ),
                const SizedBox(width: CpSpace.sm),
                _HeroAction(
                  key: const Key('home-demo-pnl'),
                  icon: Icons.insights_outlined,
                  label: l.pnlPageTitle,
                  onTap: () => unawaited(context.push('/assets/pnl')),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// One of the three ways on from the Demo card: a translucent tile on the
/// gradient's dark end, at least 48 dp.
class _HeroAction extends StatelessWidget {
  const _HeroAction({
    required this.icon,
    required this.label,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final on = context.cp.onBrandFill;
    return Expanded(
      child: Material(
        color: on.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(CpRadius.input),
        child: InkWell(
          borderRadius: BorderRadius.circular(CpRadius.input),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: CpSpace.xs,
                vertical: CpSpace.sm,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 18, color: on),
                  const SizedBox(height: 3),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: on,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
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

/// The account's worth over the days asked for, a line with a soft fill,
/// scaled to its own range; decorative (the figures are written above).
class _EquityLine extends CustomPainter {
  _EquityLine(this.values, {required this.color});

  final List<double> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    var low = values.first, high = values.first;
    for (final v in values) {
      if (v < low) low = v;
      if (v > high) high = v;
    }
    final range = high - low;
    Offset at(int i) => Offset(
      size.width * i / (values.length - 1),
      // A flat week draws a level line in the middle.
      range == 0
          ? size.height / 2
          : 2 + (size.height - 4) * (1 - (values[i] - low) / range),
    );
    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < values.length; i++) {
      path.lineTo(at(i).dx, at(i).dy);
    }
    final fill = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas
      ..drawPath(
        fill,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color.withValues(alpha: 0.18), color.withValues(alpha: 0)],
          ).createShader(Offset.zero & size),
      )
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeJoin = StrokeJoin.round
          ..color = color.withValues(alpha: 0.9),
      );
  }

  @override
  bool shouldRepaint(_EquityLine old) =>
      old.color != color || !_sameValues(old.values, values);
}

bool _sameValues(List<double> a, List<double> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// The way into the Academy (D-155 (5)) with the beginner path progress.
class _AcademyCard extends ConsumerWidget {
  const _AcademyCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    final path = ref.watch(
      academyProgressProvider.select(
        (s) => switch (s.progress) {
          final p? => (done: p.pathCompleted, total: p.pathTotal),
          null => null,
        },
      ),
    );
    return ListRow(
      key: const Key('home-academy'),
      divider: false,
      onTap: () => context.push('/academy'),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: cp.primary.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(CpRadius.input),
        ),
        child: Icon(Icons.school_outlined, color: cp.primary, size: 22),
      ),
      title: Text(l.homeAcademy),
      subtitle: path == null
          ? Text(l.homeAcademyStart)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.homeAcademyPath(path.done, path.total)),
                const SizedBox(height: 6),
                ScoreBar(
                  fraction: path.total == 0 ? 0 : path.done / path.total,
                ),
              ],
            ),
      trailing: ExcludeSemantics(
        child: Icon(Icons.chevron_right, color: cp.faint),
      ),
    );
  }
}

class _NewsRow extends ConsumerWidget {
  const _NewsRow({required this.article, this.divider = true});

  final NewsArticle article;
  final bool divider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    final now = ref.read(clockProvider)();
    final sentiment = switch (article.sentiment) {
      NewsSentiment.bullish => l.newsBullish,
      NewsSentiment.neutral => l.newsNeutral,
      NewsSentiment.bearish => l.newsBearish,
      null => null,
    };
    return ListRow(
      key: Key('home-news-${article.id}'),
      divider: divider,
      onTap: () => context.push('/news/${Uri.encodeComponent(article.id)}'),
      title: Text(article.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Wrap(
          spacing: 6,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              [
                article.source,
                notificationAge(l, article.publishedAt, now),
              ].join(' · '),
            ),
            if (sentiment != null)
              CpTag(
                sentiment,
                color: switch (article.sentiment) {
                  NewsSentiment.bullish => cp.positive,
                  NewsSentiment.bearish => cp.negative,
                  _ => null,
                },
              ),
            if (article.coins.isNotEmpty) CpTag(article.coins.first),
          ],
        ),
      ),
    );
  }
}
