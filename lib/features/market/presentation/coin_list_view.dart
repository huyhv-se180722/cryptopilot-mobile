import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/api_failure.dart';
import '../../../core/errors/message_text.dart';
import '../../../core/format/decimal_format.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/cp_colors.dart';
import '../../../core/theme/cp_tokens.dart';
import '../../../core/widgets/change_chip.dart';
import '../../../core/widgets/empty_state.dart';
import '../application/market_board.dart';
import '../application/market_overview.dart';
import '../data/market_repository.dart';
import '../domain/coin_market.dart';
import '../domain/market.dart';
import 'market_widgets.dart';
import 'pair_actions.dart';

enum CoinSort { top, gainers, losers }

/// The Coins list of the Markets tab (A-67, T-137), as the web's board:
/// rank, logo, name, live price and 24 h change, the market cap and the
/// 7 d change from the live price, and a 7-day line.
class CoinListView extends ConsumerStatefulWidget {
  const CoinListView({super.key});

  @override
  ConsumerState<CoinListView> createState() => _CoinListViewState();
}

class _CoinListViewState extends ConsumerState<CoinListView> {
  CoinSort _sort = CoinSort.top;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    final overview = ref.watch(marketOverviewProvider);
    // The Spot and Futures tickers stream while the list shows: a coin
    // listed on Futures only takes its mark price, as on the web.
    final spot = ref.watch(
      marketBoardProvider(Market.spot).select((s) => s.tickers),
    );
    final futures = ref.watch(
      marketBoardProvider(Market.futures).select((s) => s.tickers),
    );
    final spotPairs =
        ref.watch(
          marketRepositoryProvider(Market.spot).select((s) => s.pairs),
        ) ??
        const <MarketPair>[];
    final futuresPairs =
        ref.watch(
          marketRepositoryProvider(Market.futures).select((s) => s.pairs),
        ) ??
        const <MarketPair>[];
    // Where a row leads: its Spot pair's analysis, else its Futures one.
    MarketPair? pairOf(CoinRow coin) =>
        spotPairs.where((p) => p.symbol == coin.spotSymbol).firstOrNull ??
        futuresPairs.where((p) => p.symbol == coin.futuresSymbol).firstOrNull;

    final Widget body;
    if (overview case AsyncValue(:final error?, hasValue: false)) {
      body = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: CpSpace.xl * 2),
        children: [
          ErrorState(
            message: error is ApiFailure ? failureText(l, error) : l.msg41,
            onRetry: () => ref.invalidate(marketOverviewProvider),
          ),
        ],
      );
    } else if (overview.value case final o?) {
      final rows = orderCoins(
        [
          for (final coin in o.coins)
            (
              coin,
              coinFigures(
                coin,
                spot[coin.spotSymbol],
                futures[coin.futuresSymbol],
              ),
            ),
        ],
        gainers: switch (_sort) {
          CoinSort.top => null,
          CoinSort.gainers => true,
          CoinSort.losers => false,
        },
      );
      body = rows.isEmpty
          ? ListView(
              children: [
                const SizedBox(height: 64),
                EmptyState(message: l.msg41, icon: Icons.search_off),
              ],
            )
          : ListView.separated(
              key: const Key('coin-list'),
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: rows.length + 1,
              separatorBuilder: (_, _) => Divider(height: 1, color: cp.border),
              itemBuilder: (_, i) => i == rows.length
                  ? Padding(
                      padding: const EdgeInsets.all(CpSpace.page),
                      child: Text(
                        l.coinsSource,
                        textAlign: TextAlign.center,
                        style: Theme.of(
                          context,
                        ).textTheme.bodySmall?.copyWith(color: cp.faint),
                      ),
                    )
                  : _CoinRow(
                      coin: rows[i].$1,
                      figures: rows[i].$2,
                      pair: pairOf(rows[i].$1),
                    ),
            );
    } else {
      body = const ListSkeleton();
    }

    return Column(
      children: [
        // Left-aligned like the other filters, no check mark (D-163).
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              CpSpace.page,
              CpSpace.sm,
              CpSpace.page,
              CpSpace.xs,
            ),
            child: Wrap(
              spacing: CpSpace.sm,
              children: [
                for (final (sort, label) in [
                  (CoinSort.top, l.coinsTop),
                  (CoinSort.gainers, l.coinsGainers),
                  (CoinSort.losers, l.coinsLosers),
                ])
                  ChoiceChip(
                    key: Key('coins-sort-${sort.name}'),
                    showCheckmark: false,
                    label: Text(label),
                    selected: _sort == sort,
                    onSelected: (_) => setState(() => _sort = sort),
                  ),
              ],
            ),
          ),
        ),
        const _ColumnHeader(),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async => ref.invalidate(marketOverviewProvider),
            child: body,
          ),
        ),
      ],
    );
  }
}

/// The 7-day line's width: narrower under 400 dp so the cap and the 7-day
/// change beside it stay readable at 360 dp (device check, T-151).
double sparkWidth(BuildContext context) =>
    MediaQuery.sizeOf(context).width < 400 ? 44 : 64;

/// The column names over the coin rows (D-163, after CoinMarketCap).
class _ColumnHeader extends StatelessWidget {
  const _ColumnHeader();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final style = Theme.of(
      context,
    ).textTheme.labelSmall?.copyWith(color: context.cp.faint);
    return ExcludeSemantics(
      child: Padding(
        key: const Key('coins-header'),
        padding: const EdgeInsets.fromLTRB(CpSpace.lg, 4, CpSpace.lg, 4),
        child: Row(
          children: [
            SizedBox(width: 26, child: Text('#', style: style)),
            Expanded(
              child: Text(
                l.coinsHeadCoin,
                style: style,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(
              width: sparkWidth(context),
              child: Text(
                l.coinsHead7d,
                style: style,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(width: 8),
            Text(l.coinsHeadPrice, style: style),
          ],
        ),
      ),
    );
  }
}

class _CoinRow extends StatelessWidget {
  const _CoinRow({required this.coin, required this.figures, this.pair});

  final CoinRow coin;
  final CoinFigures figures;
  final MarketPair? pair;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    final text = Theme.of(context).textTheme;
    final f = figures;
    final week = f.change7d;
    final weekColor = switch (directionOf(week)) {
      Direction.up => cp.positive,
      Direction.down => cp.negative,
      Direction.flat => cp.muted,
    };
    final pair = this.pair;
    return InkWell(
      key: Key('coin-${coin.symbol}'),
      onTap: pair == null ? null : () => openPairAnalysis(context, pair),
      // v4 (D-168): at least 60 dp, the change on a quiet tint.
      child: Container(
        constraints: const BoxConstraints(minHeight: 60),
        padding: const EdgeInsets.fromLTRB(CpSpace.lg, 10, CpSpace.lg, 10),
        child: Row(
          children: [
            SizedBox(
              width: 26,
              child: Text(
                coin.rank == null ? '' : '${coin.rank}',
                style: text.labelSmall?.copyWith(color: cp.muted),
              ),
            ),
            CoinLogo(symbol: coin.symbol, url: coin.logoUrl, size: 32),
            const SizedBox(width: CpSpace.sm + 2),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    coin.symbol,
                    style: text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: l.coinsCap(
                            f.marketCap == null
                                ? '--'
                                : '\$${formatCompact(f.marketCap)}',
                          ),
                        ),
                        const TextSpan(text: ' · '),
                        TextSpan(
                          text: l.coins7d(formatSignedPercent(week)),
                          style: TextStyle(color: weekColor),
                        ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(color: cp.muted),
                  ),
                ],
              ),
            ),
            if (coin.sparkline7d.length > 1)
              Semantics(
                label: l.coinsChart(coin.symbol),
                child: SizedBox(
                  width: sparkWidth(context),
                  height: 26,
                  child: CustomPaint(
                    key: Key('coin-line-${coin.symbol}'),
                    painter: _Sparkline(coin.sparkline7d, weekColor),
                  ),
                ),
              ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formatPrice(f.price, pair?.tickSize),
                  style: CpText.numbers(
                    text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: CpSpace.xs),
                ChangeChip.percent(f.change24h, minWidth: 64),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The 7-day closes as one line, scaled to the box.
class _Sparkline extends CustomPainter {
  _Sparkline(this.values, this.color);

  final List<double> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final low = values.reduce((a, b) => a < b ? a : b);
    final high = values.reduce((a, b) => a > b ? a : b);
    final span = high - low == 0 ? 1 : high - low;
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final x = size.width * i / (values.length - 1);
      final y = size.height - (values[i] - low) / span * size.height;
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(_Sparkline old) =>
      old.values != values || old.color != color;
}
