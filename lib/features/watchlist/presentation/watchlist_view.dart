import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/api_failure.dart';
import '../../../core/errors/message_text.dart';
import '../../../core/format/decimal_format.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/cp_colors.dart';
import '../../../core/theme/cp_tokens.dart';
import '../../../core/widgets/change_chip.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/pair_label.dart';
import '../../../core/widgets/section_header.dart';
import '../../market/data/market_repository.dart';
import '../../market/domain/market.dart';
import '../../market/presentation/market_widgets.dart';
import '../../market/presentation/pair_actions.dart';
import '../application/watchlist_controller.dart';
import '../domain/watchlist.dart';
import 'add_pair_sheet.dart';

/// The pair behind a watched row: Spot when listed there, else Futures.
MarketPair? pairFor(WidgetRef ref, WatchItem item) {
  MarketPair? find(Market market) {
    final pairs = ref.watch(
      marketRepositoryProvider(market).select((s) => s.pairs),
    );
    return pairs?.where((pair) => pair.pairId == item.pairId).firstOrNull;
  }

  return (item.spotListed ? find(Market.spot) : null) ??
      (item.futuresListed ? find(Market.futures) : null);
}

/// A row-menu entry another feature adds (the alerts' "Create alert"),
/// composed in `main.dart` so the watchlist does not depend on it.
class WatchRowAction {
  const WatchRowAction({
    required this.id,
    required this.label,
    required this.run,
  });

  final String id;
  final String label;
  final void Function(BuildContext context, MarketPair pair) run;
}

typedef WatchRowActionsBuilder =
    List<WatchRowAction> Function(AppLocalizations l);

final watchRowActionsProvider = Provider<WatchRowActionsBuilder?>(
  (ref) => null,
);

/// SCR-12 on the Markets tab: groups by label, live price and change from the
/// market boards, the setup score of the Trader's preset and the number of
/// active alerts. Swipe left removes (MSG26 when alerts go with it); "Reorder"
/// lets the Trader drag rows inside their label group (SRS 3.4.1).
class WatchlistView extends ConsumerStatefulWidget {
  const WatchlistView({super.key});

  @override
  ConsumerState<WatchlistView> createState() => _WatchlistViewState();
}

class _WatchlistViewState extends ConsumerState<WatchlistView> {
  bool _reorder = false;

  Future<void> _move(int group, int from, int to) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(watchlistControllerProvider.notifier)
          .reorder(group, from, to);
    } on ApiFailure catch (failure) {
      messenger.showSnackBar(SnackBar(content: Text(failureText(l, failure))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(watchlistControllerProvider);
    final controller = ref.read(watchlistControllerProvider.notifier);
    final watchlist = state.watchlist;
    final canReorder = watchlist != null && watchlist.items.length >= 2;
    final reorder = _reorder && canReorder;

    Widget body;
    if (reorder) {
      body = _ReorderList(state: state, onMove: _move);
    } else if (watchlist == null && state.failure != null) {
      body = _Scrollable(
        child: ErrorState(
          message: failureText(l, state.failure!),
          onRetry: controller.load,
        ),
      );
    } else if (watchlist == null) {
      body = const ListSkeleton();
    } else if (watchlist.items.isEmpty) {
      body = _Scrollable(
        child: EmptyState(
          message: l.watchEmptyTitle,
          icon: Icons.star_border,
          action: Column(
            children: [
              Text(
                l.watchEmptyBody,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: context.cp.muted),
              ),
              const SizedBox(height: CpSpace.lg),
              FilledButton.icon(
                onPressed: () => showAddPairSheet(context),
                icon: const Icon(Icons.add),
                label: Text(l.watchAddPair),
              ),
            ],
          ),
        ),
      );
    } else {
      body = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 88),
        children: [
          // v4 (D-168): each label group under its section label, parted by
          // a band.
          for (final (g, (label, items)) in state.groups.indexed) ...[
            if (g > 0) const SectionBand(),
            SectionHeader(
              label ?? l.watchUnlabelled,
              padding: const EdgeInsets.fromLTRB(
                CpSpace.page,
                CpSpace.lg,
                CpSpace.page,
                CpSpace.xs,
              ),
            ),
            for (final (i, item) in items.indexed)
              WatchRow(item: item, divider: i < items.length - 1),
          ],
        ],
      );
    }

    final count = watchlist?.items.length ?? 0;
    final limit = watchlist?.limit;
    return Scaffold(
      body: Column(
        children: [
          if (reorder)
            Padding(
              padding: const EdgeInsets.fromLTRB(CpSpace.page, 4, 4, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l.watchReorderHint,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  TextButton(
                    key: const Key('watch-reorder-done'),
                    onPressed: () => setState(() => _reorder = false),
                    child: Text(l.watchReorderDone),
                  ),
                ],
              ),
            )
          else if (watchlist != null && watchlist.items.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(CpSpace.page, 4, 4, 0),
              child: Row(
                children: [
                  // Shrinks first, so a long language at a large text
                  // size keeps the badge and the reorder button.
                  Expanded(
                    child: Text(
                      limit == null
                          ? l.watchCountNoLimit(count)
                          : l.watchCount(count, limit),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: CpText.numbers(
                        Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: context.cp.muted,
                        ),
                      ),
                    ),
                  ),
                  LiveBadge(
                    delayed: ref.watch(
                      marketRepositoryProvider(
                        Market.spot,
                      ).select((s) => s.delayed),
                    ),
                  ),
                  if (canReorder)
                    IconButton(
                      key: const Key('watch-reorder'),
                      tooltip: l.watchReorder,
                      icon: const Icon(Icons.swap_vert),
                      onPressed: () => setState(() => _reorder = true),
                    )
                  else
                    const SizedBox(width: 12),
                ],
              ),
            ),
          if (state.saving) const LinearProgressIndicator(minHeight: 2),
          Expanded(
            child: reorder
                ? body
                : RefreshIndicator(onRefresh: controller.load, child: body),
          ),
        ],
      ),
      floatingActionButton:
          !reorder && watchlist != null && watchlist.items.isNotEmpty
          ? FloatingActionButton.extended(
              key: const Key('add-pair'),
              onPressed: () => showAddPairSheet(context),
              icon: const Icon(Icons.add),
              label: Text(l.watchAddPair),
            )
          : null,
    );
  }
}

/// The reorder mode of SCR-12: each label group is its own list, so a row
/// moves only inside its group (another group means another label: "Edit").
/// Prices, menu, swipe and the add button are hidden; each row offers a drag
/// handle and, for screen readers, "Move up" / "Move down".
class _ReorderList extends ConsumerWidget {
  const _ReorderList({required this.state, required this.onMove});

  final WatchlistState state;
  final Future<void> Function(int group, int from, int to) onMove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final groups = state.groups;
    return CustomScrollView(
      key: const Key('watch-reorder-list'),
      slivers: [
        for (var g = 0; g < groups.length; g++) ...[
          SliverToBoxAdapter(
            child: SectionHeader(
              groups[g].$1 ?? l.watchUnlabelled,
              padding: const EdgeInsets.fromLTRB(
                CpSpace.page,
                CpSpace.lg,
                CpSpace.page,
                CpSpace.xs,
              ),
            ),
          ),
          SliverReorderableList(
            itemCount: groups[g].$2.length,
            // [to] is already counted after the row leaves its place.
            onReorderItem: (from, to) => unawaited(onMove(g, from, to)),
            itemBuilder: (context, i) {
              final item = groups[g].$2[i];
              final last = groups[g].$2.length - 1;
              final pair = pairFor(ref, item);
              return Semantics(
                key: ValueKey('reorder-${item.id}'),
                customSemanticsActions: {
                  if (i > 0)
                    CustomSemanticsAction(label: l.watchMoveUp): () =>
                        unawaited(onMove(g, i, i - 1)),
                  if (i < last)
                    CustomSemanticsAction(label: l.watchMoveDown): () =>
                        unawaited(onMove(g, i, i + 1)),
                },
                child: Material(
                  color: context.cp.bg,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(CpSpace.page, 4, 4, 4),
                    child: Row(
                      children: [
                        CoinLogo(
                          symbol: pair?.baseAsset ?? item.symbol,
                          url: pair?.logoUrl,
                          size: 32,
                        ),
                        const SizedBox(width: CpSpace.md),
                        Expanded(
                          child: pair == null
                              ? PairLabel.symbol(
                                  item.symbol,
                                  style: text.titleMedium,
                                )
                              : PairLabel(
                                  base: pair.baseAsset,
                                  quote: pair.quoteAsset,
                                  style: text.titleMedium,
                                ),
                        ),
                        ReorderableDragStartListener(
                          index: i,
                          enabled: !state.saving,
                          child: Tooltip(
                            message: l.watchReorderHandle,
                            child: SizedBox.square(
                              key: Key('watch-drag-${item.symbol}'),
                              dimension: 48,
                              child: Icon(
                                Icons.drag_handle,
                                color: state.saving ? context.cp.muted : null,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ],
    );
  }
}

class WatchRow extends ConsumerWidget {
  const WatchRow({required this.item, this.divider = true, super.key});

  final WatchItem item;

  /// The hairline under the row; off for the last row of a group.
  final bool divider;

  Future<bool> _remove(BuildContext context, WidgetRef ref) =>
      removeWatchItem(context, ref, item);

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final label = TextEditingController(text: item.label ?? '');
    final note = TextEditingController(text: item.note ?? '');
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(item.symbol),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const Key('watch-label'),
              controller: label,
              maxLength: 100,
              decoration: InputDecoration(labelText: l.watchLabel),
            ),
            TextField(
              key: const Key('watch-note'),
              controller: note,
              maxLength: 1000,
              maxLines: 3,
              decoration: InputDecoration(labelText: l.watchNote),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.commonCancel),
          ),
          FilledButton(
            key: const Key('watch-save'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.watchSave),
          ),
        ],
      ),
    );
    if (!(saved ?? false) || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(watchlistControllerProvider.notifier)
          .edit(item, label: label.text, note: note.text);
      messenger.showSnackBar(SnackBar(content: Text(l.msg14)));
    } on ApiFailure catch (failure) {
      messenger.showSnackBar(SnackBar(content: Text(failureText(l, failure))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final pair = pairFor(ref, item);
    final market = pair?.market ?? Market.spot;
    final ticker = ref.watch(
      marketRepositoryProvider(market).select((s) => s.tickers[item.symbol]),
    );
    final score = ref.watch(
      watchlistControllerProvider.select((s) => s.scores[item.symbol]),
    );
    final listed = item.spotListed || item.futuresListed;
    final extras = pair == null
        ? const <WatchRowAction>[]
        : ref.watch(watchRowActionsProvider)?.call(l) ?? const [];
    final details = [
      if (!listed) l.watchUnlisted,
      if (score?.score != null) l.watchScore('${score!.score}'),
      l.watchAlerts(item.activeAlerts),
    ].join(' · ');

    final note = item.note?.trim();
    final cp = context.cp;
    return Dismissible(
      key: ValueKey('watch-${item.id}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => _remove(context, ref),
      background: Container(
        color: cp.negative,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: CpSpace.xl),
        child: Icon(Icons.delete_outline, color: cp.onNegative),
      ),
      child: InkWell(
        key: Key('watch-row-${item.symbol}'),
        onTap: pair == null ? null : () => openPairAnalysis(context, pair),
        // v4 (D-168): a 60 dp row under a hairline, as the market rows.
        child: Padding(
          padding: const EdgeInsets.only(left: CpSpace.page),
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: divider
                  ? Border(bottom: BorderSide(color: cp.border))
                  : null,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 60),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 10, 4, 10),
                child: Row(
                  children: [
                    CoinLogo(
                      symbol: pair?.baseAsset ?? item.symbol,
                      url: pair?.logoUrl,
                      size: 32,
                    ),
                    const SizedBox(width: CpSpace.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          pair == null
                              ? PairLabel.symbol(
                                  item.symbol,
                                  style: text.titleMedium,
                                )
                              : PairLabel(
                                  base: pair.baseAsset,
                                  quote: pair.quoteAsset,
                                  style: text.titleMedium,
                                ),
                          const SizedBox(height: 2),
                          // One line at 360 dp: the price column takes less.
                          Text(
                            details,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.bodySmall?.copyWith(color: cp.muted),
                          ),
                          // The Trader's note, as the web shows it.
                          if (note != null && note.isNotEmpty)
                            Text(
                              note,
                              key: Key('watch-note-${item.symbol}'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.bodySmall?.copyWith(
                                color: cp.faint,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: CpSpace.sm),
                    // Price over its 24 h change. As the web, the change is a
                    // Spot figure: a Futures-only pair reads "--".
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          formatPrice(ticker?.displayPrice, pair?.tickSize),
                          style: CpText.numbers(
                            text.titleMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(height: CpSpace.xs),
                        ChangeChip.percent(
                          market == Market.spot
                              ? ticker?.changePercent24h
                              : null,
                          minWidth: 72,
                        ),
                      ],
                    ),
                    PopupMenuButton<String>(
                      key: Key('watch-menu-${item.symbol}'),
                      onSelected: (action) {
                        for (final extra in extras) {
                          if (extra.id == action) {
                            return extra.run(context, pair!);
                          }
                        }
                        switch (action) {
                          case 'edit':
                            _edit(context, ref);
                          default:
                            _remove(context, ref);
                        }
                      },
                      itemBuilder: (_) => [
                        for (final extra in extras)
                          PopupMenuItem(
                            value: extra.id,
                            child: Text(extra.label),
                          ),
                        PopupMenuItem(value: 'edit', child: Text(l.watchEdit)),
                        PopupMenuItem(
                          value: 'remove',
                          child: Text(l.watchRemove),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A state (empty, failed) that still pulls to refresh.
class _Scrollable extends StatelessWidget {
  const _Scrollable({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: const EdgeInsets.only(top: CpSpace.xl * 2),
    children: [child],
  );
}

/// Removes [item], asking MSG26 first when alerts go with it. Always false:
/// the reloaded list drops the row, a Dismissible never does.
Future<bool> removeWatchItem(
  BuildContext context,
  WidgetRef ref,
  WatchItem item,
) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final controller = ref.read(watchlistControllerProvider.notifier);
  try {
    var outcome = await controller.remove(item);
    if (outcome is NeedsConfirmation && context.mounted) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(
            l.msg26(
              item.symbol,
              '${outcome is NeedsConfirmation ? outcome.alerts : 0}',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l.commonCancel),
            ),
            FilledButton(
              key: const Key('confirm-remove'),
              onPressed: () => Navigator.pop(context, true),
              child: Text(l.watchRemove),
            ),
          ],
        ),
      );
      if (!(confirmed ?? false)) return false;
      outcome = await controller.remove(item, confirmedAlerts: outcome.alerts);
    }
  } on ApiFailure catch (failure) {
    messenger.showSnackBar(SnackBar(content: Text(failureText(l, failure))));
  }
  // The reloaded list drops the row; the Dismissible itself never does.
  return false;
}

/// The star of a pair's analysis screen: "Add to watchlist" / "Watching"
/// (SRS 3.4.1: add from SCR-10, SCR-11). The words are the tooltip and the
/// screen reader's label; the filled star is the state.
class WatchToggle extends ConsumerStatefulWidget {
  const WatchToggle({required this.pair, super.key});

  final MarketPair pair;

  @override
  ConsumerState<WatchToggle> createState() => _WatchToggleState();
}

class _WatchToggleState extends ConsumerState<WatchToggle> {
  bool _pending = false;

  Future<void> _add() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _pending = true);
    try {
      final item = await ref
          .read(watchlistControllerProvider.notifier)
          .add(widget.pair.pairId);
      messenger.showSnackBar(SnackBar(content: Text(l.msg25(item.symbol))));
    } on ApiFailure catch (failure) {
      messenger.showSnackBar(SnackBar(content: Text(failureText(l, failure))));
    } finally {
      if (mounted) setState(() => _pending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(watchlistControllerProvider);
    final item = state.items
        .where((item) => item.pairId == widget.pair.pairId)
        .firstOrNull;
    if (item != null) {
      return IconButton.filledTonal(
        key: const Key('watch-toggle'),
        tooltip: l.watchWatching,
        onPressed: _pending
            ? null
            : () async {
                setState(() => _pending = true);
                await removeWatchItem(context, ref, item);
                if (mounted) setState(() => _pending = false);
              },
        icon: const Icon(Icons.star),
      );
    }
    return IconButton.outlined(
      key: const Key('watch-toggle'),
      tooltip: l.watchAddToWatchlist,
      onPressed: _pending || state.watchlist == null ? null : _add,
      icon: const Icon(Icons.star_border),
    );
  }
}
