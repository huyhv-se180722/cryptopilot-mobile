import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/cp_tokens.dart';
import '../../../core/errors/message_text.dart';
import '../../../core/format/decimal_format.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/cp_colors.dart';
import '../../chart/presentation/metric_chart.dart';
import '../../chart/presentation/metric_surface.dart';
import '../../market/data/market_repository.dart';
import '../../market/domain/market.dart';
import '../application/performance_controller.dart';
import '../domain/performance.dart';

String _percent(String? share) {
  if (share == null) return '--';
  final value = Decimal.tryParse(share);
  return value == null
      ? '--'
      : '${formatDecimal(value.shift(2).toString(), 1)}%';
}

String _usdt(String? value) =>
    value == null ? '--' : '${formatSignedDecimal(value)} USDT';

/// An amount with no sign or tone: the max drawdown, a positive amount below
/// the peak (backend `maxDrawdown`), shown plain as on the web.
String _amount(String? value) =>
    value == null ? '--' : '${formatDecimal(value, 2)} USDT';

String _plain(String? value, [int places = 2]) =>
    value == null ? '--' : formatDecimal(value, places);

Color? _tone(BuildContext context, String? value) {
  final parsed = value == null ? null : Decimal.tryParse(value);
  if (parsed == null || parsed == Decimal.zero) return null;
  return parsed > Decimal.zero ? context.cp.positive : context.cp.negative;
}

/// The cumulative net P/L and how far it stands under its peak each day.
List<(DateTime, String, String)> equityWithDrawdown(List<EquityPoint> curve) {
  var peak = Decimal.zero;
  return [
    for (final point in curve)
      () {
        final cumulative = Decimal.parse(point.cumulativeNetPnl);
        if (cumulative > peak) peak = cumulative;
        return (
          point.day,
          point.cumulativeNetPnl,
          (cumulative - peak).toString(),
        );
      }(),
  ];
}

/// SCR-23 Performance (SRS 3.6.3, UC-25, BR-41, BR-42, BR-62): the
/// statistics of the closed trades by day of exit (UTC+7), filtered by
/// period, market, source, pair and strategy as on the web; the curve, the
/// full metrics and the breakdowns when the server sent them, else MSG29.
class PerformanceScreen extends ConsumerWidget {
  const PerformanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(performanceControllerProvider);
    final controller = ref.read(performanceControllerProvider.notifier);
    final muted = Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(color: context.cp.muted);
    final summary = state.summary;

    final Widget content;
    if (state.loading && summary == null) {
      content = Column(
        key: const Key('performance-loading'),
        children: [
          for (var i = 0; i < 3; i++)
            Container(
              height: 72,
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: context.cp.raised,
                borderRadius: BorderRadius.circular(CpRadius.group),
              ),
            ),
        ],
      );
    } else if (state.failure case final failure? when summary == null) {
      content = state.filterErrors.isNotEmpty
          ? const SizedBox.shrink()
          : Column(
              children: [
                Text(
                  failureText(l, failure),
                  key: const Key('performance-failure'),
                  textAlign: TextAlign.center,
                ),
                TextButton(
                  onPressed: controller.load,
                  child: Text(l.commonRetry),
                ),
              ],
            );
    } else if (summary == null || summary.trades == 0) {
      content = Padding(
        key: const Key('performance-empty'),
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Center(child: Text(l.msg41)),
      );
    } else {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (summary.provisionalTrades > 0) ...[
            Text(
              '${l.perfProvisional(summary.provisionalTrades)} '
              '${l.perfProvisionalHint}',
              key: const Key('performance-provisional'),
              style: muted,
            ),
            const SizedBox(height: 10),
          ],
          _Cards(summary: summary, locked: !state.advancedOn),
          const SizedBox(height: 16),
          if (state.advancedOn) ...[
            _Curve(state: state, onRetry: controller.retryAdvanced),
            const SizedBox(height: 16),
            _Advanced(advanced: summary.advanced!),
            const SizedBox(height: 16),
            _Breakdowns(
              state: state,
              onGroup: controller.selectGroup,
              onRetry: controller.retryAdvanced,
            ),
          ] else
            const _Lock(),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l.perfTitle),
        actions: [
          IconButton(
            key: const Key('performance-journal'),
            tooltip: l.perfOpenJournal,
            icon: const Icon(Icons.menu_book_outlined),
            onPressed: () => context.go('/plans?tab=journal'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: controller.load,
        child: ListView(
          key: const Key('performance'),
          padding: const EdgeInsets.fromLTRB(CpSpace.page, 8, CpSpace.page, 24),
          children: [
            Text(l.perfSubtitle, style: muted),
            const SizedBox(height: 12),
            _Filters(state: state, onChange: controller.setView),
            const SizedBox(height: 16),
            content,
          ],
        ),
      ),
    );
  }
}

class _Filters extends ConsumerWidget {
  const _Filters({required this.state, required this.onChange});

  final PerformanceState state;
  final ValueChanged<PerformanceView> onChange;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final view = state.view;
    final errors = state.filterErrors;
    final spot =
        ref.watch(
          marketRepositoryProvider(Market.spot).select((s) => s.pairs),
        ) ??
        const <MarketPair>[];
    final futures =
        ref.watch(
          marketRepositoryProvider(Market.futures).select((s) => s.pairs),
        ) ??
        const <MarketPair>[];
    final pairs = switch (view.market) {
      Market.spot => spot,
      Market.futures => futures,
      null => [...spot, ...futures],
    };
    String period(PerformancePeriod p) => switch (p) {
      PerformancePeriod.days7 => l.perfPeriod7d,
      PerformancePeriod.days30 => l.perfPeriod30d,
      PerformancePeriod.days90 => l.perfPeriod90d,
      PerformancePeriod.year => l.perfPeriod1y,
      PerformancePeriod.all => l.journalAllTime,
      PerformancePeriod.custom => l.perfPeriodCustom,
    };
    String source(PerformanceSource s) => switch (s) {
      PerformanceSource.simulated => l.perfSourcePlan,
      PerformanceSource.demoOrder => l.journalDemoOrder,
      PerformanceSource.manual => l.journalManual,
      PerformanceSource.all => l.perfSourceAll,
    };
    return Column(
      key: const Key('performance-filters'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final p in PerformancePeriod.values)
              ChoiceChip(
                key: Key('performance-period-${p.name}'),
                label: Text(period(p)),
                selected: view.period == p,
                onSelected: (_) => onChange(view.copyWith(period: p)),
              ),
          ],
        ),
        if (view.period == PerformancePeriod.custom) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _DayField(
                  fieldKey: 'performance-from',
                  label: l.perfFrom,
                  day: view.from,
                  error: errors.containsKey('from') ? l.perfErrPeriod : null,
                  onChanged: (day) => onChange(
                    day == null
                        ? view.copyWith(clearFrom: true)
                        : view.copyWith(from: day),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _DayField(
                  fieldKey: 'performance-to',
                  label: l.perfTo,
                  day: view.to,
                  error: errors.containsKey('to') ? l.perfErrPeriod : null,
                  onChanged: (day) => onChange(
                    day == null
                        ? view.copyWith(clearTo: true)
                        : view.copyWith(to: day),
                  ),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<Market?>(
            key: const Key('performance-market'),
            segments: [
              ButtonSegment(value: null, label: Text(l.perfMarketAll)),
              ButtonSegment(value: Market.spot, label: Text(l.marketSpot)),
              ButtonSegment(
                value: Market.futures,
                label: Text(l.marketFutures),
              ),
            ],
            selected: {view.market},
            showSelectedIcon: false,
            onSelectionChanged: (chosen) => onChange(
              chosen.first == null
                  ? view.copyWith(allMarkets: true)
                  : view.copyWith(market: chosen.first),
            ),
          ),
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<PerformanceSource>(
          key: const Key('performance-source'),
          initialValue: view.source,
          isExpanded: true,
          decoration: InputDecoration(labelText: l.journalSource),
          items: [
            for (final s in PerformanceSource.values)
              DropdownMenuItem(value: s, child: Text(source(s))),
          ],
          onChanged: (s) => onChange(view.copyWith(source: s)),
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<String?>(
          key: ValueKey('performance-pair-${view.market?.wire}'),
          initialValue: pairs.any((p) => p.pairId == view.pairId)
              ? view.pairId
              : null,
          isExpanded: true,
          decoration: InputDecoration(labelText: l.journalPair),
          items: [
            DropdownMenuItem(child: Text(l.perfPairAll)),
            for (final pair in pairs)
              DropdownMenuItem(
                value: pair.pairId,
                child: Text(
                  view.market == null
                      ? '${pair.symbol} · ${pair.market == Market.spot ? l.marketSpot : l.marketFutures}'
                      : pair.symbol,
                ),
              ),
          ],
          onChanged: (pairId) => onChange(
            pairId == null
                ? view.copyWith(clearPair: true)
                : view.copyWith(pairId: pairId),
          ),
        ),
        if (state.advancedOn) ...[
          const SizedBox(height: 10),
          DropdownButtonFormField<String?>(
            key: const Key('performance-strategy'),
            initialValue: state.strategies.any((s) => s.key == view.strategyId)
                ? view.strategyId
                : null,
            isExpanded: true,
            decoration: InputDecoration(labelText: l.journalStrategy),
            items: [
              DropdownMenuItem(child: Text(l.perfStrategyAll)),
              for (final row in state.strategies)
                DropdownMenuItem(value: row.key, child: Text(row.label)),
            ],
            onChanged: (strategyId) => onChange(
              strategyId == null
                  ? view.copyWith(clearStrategy: true)
                  : view.copyWith(strategyId: strategyId),
            ),
          ),
        ],
      ],
    );
  }
}

class _DayField extends StatelessWidget {
  const _DayField({
    required this.fieldKey,
    required this.label,
    required this.day,
    required this.error,
    required this.onChanged,
  });

  final String fieldKey;
  final String label;
  final DateTime? day;
  final String? error;
  final ValueChanged<DateTime?> onChanged;

  @override
  Widget build(BuildContext context) {
    final value = day;
    return InkWell(
      key: Key(fieldKey),
      borderRadius: BorderRadius.circular(CpRadius.chip),
      onTap: () async {
        final now = DateTime.now();
        final picked = await showDatePicker(
          context: context,
          initialDate: value ?? now,
          firstDate: DateTime(2020),
          lastDate: now,
        );
        if (picked != null) onChanged(picked);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          errorText: error,
          errorMaxLines: 2,
        ),
        child: Text(
          value == null ? '--' : DateFormat('d MMM yyyy').format(value),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.label,
    required this.value,
    this.note,
    this.tone,
    this.valueKey,
  });

  final String label;
  final String value;
  final String? note;
  final Color? tone;
  final Key? valueKey;

  @override
  Widget build(BuildContext context) {
    final cp = context.cp;
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: cp.border),
        borderRadius: BorderRadius.circular(CpRadius.group),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: text.bodySmall?.copyWith(color: cp.muted)),
          const SizedBox(height: 4),
          Text(
            value,
            key: valueKey,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: tone,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (note case final note?)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                note,
                style: text.bodySmall?.copyWith(color: cp.muted),
              ),
            ),
        ],
      ),
    );
  }
}

/// The key figures: two to a row at 360 dp.
class _Cards extends StatelessWidget {
  const _Cards({required this.summary, required this.locked});

  final PerformanceSummary summary;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final a = summary.advanced;
    final cards = <Widget>[
      _Card(
        label: l.perfTotalNetPnl,
        value: _usdt(summary.totalNetPnl),
        note: l.perfNetNote,
        tone: _tone(context, summary.totalNetPnl),
        valueKey: const Key('performance-net'),
      ),
      _Card(
        label: l.perfTradesWinRate,
        value: '${summary.trades} · ${_percent(summary.winRate)}',
        note: l.perfSplit(summary.wins, summary.losses, summary.breakeven),
        valueKey: const Key('performance-trades'),
      ),
      if (!locked && a != null) ...[
        _Card(
          label: l.perfProfitFactor,
          value: _plain(a.profitFactor),
          note: l.perfFactorNote(
            // A signed figure: − and + (release check 2026-12-08).
            a.averageRealizedR == null
                ? '--'
                : formatSignedDecimal(a.averageRealizedR),
            _plain(a.averagePlannedRiskReward),
          ),
        ),
        _Card(
          label: l.perfMaxDrawdown,
          value: _amount(a.maxDrawdown),
          note: l.perfDrawdownNote(a.maxConsecutiveLosses),
          valueKey: const Key('performance-drawdown'),
        ),
      ],
      _Card(
        label: l.perfCosts,
        value: summary.totalFees == null
            ? '--'
            : '${formatDecimal(summary.totalFees, 2)} USDT',
        note: l.perfFundingNote(
          summary.totalFunding == null
              ? '--'
              : formatSignedDecimal(summary.totalFunding),
        ),
      ),
    ];
    return Column(
      key: const Key('performance-cards'),
      children: [
        for (var i = 0; i < cards.length; i += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: cards[i]),
                  const SizedBox(width: 10),
                  Expanded(
                    child: i + 1 < cards.length
                        ? cards[i + 1]
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Semantics(
      header: true,
      child: Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
  );
}

/// The full metrics are not in the plan: MSG29 and the plans (BR-62).
class _Lock extends ConsumerWidget {
  const _Lock();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    return Container(
      key: const Key('performance-lock'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: cp.border),
        borderRadius: BorderRadius.circular(CpRadius.group),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lock_outline, size: 18, color: cp.muted),
              const SizedBox(width: 6),
              Expanded(child: _Heading(l.perfAdvancedTitle)),
            ],
          ),
          Text(l.msg29('PRO')),
          Text(
            l.perfLockedList,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: cp.muted),
          ),
          TextButton(
            key: const Key('performance-plans'),
            onPressed: () => unawaited(context.push<void>('/subscription')),
            child: Text(l.upgradeViewPlans),
          ),
        ],
      ),
    );
  }
}

class _Curve extends StatelessWidget {
  const _Curve({required this.state, required this.onRetry});

  final PerformanceState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    final curve = state.curve;
    final points = curve == null ? null : equityWithDrawdown(curve);
    final Widget? cover = switch ((curve, state.curveFailure)) {
      (null, final failure?) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(failureText(l, failure), textAlign: TextAlign.center),
          TextButton(onPressed: onRetry, child: Text(l.commonRetry)),
        ],
      ),
      (null, null) => const CircularProgressIndicator(),
      (final list?, _) when list.isEmpty => Text(l.msg41),
      _ => null,
    };
    final last = curve == null || curve.isEmpty
        ? '--'
        : formatSignedDecimal(curve.last.cumulativeNetPnl);
    return Column(
      key: const Key('performance-curve'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Heading(l.perfCurveTitle),
        MetricChart(
          lines: [
            if (points != null && points.length >= 2) ...[
              MetricLine(
                color: cp.primary,
                scale: MetricScale.right,
                format: MetricFormat.amount,
                points: [for (final p in points) (p.$1, p.$2)],
              ),
              MetricLine(
                color: cp.negative,
                scale: MetricScale.right,
                format: MetricFormat.amount,
                points: [for (final p in points) (p.$1, p.$3)],
              ),
            ],
          ],
          label: l.perfCurveLabel(last),
          cover: cover == null ? null : Center(child: cover),
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 12,
          children: [
            _Legend(color: cp.primary, label: l.perfCurveCumulative),
            _Legend(color: cp.negative, label: l.perfCurveDrawdown),
          ],
        ),
        Text(
          l.perfCurveDays,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: cp.muted),
        ),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(width: 12, height: 3, color: color),
      const SizedBox(width: 4),
      Text(label, style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value, {this.tone});

  final String label;
  final String value;
  final Color? tone;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: text.bodySmall?.copyWith(color: context.cp.muted),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            textAlign: TextAlign.right,
            style: text.bodyMedium?.copyWith(
              color: tone,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _Advanced extends StatelessWidget {
  const _Advanced({required this.advanced});

  final PerformanceAdvanced advanced;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final a = advanced;
    String r(String? value) =>
        value == null ? '--' : '${formatSignedDecimal(value)} R';
    return Column(
      key: const Key('performance-advanced'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Heading(l.perfAdvancedTitle),
        _Fact(
          l.perfAverageWin,
          _usdt(a.averageWin),
          tone: _tone(context, a.averageWin),
        ),
        _Fact(
          l.perfAverageLoss,
          _usdt(a.averageLoss),
          tone: _tone(context, a.averageLoss),
        ),
        _Fact(l.perfProfitFactor, _plain(a.profitFactor)),
        _Fact(l.perfPlannedRr, _plain(a.averagePlannedRiskReward)),
        _Fact(
          '${l.perfRealizedR} (${l.perfTradesWithR(a.tradesWithR)})',
          r(a.averageRealizedR),
        ),
        _Fact(
          l.perfLargestWin,
          _usdt(a.largestWin),
          tone: _tone(context, a.largestWin),
        ),
        _Fact(
          l.perfLargestLoss,
          _usdt(a.largestLoss),
          tone: _tone(context, a.largestLoss),
        ),
        _Fact(l.perfMaxLosses, '${a.maxConsecutiveLosses}'),
        _Fact(l.perfMaxDrawdown, _amount(a.maxDrawdown)),
        _Fact(l.perfEntryDeviation, r(a.averageEntryDeviationR)),
        _Fact(l.perfLateEntry, r(a.costOfLateEntryR)),
        _Fact(l.perfMae, r(a.averageMaeR)),
        _Fact(l.perfMfe, r(a.averageMfeR)),
      ],
    );
  }
}

class _Breakdowns extends StatelessWidget {
  const _Breakdowns({
    required this.state,
    required this.onGroup,
    required this.onRetry,
  });

  final PerformanceState state;
  final ValueChanged<PerformanceGroup> onGroup;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    final text = Theme.of(context).textTheme;
    final rows = state.rows;
    String label(PerformanceRow row) => switch (state.group) {
      PerformanceGroup.market =>
        row.key == 'FUTURES' ? l.marketFutures : l.marketSpot,
      PerformanceGroup.strategy when row.key == null => l.perfUnassigned,
      _ => row.label,
    };
    return Column(
      key: const Key('performance-breakdowns'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Heading(l.perfBreakdownTitle),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<PerformanceGroup>(
            key: const Key('performance-group'),
            segments: [
              ButtonSegment(
                value: PerformanceGroup.coin,
                label: Text(l.perfByCoin),
              ),
              ButtonSegment(
                value: PerformanceGroup.strategy,
                label: Text(l.perfByStrategy),
              ),
              ButtonSegment(
                value: PerformanceGroup.market,
                label: Text(l.perfByMarket),
              ),
            ],
            selected: {state.group},
            showSelectedIcon: false,
            onSelectionChanged: (chosen) => onGroup(chosen.first),
          ),
        ),
        const SizedBox(height: 8),
        if (rows == null && state.rowsFailure != null)
          Row(
            children: [
              Expanded(child: Text(failureText(l, state.rowsFailure!))),
              TextButton(onPressed: onRetry, child: Text(l.commonRetry)),
            ],
          )
        else if (rows == null)
          const Center(child: CircularProgressIndicator())
        else if (rows.isEmpty)
          Text(l.msg41)
        else
          for (final row in rows)
            Container(
              key: Key('performance-row-${row.key ?? 'none'}'),
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: cp.border)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          label(row),
                          style: text.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        _usdt(row.netPnl),
                        style: text.bodyMedium?.copyWith(
                          color: _tone(context, row.netPnl),
                          fontWeight: FontWeight.w600,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  Text(
                    l.perfRowLine(
                      row.trades,
                      '${row.wins}/${row.losses}/${row.breakeven}',
                      _percent(row.winRate),
                      _plain(row.profitFactor),
                      row.averageRealizedR == null
                          ? '--'
                          : formatSignedDecimal(row.averageRealizedR),
                    ),
                    style: text.bodySmall?.copyWith(color: cp.muted),
                  ),
                ],
              ),
            ),
      ],
    );
  }
}
