import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/message_text.dart';
import '../../../core/format/decimal_format.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/cp_colors.dart';
import '../../../core/theme/cp_tokens.dart';
import '../../../core/widgets/change_chip.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/list_row.dart';
import '../../../core/widgets/pair_label.dart';
import '../application/market_overview.dart';
import '../application/market_board.dart';
import '../domain/market.dart';
import 'coin_list_view.dart';
import 'market_overview_strip.dart';
import 'market_widgets.dart';
import 'pair_actions.dart';
import '../../../core/widgets/account_button.dart';

/// The segments of the Markets tab.
/// In tab order; Coins last so the earlier indexes stay (T-137).
enum MarketsSegment { watchlist, spot, futures, coins }

/// The tabs as shown. The mockup's Watchlist, Coins, Spot, Futures order
/// scrolls the Watchlist tab off a 360 dp bar when Spot opens first, so the
/// order stays (T-151, plan 8b); one list keeps the tabs and pages aligned.
const marketsTabOrder = MarketsSegment.values;

/// A request to show a segment, e.g. Home's "See all" of its watchlist; the
/// Markets tab follows it and clears it.
final marketsSegmentRequestProvider =
    NotifierProvider<MarketsSegmentRequest, MarketsSegment?>(
      MarketsSegmentRequest.new,
    );

class MarketsSegmentRequest extends Notifier<MarketsSegment?> {
  @override
  MarketsSegment? build() => null;

  void request(MarketsSegment segment) => state = segment;

  void clear() => state = null;
}

/// The Markets tab: Watchlist (SCR-12) first, as the exchanges put their
/// favourites, then SCR-09 Spot and Futures.
class MarketsScreen extends StatelessWidget {
  const MarketsScreen({
    this.watchlist,
    this.actions = const [],
    this.guest = false,
    super.key,
  });

  /// A guest reads the public markets (T-161): no Watchlist, alerts or
  /// account, which are a Trader's.
  final bool guest;

  /// The watchlist segment; filled by T-089 slice 3.
  final Widget? watchlist;

  /// Header actions other features add (the bell), composed by the router.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final segments = [
      for (final segment in marketsTabOrder)
        if (!guest || segment != MarketsSegment.watchlist) segment,
    ];
    return DefaultTabController(
      length: segments.length,
      initialIndex: segments.indexOf(MarketsSegment.spot),
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.navMarkets),
          actions: [
            if (!guest)
              IconButton(
                key: const Key('open-alerts'),
                tooltip: l.navAlerts,
                icon: const Icon(Icons.alarm),
                onPressed: () => context.push('/alerts'),
              ),
            ...actions,
            if (!guest) const AccountButton(),
          ],
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              for (final segment in segments)
                switch (segment) {
                  MarketsSegment.watchlist => Tab(text: l.marketWatchlist),
                  MarketsSegment.coins => Tab(
                    key: const Key('markets-coins'),
                    text: l.marketCoins,
                  ),
                  MarketsSegment.spot => Tab(text: l.marketSpot),
                  MarketsSegment.futures => Tab(text: l.marketFutures),
                },
            ],
          ),
        ),
        body: _FollowSegmentRequests(
          segments: segments,
          child: TabBarView(
            children: [
              for (final segment in segments)
                switch (segment) {
                  MarketsSegment.watchlist =>
                    watchlist ?? Center(child: Text(l.tabComingTitle)),
                  MarketsSegment.coins => const CoinListView(),
                  MarketsSegment.spot => const MarketBoardView(
                    market: Market.spot,
                  ),
                  MarketsSegment.futures => const MarketBoardView(
                    market: Market.futures,
                  ),
                },
            ],
          ),
        ),
      ),
    );
  }
}

class _FollowSegmentRequests extends ConsumerStatefulWidget {
  const _FollowSegmentRequests({required this.segments, required this.child});

  final List<MarketsSegment> segments;
  final Widget child;

  @override
  ConsumerState<_FollowSegmentRequests> createState() =>
      _FollowSegmentRequestsState();
}

class _FollowSegmentRequestsState
    extends ConsumerState<_FollowSegmentRequests> {
  void _follow(MarketsSegment? segment) {
    if (segment == null) return;
    final index = widget.segments.indexOf(segment);
    if (index >= 0) DefaultTabController.of(context).animateTo(index);
    ref.read(marketsSegmentRequestProvider.notifier).clear();
  }

  @override
  void initState() {
    super.initState();
    // A request made before the tab was first built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _follow(ref.read(marketsSegmentRequestProvider));
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(marketsSegmentRequestProvider, (_, next) => _follow(next));
    return widget.child;
  }
}

class MarketBoardView extends ConsumerWidget {
  const MarketBoardView({required this.market, super.key});

  final Market market;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final provider = marketBoardProvider(market);
    // Everything but the prices: each row listens to its own ticker, and the
    // rows keep their list while the order stays (T-138).
    ref.watch(
      provider.select(
        (b) => (b.pairs, b.failure, b.rows, b.delayed, b.sort, b.descending),
      ),
    );
    final board = ref.read(provider);
    final notifier = ref.read(provider.notifier);
    final rows = board.rows;

    final Widget body;
    if (board.pairs == null && board.failure != null) {
      body = SliverFillRemaining(
        hasScrollBody: false,
        child: ErrorState(
          message: failureText(l, board.failure!),
          onRetry: notifier.load,
        ),
      );
    } else if (board.pairs == null) {
      body = const SliverFillRemaining(child: ListSkeleton());
    } else if (rows.isEmpty) {
      body = SliverFillRemaining(
        hasScrollBody: false,
        child: EmptyState(message: l.msg41, icon: Icons.search_off),
      );
    } else {
      body = SliverList.builder(
        itemCount: rows.length,
        itemBuilder: (_, index) => MarketRow(pair: rows[index]),
      );
    }

    // v4 (D-168): the market's figures, the search, the movers and the
    // presets scroll away with the list; the column heads stay pinned.
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(marketOverviewProvider);
        await notifier.refresh();
      },
      child: CustomScrollView(
        key: PageStorageKey('board-${market.path}'),
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          const SliverToBoxAdapter(child: MarketOverviewStrip()),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                CpSpace.page,
                CpSpace.md,
                CpSpace.page,
                CpSpace.xs,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: Key('search-${market.path}'),
                      onChanged: notifier.search,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        isDense: true,
                        prefixIcon: const Icon(Icons.search, size: 20),
                        hintText: l.marketSearch,
                      ),
                    ),
                  ),
                  const SizedBox(width: CpSpace.md),
                  LiveBadge(delayed: board.delayed),
                ],
              ),
            ),
          ),
          // The web works its movers out of the Spot pairs only: a Futures
          // update carries no 24 h change unless its trading streams are on.
          if (market == Market.spot && board.pairs != null)
            SliverToBoxAdapter(child: _MoversStrip(market: market)),
          SliverToBoxAdapter(
            child: _Presets(
              market: market,
              sort: board.sort,
              descending: board.descending,
              onPreset: notifier.preset,
            ),
          ),
          SliverPersistentHeader(
            pinned: true,
            delegate: _PinnedHead(
              child: _SortHeader(
                board: board,
                onSort: notifier.toggleSort,
                market: market,
              ),
            ),
          ),
          body,
        ],
      ),
    );
  }
}

/// The largest rise, the largest fall and the most traded pair of the
/// market (as the web's `topMovers`), each a way into its analysis.
class _MoversStrip extends ConsumerWidget {
  const _MoversStrip({required this.market});

  final Market market;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    final text = Theme.of(context).textTheme;
    // Rebuilt only when a mover or its figure changes, not on every push.
    final movers = ref.watch(
      marketBoardProvider(market).select((b) {
        final m = boardMovers(b.pairs ?? const [], b.tickers);
        return (m.gainer, m.loser, m.volume);
      }),
    );
    final (gainer, loser, volume) = movers;

    Widget cell(
      String label,
      BoardMover? mover,
      String Function(String) figure,
      Color? color,
      Key key,
    ) {
      final pair = mover?.pair;
      final content = Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: CpSpace.md,
          vertical: CpSpace.sm + 2,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.bodySmall?.copyWith(color: cp.faint),
            ),
            const SizedBox(height: 3),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: mover == null
                  ? Text('--', style: text.titleSmall)
                  : Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: '${mover.pair.baseAsset} '),
                          TextSpan(
                            text: figure(mover.value),
                            style: TextStyle(color: color),
                          ),
                        ],
                      ),
                      maxLines: 1,
                      style: CpText.numbers(
                        text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
            ),
          ],
        ),
      );
      return Expanded(
        child: pair == null
            ? content
            : InkWell(
                key: key,
                onTap: () => openPairAnalysis(context, pair),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: content,
                ),
              ),
      );
    }

    return Padding(
      key: const Key('market-movers'),
      padding: const EdgeInsets.fromLTRB(
        CpSpace.page,
        CpSpace.sm,
        CpSpace.page,
        0,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: cp.border),
          borderRadius: BorderRadius.circular(CpRadius.group),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(CpRadius.group),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                cell(
                  l.coinsGainers,
                  gainer,
                  formatSignedPercent,
                  cp.positive,
                  const Key('mover-gainer'),
                ),
                VerticalDivider(width: 1, color: cp.border),
                cell(
                  l.coinsLosers,
                  loser,
                  formatSignedPercent,
                  cp.negative,
                  const Key('mover-loser'),
                ),
                VerticalDivider(width: 1, color: cp.border),
                cell(
                  l.overviewVolume,
                  volume,
                  formatCompact,
                  null,
                  const Key('mover-volume'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Top / Gainers / Losers, the web's coin list views, as preset orders on
/// the board's own sort: Top is the administrator's order, Gainers the
/// 24 h change falling, Losers rising. A header sort selects none of them.
class _Presets extends StatelessWidget {
  const _Presets({
    required this.market,
    required this.sort,
    required this.descending,
    required this.onPreset,
  });

  final Market market;
  final BoardSort sort;
  final bool descending;
  final void Function(BoardSort, {bool descending}) onPreset;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final presets = [
      ('top', l.coinsTop, BoardSort.none, true),
      ('gainers', l.coinsGainers, BoardSort.change, true),
      ('losers', l.coinsLosers, BoardSort.change, false),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        CpSpace.page,
        CpSpace.sm,
        CpSpace.page,
        0,
      ),
      child: Wrap(
        spacing: CpSpace.sm,
        runSpacing: CpSpace.xs,
        children: [
          for (final (id, label, key, down) in presets)
            ChoiceChip(
              key: Key('preset-$id-${market.path}'),
              label: Text(label),
              showCheckmark: false,
              selected:
                  sort == key && (key == BoardSort.none || descending == down),
              onSelected: (_) => onPreset(key, descending: down),
            ),
        ],
      ),
    );
  }
}

/// The column heads, pinned at the top of the list while it scrolls.
class _PinnedHead extends SliverPersistentHeaderDelegate {
  _PinnedHead({required this.child});

  final Widget child;

  static const _height = 49.0;

  @override
  double get minExtent => _height;

  @override
  double get maxExtent => _height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) =>
      DecoratedBox(
        decoration: BoxDecoration(
          color: context.cp.bg,
          border: Border(bottom: BorderSide(color: context.cp.border)),
        ),
        child: child,
      );

  @override
  bool shouldRebuild(_PinnedHead old) => old.child != child;
}

class _SortHeader extends StatelessWidget {
  const _SortHeader({
    required this.board,
    required this.onSort,
    required this.market,
  });

  final MarketBoardState board;
  final void Function(BoardSort) onSort;
  final Market market;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    Widget head(
      String label,
      BoardSort key, {
      TextAlign align = TextAlign.start,
    }) {
      final active = board.sort == key;
      final icon = !active
          ? Icons.unfold_more
          : (board.descending ? Icons.arrow_downward : Icons.arrow_upward);
      final style = Theme.of(context).textTheme.labelSmall?.copyWith(
        color: active ? context.cp.text : context.cp.faint,
        fontWeight: active ? FontWeight.w600 : FontWeight.w500,
      );
      return InkWell(
        key: Key('sort-${key.name}-${market.path}'),
        onTap: () => onSort(key),
        // 48 dp high and wide, a whole tap target (T-155; was 32), also
        // when a large text size leaves the column little room; the height
        // is set, not left to the line height (T-172).
        child: Container(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  label,
                  style: style,
                  textAlign: align,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(icon, size: 12, color: style?.color),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: CpSpace.page),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: head(l.marketSortVolume, BoardSort.volume),
            ),
          ),
          // Price over change in the rows: both sorts at the right edge, in
          // at most half the row, so the pair column keeps its room at any
          // text size.
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Flexible(child: head(l.marketSortPrice, BoardSort.price)),
                const SizedBox(width: 8),
                Flexible(child: head(l.marketSortChange, BoardSort.change)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One pair: base/quote and volume (Futures: funding) on the left, the price
/// over the 24 h change as coloured text on the right (D-163). Reports itself as
/// visible while built on a shown tab, so the Delayed fallback reads only
/// what is on screen (a hidden tab or a route pushed over it turns
/// [TickerMode] off, which also pauses the row's ticker, T-138).
class MarketRow extends ConsumerStatefulWidget {
  const MarketRow({required this.pair, super.key});

  final MarketPair pair;

  @override
  ConsumerState<MarketRow> createState() => _MarketRowState();
}

class _MarketRowState extends ConsumerState<MarketRow> {
  late final MarketBoard _board;
  bool _shown = false;

  @override
  void initState() {
    super.initState();
    _board = ref.read(marketBoardProvider(widget.pair.market).notifier);
  }

  @override
  void dispose() {
    _board.markVisible(widget.pair.symbol, visible: false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shown = TickerMode.valuesOf(context).enabled;
    if (shown != _shown) {
      _shown = shown;
      // Only a set of symbols the next REST round reads; no state changes.
      _board.markVisible(widget.pair.symbol, visible: shown);
    }
    final l = AppLocalizations.of(context);
    final pair = widget.pair;
    final text = Theme.of(context).textTheme;
    final ticker = ref.watch(
      marketBoardProvider(pair.market).select((s) => s.tickers[pair.symbol]),
    );
    final futures = pair.market == Market.futures;
    final secondary = futures
        ? l.marketFundingShort(formatFractionAsPercent(ticker?.fundingRate))
        : l.marketVolumeShort(formatCompact(ticker?.quoteVolume24h));
    // v4 (D-168): a 60 dp row under a hairline, the price over its change
    // on a quiet tint.
    return ListRow(
      key: Key('row-${pair.market.path}-${pair.symbol}'),
      onTap: () => openPairAnalysis(context, pair),
      leading: CoinLogo(symbol: pair.baseAsset, url: pair.logoUrl, size: 32),
      title: PairLabel(
        base: pair.baseAsset,
        quote: pair.quoteAsset,
        tag: futures ? l.marketPerpetual : null,
        style: text.titleMedium,
      ),
      subtitle: Text(secondary, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            formatPrice(ticker?.displayPrice, pair.tickSize),
            textAlign: TextAlign.right,
            style: CpText.numbers(
              text.titleMedium?.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(height: CpSpace.xs),
          ChangeChip.percent(ticker?.changePercent24h, minWidth: 72),
        ],
      ),
    );
  }
}
