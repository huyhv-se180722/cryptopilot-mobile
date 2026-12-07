import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/cp_tokens.dart';
import '../../../core/errors/api_failure.dart';
import '../../../core/errors/message_text.dart';
import '../../../core/format/decimal_format.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/cp_colors.dart';
import '../../chart/presentation/metric_chart.dart';
import '../../chart/presentation/metric_surface.dart';
import '../application/futures_history_controller.dart';
import '../application/pnl_controllers.dart';
import '../data/futures_repository.dart';
import '../domain/paper_pnl.dart';
import 'paper_text.dart';

/// The demo PnL page (D-86, TR-13, TR-28; the web's `/trade/pnl`, after an
/// exchange's PnL analysis, no Figma frame): the account's worth now with
/// today's PnL and the Spot coins' unrealised PnL; its worth at the start of
/// each UTC day over 7, 30 or 90 days; the analysis of one wallet or both
/// (the PnL of each day as bars with its running total, the deepest fall,
/// the closed trades' record); and what the Futures wallet's balance changes
/// added up to in the period. Every number is the backend's; virtual funds
/// only.
class PnlScreen extends ConsumerWidget {
  const PnlScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    final text = Theme.of(context).textTheme;
    final state = ref.watch(pnlPageProvider);
    final controller = ref.read(pnlPageProvider.notifier);
    final equity = state.equity;
    final days = state.days;

    String usdt(String? value) =>
        value == null ? '--' : '${formatDecimal(value, 2)} USDT';

    final history = equity?.history ?? const [];
    final Widget? equityCover;
    if (equity == null && state.equityFailure != null) {
      equityCover = _Retry(
        failure: state.equityFailure!,
        onRetry: controller.loadEquity,
      );
    } else if (equity == null) {
      equityCover = const CircularProgressIndicator();
    } else if (history.length < 2) {
      equityCover = Text(l.pnlPageNoHistory, textAlign: TextAlign.center);
    } else {
      equityCover = null;
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.pnlPageTitle)),
      body: Column(
        children: [
          const DemoBanner(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: controller.load,
              child: ListView(
                key: const Key('pnl-page'),
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  CpSpace.page,
                  8,
                  CpSpace.page,
                  24,
                ),
                children: [
                  Text(
                    l.pnlPageSubtitle,
                    style: text.bodySmall?.copyWith(color: cp.muted),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _Stat(
                        key: const Key('pnl-total'),
                        label: l.pnlPageTotal,
                        value: equity == null ? '--' : usdt(equity.totalEquity),
                        note: equity == null
                            ? null
                            : l.pnlPageWallets(
                                usdt(equity.spotEquity),
                                usdt(equity.futuresEquity),
                              ),
                      ),
                      _Stat(
                        key: const Key('pnl-today'),
                        label: l.pnlPageToday,
                        signed: equity?.todayPnl,
                        note: equity == null
                            ? null
                            : equity.todayPnl == null
                            ? l.pnlPageTodayUnknown
                            : equity.todayPnlPercent == null
                            ? null
                            : '${formatSignedDecimal(equity.todayPnlPercent)}%',
                      ),
                      _Stat(
                        key: const Key('pnl-spot-unrealized'),
                        label: l.pnlPageSpotUnrealized,
                        signed: state.spot?.totalUnrealizedPnl,
                        note: state.spot == null
                            ? (state.spotFailure == null
                                  ? null
                                  : failureText(l, state.spotFailure!))
                            : usdt(state.spot!.totalValue),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l.pnlPageChartTitle,
                          style: text.titleSmall,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Semantics(
                    label: l.pnlPagePeriod,
                    child: SegmentedButton<int>(
                      key: const Key('pnl-period'),
                      showSelectedIcon: false,
                      segments: [
                        for (final d in pnlPeriods)
                          ButtonSegment(
                            value: d,
                            label: Text(l.pnlPageDays(d)),
                          ),
                      ],
                      selected: {days},
                      onSelectionChanged: (value) =>
                          controller.selectDays(value.first),
                    ),
                  ),
                  const SizedBox(height: 8),
                  MetricChart(
                    lines: [
                      if (history.length >= 2)
                        MetricLine(
                          color: cp.primary,
                          scale: MetricScale.right,
                          format: MetricFormat.usdt,
                          points: [
                            for (final p in history) (p.date, p.totalEquity),
                          ],
                        ),
                    ],
                    label: l.pnlPageChartLabel(days),
                    cover: equityCover == null
                        ? null
                        : Center(child: equityCover),
                  ),
                  const SizedBox(height: 20),
                  _AnalysisSection(state: state),
                  const SizedBox(height: 20),
                  _FuturesSection(state: state),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnalysisSection extends ConsumerWidget {
  const _AnalysisSection({required this.state});

  final PnlPageState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    final text = Theme.of(context).textTheme;
    final controller = ref.read(pnlPageProvider.notifier);
    final analysis = state.analysis;
    final trades = analysis?.trades;

    String usdt(String? value) =>
        value == null ? '--' : '${formatSignedDecimal(value)} USDT';

    final List<Widget> body;
    if (analysis == null && state.analysisFailure != null) {
      body = [
        _Retry(
          key: const Key('pnl-analysis-failure'),
          failure: state.analysisFailure!,
          onRetry: controller.loadAnalysis,
        ),
      ];
    } else if (analysis == null || trades == null) {
      body = const [
        Padding(
          key: Key('pnl-analysis-loading'),
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    } else {
      final percent = analysis.maxDrawdownPercent;
      body = [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _Stat(
              key: const Key('pnl-cumulative'),
              label: l.pnlPageCumulative(state.days),
              signed: analysis.cumulativePnl,
            ),
            _Stat(
              key: const Key('pnl-drawdown'),
              label: l.pnlPageDrawdown,
              value: '${formatDecimal(analysis.maxDrawdown, 2)} USDT',
              note: percent == null ? null : '${formatDecimal(percent, 2)}%',
            ),
            _Stat(
              key: const Key('pnl-win-rate'),
              label: l.pnlPageWinRate,
              value: trades.winRate == null
                  ? '--'
                  : '${formatDecimal(trades.winRate, 2)}%',
              note: l.pnlPageRecord(trades.closed, trades.wins, trades.losses),
            ),
            _Stat(
              key: const Key('pnl-profit-factor'),
              label: l.pnlPageProfitFactor,
              value: trades.profitFactor == null
                  ? '--'
                  : formatDecimal(trades.profitFactor, 2),
              note: l.pnlPageAverages(
                usdt(trades.averageWin),
                usdt(trades.averageLoss),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        MetricChart(
          lines: [
            if (analysis.daily.isNotEmpty) ...[
              MetricLine(
                color: cp.positive,
                negativeColor: cp.negative,
                scale: MetricScale.right,
                format: MetricFormat.usdt,
                histogram: true,
                points: [for (final d in analysis.daily) (d.date, d.pnl)],
              ),
              MetricLine(
                color: cp.primary,
                scale: MetricScale.right,
                format: MetricFormat.usdt,
                points: [
                  for (final d in analysis.daily) (d.date, d.cumulativePnl),
                ],
              ),
            ],
          ],
          label: l.pnlPageAnalysisChartLabel(state.days),
          cover: analysis.daily.isEmpty
              ? Center(
                  child: Text(
                    l.pnlPageNoDays,
                    key: const Key('pnl-no-days'),
                    textAlign: TextAlign.center,
                  ),
                )
              : null,
        ),
        const SizedBox(height: 6),
        Text(
          [
            l.pnlPageAnalysisNote,
            if (!analysis.complete) l.pnlPageAnalysisIncomplete,
          ].join(' '),
          key: const Key('pnl-analysis-note'),
          style: text.bodySmall?.copyWith(color: cp.muted),
        ),
      ];
    }

    return Column(
      key: const Key('pnl-analysis'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.pnlPageAnalysisTitle, style: text.titleSmall),
        const SizedBox(height: 6),
        Semantics(
          label: l.pnlPageWallet,
          child: SegmentedButton<PnlScope>(
            key: const Key('pnl-scope'),
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: PnlScope.all, label: Text(l.pnlPageAll)),
              ButtonSegment(value: PnlScope.spot, label: Text(l.pnlPageSpot)),
              ButtonSegment(
                value: PnlScope.futures,
                label: Text(l.pnlPageFutures),
              ),
            ],
            selected: {state.scope},
            onSelectionChanged: (value) => controller.selectScope(value.first),
          ),
        ),
        const SizedBox(height: 12),
        ...body,
      ],
    );
  }
}

class _FuturesSection extends ConsumerWidget {
  const _FuturesSection({required this.state});

  final PnlPageState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final controller = ref.read(pnlPageProvider.notifier);
    final unrealized = ref.watch(
      futuresProvider.select((s) => s.account?.unrealizedProfit),
    );
    final sums = state.futures;
    return Column(
      key: const Key('pnl-futures'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.pnlPageFuturesTitle(state.days), style: text.titleSmall),
        const SizedBox(height: 8),
        if (sums == null && state.futuresFailure != null)
          _Retry(
            failure: state.futuresFailure!,
            onRetry: controller.loadFutures,
          )
        else
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _Stat(
                key: const Key('pnl-futures-unrealized'),
                label: l.pnlPageFuturesUnrealized,
                signed: unrealized,
              ),
              _Stat(
                key: const Key('pnl-futures-realized'),
                label: l.pnlPageFuturesRealized,
                signed: sums?.realized,
              ),
              _Stat(
                key: const Key('pnl-futures-funding-fees'),
                label: l.pnlPageFuturesFundingFees,
                value: sums == null
                    ? '--'
                    : l.pnlPageFuturesSplit(
                        formatSignedDecimal(sums.funding),
                        formatSignedDecimal(sums.fees),
                      ),
              ),
              _Stat(
                key: const Key('pnl-futures-net'),
                label: l.pnlPageFuturesNet,
                signed: sums?.net,
              ),
            ],
          ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            key: const Key('pnl-closed-positions'),
            onPressed: () {
              ref.read(historyFuturesProvider.notifier).show(futures: true);
              unawaited(context.push<void>('/assets/history'));
            },
            icon: const Icon(Icons.history),
            label: Text(l.pnlPageClosedPositions),
          ),
        ),
      ],
    );
  }
}

/// One figure: a plain [value], or a [signed] USDT amount coloured by its
/// sign (the sign is written too, never the colour alone).
class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    this.value,
    this.signed,
    this.note,
    super.key,
  });

  final String label;
  final String? value;
  final String? signed;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final cp = context.cp;
    final text = Theme.of(context).textTheme;
    final signed = this.signed;
    final color = signed == null
        ? null
        : signed.startsWith('-')
        ? cp.negative
        : (num.tryParse(signed) ?? 0) == 0
        ? null
        : cp.positive;
    final shown =
        value ??
        (signed == null ? '--' : '${formatSignedDecimal(signed)} USDT');
    return LayoutBuilder(
      builder: (context, constraints) {
        // Two a row at 360 dp, one a row when there is no room for two.
        final width = constraints.maxWidth >= 300
            ? (constraints.maxWidth - 12) / 2
            : constraints.maxWidth;
        return Container(
          width: width,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: cp.surface,
            border: Border.all(color: cp.border),
            borderRadius: BorderRadius.circular(CpRadius.group),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: text.bodySmall?.copyWith(color: cp.muted)),
              const SizedBox(height: 4),
              Text(
                shown,
                style: text.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
              if (note case final note?) ...[
                const SizedBox(height: 2),
                Text(note, style: text.bodySmall?.copyWith(color: cp.muted)),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _Retry extends StatelessWidget {
  const _Retry({required this.failure, required this.onRetry, super.key});

  final ApiFailure failure;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          failureText(l, failure),
          style: TextStyle(color: context.cp.muted),
        ),
        TextButton(
          onPressed: () => unawaited(onRetry()),
          child: Text(l.commonRetry),
        ),
      ],
    );
  }
}
