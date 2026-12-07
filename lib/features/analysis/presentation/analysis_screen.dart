import 'dart:async';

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
import '../../../core/widgets/pair_label.dart';
import '../../chart/application/chart_prefs.dart';
import '../../chart/presentation/chart_screen.dart';
import '../../chart/presentation/chart_surface.dart';
import '../../chart/presentation/chart_view.dart';
import '../../chart/presentation/indicator_sheet.dart';
import '../../market/data/market_repository.dart';
import '../../market/domain/candle.dart';
import '../../market/domain/market.dart';
import '../../market/presentation/market_widgets.dart';
import '../../market/presentation/pair_actions.dart';
import '../application/analysis_controller.dart';
import 'analysis_card.dart';
import 'futures_metrics_card.dart';
import 'futures_strip.dart';
import 'pair_news.dart';
import 'score_card.dart';
import 'stats_card.dart';

/// SCR-10 Spot pair analysis (SRS 3.3.2) and SCR-11 Futures pair analysis
/// (SRS 3.3.3): a Futures pair shows the same content on its own candles
/// plus mark, index and funding, and the open interest and long/short
/// charts.
/// The pair comes from the market board, so an unknown or disabled pair
/// says so and returns to SCR-09.
class AnalysisScreen extends ConsumerStatefulWidget {
  const AnalysisScreen({required this.market, required this.symbol, super.key});

  final Market market;
  final String symbol;

  @override
  ConsumerState<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends ConsumerState<AnalysisScreen> {
  /// SRS 3.3.2: 1h by default.
  Timeframe _tf = Timeframe.h1;
  bool _leaving = false;

  /// SRS 3.3.2: the pair is no longer available → say so, back to SCR-09.
  void _leave() {
    if (_leaving) return;
    _leaving = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final l = AppLocalizations.of(context);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l.analysisPairGone)));
      context.go('/markets');
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final board = marketRepositoryProvider(widget.market);
    final pairs = ref.watch(board.select((s) => s.pairs));
    final boardFailure = ref.watch(board.select((s) => s.failure));
    final pair = pairs?.where((p) => p.symbol == widget.symbol).firstOrNull;

    if (pair == null) {
      final Widget body;
      if (pairs != null) {
        _leave();
        body = _Message(l.analysisPairGone);
      } else if (boardFailure != null) {
        body = Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: BlockFailure(
              error: boardFailure,
              onRetry: () => ref.read(board.notifier).load(),
            ),
          ),
        );
      } else {
        body = const Center(
          key: Key('analysis-loading'),
          child: CircularProgressIndicator(),
        );
      }
      return Scaffold(
        appBar: AppBar(title: Text(widget.symbol)),
        body: body,
      );
    }

    final key = (market: widget.market, symbol: widget.symbol, tf: _tf);
    ref.listen(analysisControllerProvider(key).select((s) => s.pairGone), (
      _,
      gone,
    ) {
      if (gone) _leave();
    });
    final state = ref.watch(analysisControllerProvider(key));
    final live = ref.watch(board.select((s) => s.tickers[pair.symbol]));
    final ticker = switch ((live, state.ticker)) {
      (final Ticker known, final Ticker newer) => known.merge(newer),
      (final known, final newer) => newer ?? known,
    };
    final delayed = ref.watch(board.select((s) => s.delayed));
    final actions = ref.watch(pairActionsProvider);
    final askAi = ref.watch(askAiOnPairProvider);
    final futures = pair.market == Market.futures;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CoinLogo(symbol: pair.baseAsset, url: pair.logoUrl, size: 26),
            const SizedBox(width: CpSpace.sm),
            Flexible(
              child: PairLabel(
                base: pair.baseAsset,
                quote: pair.quoteAsset,
                tag: futures ? l.marketFutures : l.marketSpot,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ],
        ),
      ),
      body: state.pairGone
          ? _Message(l.analysisPairGone)
          : SingleChildScrollView(
              key: const Key('analysis-scroll'),
              padding: const EdgeInsets.only(bottom: CpSpace.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Header(pair: pair, ticker: ticker, delayed: delayed),
                  const SizedBox(height: CpSpace.sm),
                  if (state.notInPlan)
                    _NotInPlan(state: state)
                  else ...[
                    if (futures) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: CpSpace.page,
                        ),
                        child: FuturesStrip(pair: pair, ticker: ticker),
                      ),
                      const SizedBox(height: CpSpace.sm),
                    ],
                    _ChartBlock(
                      pair: pair,
                      timeframe: _tf,
                      state: state,
                      onTimeframe: (tf) => setState(() => _tf = tf),
                    ),
                    ScoreCard(
                      state: state,
                      onRetry: () => ref
                          .read(analysisControllerProvider(key).notifier)
                          .load(),
                    ),
                    StatsCard(pair: pair, ticker: ticker),
                    // Once the analysis was read: the metrics need the same
                    // plan (MSG29), so they are not asked for before it.
                    if (futures && state.analysis != null)
                      FuturesMetricsCard(pair: pair),
                    PairNews(coin: pair.baseAsset),
                  ],
                ],
              ),
            ),
      bottomNavigationBar: state.pairGone
          ? null
          : _ActionBar(
              pairActions: actions?.call(context, pair),
              onAskAi: askAi == null ? null : () => askAi(context, pair, _tf),
              // SCR-17 in the app (T-157), pre-filled with the pair and
              // the market (SRS 3.4.2).
              onCreatePlan: () => unawaited(
                context.push(
                  Uri(
                    path: '/plan/new',
                    queryParameters: {
                      'symbol': pair.symbol,
                      if (futures) 'market': 'futures',
                    },
                  ).toString(),
                ),
              ),
            ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(text, textAlign: TextAlign.center),
    ),
  );
}

/// The price, its 24 h change with a sign, Live / Delayed (CR-09) and the
/// day's range.
class _Header extends StatelessWidget {
  const _Header({
    required this.pair,
    required this.ticker,
    required this.delayed,
  });

  final MarketPair pair;
  final Ticker? ticker;
  final bool delayed;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final ticker = this.ticker;
    final hasRange = ticker?.high24h != null || ticker?.low24h != null;
    // v4 (D-168): the screen's one large figure, the change on a quiet
    // tint beside it.
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        CpSpace.page,
        CpSpace.xs,
        CpSpace.page,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    formatPrice(ticker?.displayPrice, pair.tickSize),
                    key: const Key('analysis-price'),
                    style: CpText.display.copyWith(
                      fontSize: 32,
                      color: context.cp.text,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: CpSpace.md),
              // Futures has no 24 h change (Q-91): nothing rather than "--".
              if (ticker?.changePercent24h != null)
                ChangeChip.percent(
                  ticker!.changePercent24h,
                  key: const Key('analysis-change'),
                  minWidth: 0,
                ),
              const Spacer(),
              LiveBadge(delayed: delayed),
            ],
          ),
          if (hasRange)
            Padding(
              padding: const EdgeInsets.only(top: CpSpace.xs + 2),
              child: Text(
                l.analysisDayRange(
                  formatPrice(ticker?.high24h, pair.tickSize),
                  formatPrice(ticker?.low24h, pair.tickSize),
                  formatCompact(ticker?.quoteVolume24h),
                ),
                style: CpText.numbers(
                  text.bodySmall?.copyWith(color: context.cp.muted),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The timeframes of BR-08, the indicator switches, the candle chart with
/// the BR-14 levels of the chart's timeframe and the note for a short
/// history.
class _ChartBlock extends ConsumerWidget {
  const _ChartBlock({
    required this.pair,
    required this.timeframe,
    required this.state,
    required this.onTimeframe,
  });

  final MarketPair pair;
  final Timeframe timeframe;
  final AnalysisState state;
  final ValueChanged<Timeframe> onTimeframe;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    final analysis = state.analysis;
    final lines = [
      if (analysis?.nearestResistance case final level?)
        ChartPriceLine(
          price: level,
          label: l.analysisResistance,
          color: cp.negative,
        ),
      if (analysis?.nearestSupport case final level?)
        ChartPriceLine(
          price: level,
          label: l.analysisSupport,
          color: cp.positive,
        ),
    ];
    // SRS 3.3.2: fewer than 200 closed candles.
    final short = analysis != null && analysis.indicators['ema200'] == null;
    String price(String? value) => formatPrice(value, pair.tickSize);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // v4 (D-168): underlined timeframe tabs over a hairline, the chart
        // tools at the right.
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: cp.border)),
          ),
          child: Padding(
            padding: const EdgeInsets.only(left: CpSpace.md),
            child: Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      key: const Key('analysis-timeframes'),
                      children: [
                        for (final tf in chartTimeframes)
                          _TimeframeTab(
                            label: tf.wire,
                            selected: tf == timeframe,
                            onTap: () => onTimeframe(tf),
                          ),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  key: const Key('open-indicators'),
                  tooltip: l.analysisIndicators,
                  icon: const Icon(Icons.tune),
                  onPressed: () => unawaited(showIndicatorSheet(context)),
                ),
                IconButton(
                  key: const Key('open-chart'),
                  tooltip: l.drawingOpenChart,
                  icon: const Icon(Icons.draw_outlined),
                  onPressed: () => unawaited(
                    context.push(
                      chartLocation(pair.market, pair.symbol, timeframe),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        // Edge to edge on the screen's ground (P1.5).
        ChartView(
          candleKey: (
            market: pair.market,
            symbol: pair.symbol,
            tf: ChartTimeframe.ofStored(timeframe),
          ),
          precision: decimalsOf(pair.tickSize),
          indicators: ref.watch(chartIndicatorsProvider),
          lines: lines,
          // Read-only here; the Chart screen draws (T-153).
          drawingPairId: pair.pairId,
        ),
        // BR-14's levels as figures too, as the web's key levels.
        if (analysis != null)
          Padding(
            key: const Key('analysis-levels'),
            padding: const EdgeInsets.fromLTRB(
              CpSpace.page,
              CpSpace.sm,
              CpSpace.page,
              0,
            ),
            child: Row(
              children: [
                for (final (id, label, value, color) in [
                  (
                    'resistance',
                    l.analysisResistance,
                    analysis.nearestResistance,
                    cp.negative,
                  ),
                  (
                    'support',
                    l.analysisSupport,
                    analysis.nearestSupport,
                    cp.positive,
                  ),
                ])
                  Expanded(
                    child: MergeSemantics(
                      child: Row(
                        children: [
                          Container(
                            width: 3,
                            height: 14,
                            margin: const EdgeInsets.only(right: CpSpace.sm),
                            color: color,
                          ),
                          Flexible(
                            child: Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.bodySmall?.copyWith(color: cp.muted),
                            ),
                          ),
                          const SizedBox(width: CpSpace.xs + 2),
                          // A long price shrinks to its half of the row.
                          Flexible(
                            flex: 2,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                value == null ? '--' : price(value),
                                key: Key('level-$id'),
                                style: CpText.numbers(
                                  text.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: cp.text,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        if (short)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              CpSpace.page,
              CpSpace.sm,
              CpSpace.page,
              0,
            ),
            child: Text(
              l.analysisInsufficientNotice,
              key: const Key('analysis-insufficient'),
              style: text.bodySmall?.copyWith(color: cp.muted),
            ),
          ),
        const SizedBox(height: CpSpace.md),
      ],
    );
  }
}

/// One timeframe: the label, a 2 dp line under the chosen one; a 48 dp
/// target read as a selected button.
class _TimeframeTab extends StatelessWidget {
  const _TimeframeTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cp = context.cp;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: CpSpace.sm),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? cp.primary : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: selected ? cp.text : cp.muted,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

/// SRS 3.3.3: on a plan without the Futures analysis, opening it shows
/// MSG29; the plans are on the web.
class _NotInPlan extends ConsumerWidget {
  const _NotInPlan({required this.state});

  final AnalysisState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Padding(
      key: const Key('analysis-not-in-plan'),
      padding: const EdgeInsets.symmetric(horizontal: CpSpace.page),
      child: EmptyState(
        message: failureText(l, state.failure!),
        icon: Icons.lock_outline,
        action: FilledButton(
          key: const Key('upgrade-open-web'),
          onPressed: () => context.push<void>('/subscription'),
          child: Text(l.upgradeViewPlans),
        ),
      ),
    );
  }
}

/// The fixed bar of SRS 3.3.2's actions: Add to Watchlist and Create Alert
/// (composed by `main.dart`), Ask AI (SCR-29, at the timeframe on screen)
/// and Create Trading Plan (SCR-17).
class _ActionBar extends StatelessWidget {
  const _ActionBar({
    required this.pairActions,
    required this.onCreatePlan,
    this.onAskAi,
  });

  final Widget? pairActions;
  final VoidCallback onCreatePlan;
  final VoidCallback? onAskAi;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Material(
      color: context.cp.bg,
      child: SafeArea(
        top: false,
        child: Container(
          key: const Key('analysis-actions'),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: context.cp.border)),
          ),
          padding: const EdgeInsets.fromLTRB(
            CpSpace.page,
            CpSpace.sm,
            CpSpace.page,
            CpSpace.sm,
          ),
          child: Row(
            children: [
              if (pairActions case final actions?) ...[
                actions,
                const SizedBox(width: 8),
              ],
              if (onAskAi case final ask?) ...[
                IconButton.outlined(
                  key: const Key('ask-ai'),
                  tooltip: l.aiAskAi,
                  onPressed: ask,
                  icon: const Icon(Icons.auto_awesome),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Tooltip(
                  message: l.analysisCreatePlanHint,
                  // In the app since T-157: no "opens elsewhere" mark.
                  child: FilledButton(
                    key: const Key('create-plan'),
                    onPressed: onCreatePlan,
                    child: Text(
                      l.analysisCreatePlan,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
