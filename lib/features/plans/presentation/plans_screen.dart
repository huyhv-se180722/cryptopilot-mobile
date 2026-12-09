import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/session_controller.dart';
import '../../../core/errors/message_text.dart';
import '../../../core/format/age_format.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/cp_colors.dart';
import '../../../core/theme/cp_tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/plan_track.dart';
import '../../../core/widgets/section_header.dart';
import '../../market/data/market_repository.dart';
import '../../market/presentation/market_status_banner.dart';
import '../../market/presentation/market_widgets.dart';
import '../application/plan_lists.dart';
import '../domain/plan.dart';
import 'plan_widgets.dart';
import '../../../core/widgets/account_button.dart';

/// The Plans tab (D-154; A-61: read only): Positions, Active with the
/// drafts, History and the journal ([journal], composed by the router so
/// the two features do not depend on each other). Plans are created and
/// edited on the web (SCR-17).
class PlansScreen extends StatelessWidget {
  const PlansScreen({
    required this.journal,
    this.actions = const [],
    this.initialTab,
    super.key,
  });

  final Widget journal;

  /// `journal` opens the journal (`/plans?tab=journal`, an Academy link).
  final String? initialTab;

  /// Header actions other features add (the bell), composed by the router.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return DefaultTabController(
      length: 4,
      initialIndex: initialTab == 'journal' ? 3 : 0,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.navPlans),
          actions: [
            Consumer(
              builder: (context, ref, _) => IconButton(
                key: const Key('plan-create'),
                tooltip: l.planCreate,
                icon: const Icon(Icons.add_box_outlined),
                // SCR-17 in the app (T-157).
                onPressed: () => unawaited(context.push(planNewLocation())),
              ),
            ),
            ...actions,
            const AccountButton(),
          ],
          bottom: TabBar(
            key: const Key('plans-tabs'),
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(
                key: const Key('plans-tab-positions'),
                text: l.planTabPositions,
              ),
              Tab(key: const Key('plans-tab-active'), text: l.planTabActive),
              Tab(key: const Key('plans-tab-history'), text: l.planTabHistory),
              Tab(key: const Key('plans-tab-journal'), text: l.planTabJournal),
            ],
          ),
        ),
        body: Column(
          children: [
            // D-159 (T-146): a paused market holds its plans' fills.
            const MarketStatusBanner(key: Key('plans-market-status')),
            Expanded(child: _tabs(journal)),
          ],
        ),
      ),
    );
  }

  Widget _tabs(Widget journal) => TabBarView(
    children: [
      const _PlanListView(
        lists: [PlanList.openPositions],
        emptyIcon: Icons.show_chart,
      ),
      const _PlanListView(
        lists: [PlanList.active, PlanList.drafts],
        emptyIcon: Icons.assignment_outlined,
      ),
      const _HistoryView(),
      journal,
    ],
  );
}

class _HistoryView extends StatefulWidget {
  const _HistoryView();

  @override
  State<_HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends State<_HistoryView> {
  PlanList _list = PlanList.executed;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            CpSpace.page,
            CpSpace.sm,
            CpSpace.page,
            0,
          ),
          child: Row(
            children: [
              ChoiceChip(
                key: const Key('plans-history-executed'),
                label: Text(l.planHistoryExecuted),
                selected: _list == PlanList.executed,
                onSelected: (_) => setState(() => _list = PlanList.executed),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                key: const Key('plans-history-cancelled'),
                label: Text(l.planHistoryCancelled),
                selected: _list == PlanList.cancelledExpired,
                onSelected: (_) =>
                    setState(() => _list = PlanList.cancelledExpired),
              ),
            ],
          ),
        ),
        Expanded(
          child: _PlanListView(
            key: ValueKey(_list),
            lists: [_list],
            emptyIcon: Icons.history,
          ),
        ),
      ],
    );
  }
}

/// One or two lists one under the other (Active, then the drafts under
/// their heading), with load more on the last one.
class _PlanListView extends ConsumerWidget {
  const _PlanListView({
    required this.lists,
    required this.emptyIcon,
    super.key,
  });

  final List<PlanList> lists;
  final IconData emptyIcon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    final states = [
      for (final list in lists) ref.watch(planListProvider(list)),
    ];
    final first = states.first;
    Future<void> reload() => Future.wait([
      for (final list in lists)
        ref.read(planListProvider(list).notifier).load(),
    ]);

    Widget body;
    if (first.items == null && first.failure != null) {
      body = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: CpSpace.xl * 2),
        children: [
          ErrorState(message: failureText(l, first.failure!), onRetry: reload),
        ],
      );
    } else if (first.items == null) {
      body = const ListSkeleton();
    } else if (states.every((s) => (s.items ?? const []).isEmpty)) {
      body = ListView(
        key: Key('plans-empty-${lists.first.name}'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: CpSpace.xl * 2),
        children: [
          EmptyState(
            message: l.planEmpty,
            icon: emptyIcon,
            action: Padding(
              padding: const EdgeInsets.symmetric(horizontal: CpSpace.xl),
              child: Text(
                l.planEmptyHint,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: cp.muted),
              ),
            ),
          ),
        ],
      );
    } else {
      final rows = <Widget>[];
      for (var i = 0; i < lists.length; i++) {
        final items = states[i].items ?? const <PlanSummary>[];
        if (i > 0 && items.isNotEmpty) {
          rows
            ..add(const SectionBand())
            ..add(SectionHeader(l.planDrafts));
        }
        for (final (j, plan) in items.indexed) {
          rows.add(PlanRow(plan: plan, divider: j < items.length - 1));
        }
      }
      final last = states.last;
      if (last.hasMore) {
        rows.add(
          const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          ),
        );
      }
      rows.add(const PlanDisclaimer(key: Key('plans-disclaimer')));
      body = NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification.metrics.extentAfter < 400) {
            unawaited(
              ref.read(planListProvider(lists.last).notifier).loadMore(),
            );
          }
          return false;
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 16),
          children: rows,
        ),
      );
    }
    return RefreshIndicator(onRefresh: reload, child: body);
  }
}

/// A plan of the lists; opens SCR-18. v4 (D-168): its coin, headline and
/// state, the track from SL through the entry to TP with the last price,
/// the levels and the kind and age under it, over a hairline.
class PlanRow extends ConsumerWidget {
  const PlanRow({required this.plan, this.divider = true, super.key});

  final PlanSummary plan;

  /// The hairline under the row; off for the last one of a list.
  final bool divider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    final text = Theme.of(context).textTheme;
    final pair = pairOf(ref, plan.market, plan.pairId);
    final now = ref.read(clockProvider)();
    // The last price for the track's marker, read one way from Market.
    final last = pair == null
        ? null
        : ref.watch(
            marketRepositoryProvider(
              plan.market,
            ).select((s) => s.tickers[pair.symbol]?.displayPrice),
          );
    final position = plan.positionState;
    final (label, tone) = position == null
        ? (statusName(l, plan.status), cp.muted)
        : position == PositionState.open
        ? (l.planPositionOpen, cp.primary)
        : (l.planPositionClosed, cp.muted);
    final track = planTrackPlacement(
      stop: plan.stopLoss,
      entry: plan.entryPrice,
      target: plan.takeProfit,
      now: last,
      short: plan.direction == PlanDirection.short,
    );
    return InkWell(
      key: Key('plan-row-${plan.id}'),
      onTap: () => context.push(planLocation(plan.id)),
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
                    Expanded(
                      child: PlanHeadline(
                        pairId: plan.pairId,
                        market: plan.market,
                        direction: plan.direction,
                        leverage: plan.leverage,
                      ),
                    ),
                    const SizedBox(width: CpSpace.sm),
                    StatusChip(label, tone: tone),
                  ],
                ),
                if (track != null) ...[
                  const SizedBox(height: CpSpace.md),
                  PlanTrack(
                    position: track.position,
                    short: track.short,
                    lossZone: track.loss,
                    profitZone: track.profit,
                    semanticLabel: l.planLadderLabel(
                      priceText(pair, plan.stopLoss),
                      priceText(pair, plan.entryPrice),
                      priceText(pair, plan.takeProfit),
                      priceText(pair, last),
                    ),
                  ),
                ],
                const SizedBox(height: CpSpace.sm - 2),
                Text(
                  [
                    '${l.planEntry} ${priceText(pair, plan.entryPrice)}',
                    '${l.planStopLoss} ${priceText(pair, plan.stopLoss)}',
                    '${l.planTakeProfit} ${priceText(pair, plan.takeProfit)}',
                  ].join(' · '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: CpText.numbers(
                    text.bodySmall?.copyWith(color: cp.muted),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${plan.entryType} · ${formatAge(l, plan.createdAt, now)}',
                  style: text.bodySmall?.copyWith(color: cp.faint),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
