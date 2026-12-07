import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/cp_tokens.dart';
import '../../../core/auth/session_controller.dart';
import '../../../core/errors/message_text.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/cp_colors.dart';
import '../../../core/widgets/empty_state.dart';
import '../application/news_controller.dart';
import '../domain/news.dart';
import 'news_widgets.dart';

/// SCR-28 News Feed (SRS 3.8.1, UC-34): aggregated news newest first, the
/// AI's headline and summary once an article is summarized, its sentiment
/// and coin tags, the same on every plan (D-130). Filters by coin,
/// sentiment and period; [coin] is the coin it opened on (a pair's news).
/// An item opens its page in the app (D-129).
class NewsScreen extends ConsumerWidget {
  const NewsScreen({this.coin, super.key});

  final String? coin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final provider = newsFeedControllerProvider(coin);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final items = state.items;
    final cp = context.cp;
    final text = Theme.of(context).textTheme;

    final Widget body;
    if (items == null && state.failure != null) {
      body = ListView(
        key: const Key('news-failure'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(CpSpace.lg),
        children: [
          NewsFailure(failure: state.failure!, onRetry: controller.load),
        ],
      );
    } else if (items == null) {
      body = const NewsSkeleton(key: Key('news-loading'));
    } else if (items.isEmpty) {
      body = ListView(
        key: const Key('news-empty'),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          EmptyState(
            icon: Icons.newspaper_outlined,
            message: state.filter.active
                ? l.newsEmptyFiltered
                : '${l.newsEmpty}\n${l.newsEmptyHint}',
          ),
        ],
      );
    } else {
      final now = ref.read(clockProvider)();
      body = NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification.metrics.extentAfter < 400) controller.loadMore();
          return false;
        },
        child: ListView.builder(
          key: const Key('news-list'),
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 24),
          itemCount: items.length + 1,
          itemBuilder: (context, index) {
            if (index < items.length) {
              return NewsCard(article: items[index], now: now);
            }
            return Padding(
              padding: const EdgeInsets.fromLTRB(
                CpSpace.page,
                8,
                CpSpace.page,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (state.moreFailure case final failure?)
                    Column(
                      key: const Key('news-more-failure'),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          failureText(l, failure),
                          style: TextStyle(color: cp.negative),
                        ),
                        TextButton(
                          onPressed: controller.retryMore,
                          child: Text(l.commonRetry),
                        ),
                      ],
                    )
                  else if (state.hasMore)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(8),
                        child: CircularProgressIndicator(),
                      ),
                    ),
                  const SizedBox(height: 8),
                  Text(
                    l.newsDisclaimer,
                    key: const Key('news-disclaimer'),
                    style: text.bodySmall?.copyWith(color: cp.muted),
                  ),
                ],
              ),
            );
          },
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.newsTitle)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Filters(filter: state.filter, onChanged: controller.setFilter),
          Expanded(
            child: RefreshIndicator(onRefresh: controller.load, child: body),
          ),
        ],
      ),
    );
  }
}

/// SRS 3.8.1 filters: coin, sentiment and period (7 days by default). The
/// coin applies when submitted or when the field is left, so each
/// keystroke is not a request.
class _Filters extends StatefulWidget {
  const _Filters({required this.filter, required this.onChanged});

  final NewsFilter filter;
  final ValueChanged<NewsFilter> onChanged;

  @override
  State<_Filters> createState() => _FiltersState();
}

class _FiltersState extends State<_Filters> {
  late final _coin = TextEditingController(text: widget.filter.coin ?? '');
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus) _applyCoin();
    });
  }

  @override
  void didUpdateWidget(_Filters old) {
    super.didUpdateWidget(old);
    // Clear filters wins over what was typed.
    if (widget.filter.coin != old.filter.coin &&
        coinSymbolOf(_coin.text) != widget.filter.coin) {
      _coin.text = widget.filter.coin ?? '';
    }
  }

  @override
  void dispose() {
    _coin.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _applyCoin() {
    final symbol = coinSymbolOf(_coin.text);
    if (symbol == widget.filter.coin) return;
    widget.onChanged(
      symbol == null
          ? widget.filter.copyWith(clearCoin: true)
          : widget.filter.copyWith(coin: symbol),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final filter = widget.filter;
    final text = Theme.of(context).textTheme;
    Widget sentiment(String key, String label, NewsSentiment? value) =>
        ChoiceChip(
          key: Key('news-sentiment-$key'),
          label: Text(label),
          selected: filter.sentiment == value,
          onSelected: (_) => widget.onChanged(
            value == null
                ? filter.copyWith(clearSentiment: true)
                : filter.copyWith(sentiment: value),
          ),
        );
    return Padding(
      padding: const EdgeInsets.fromLTRB(CpSpace.page, 4, CpSpace.page, 8),
      child: Column(
        key: const Key('news-filters'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.newsSubtitle,
            style: text.bodySmall?.copyWith(color: context.cp.muted),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('news-coin'),
                  controller: _coin,
                  focusNode: _focus,
                  textCapitalization: TextCapitalization.characters,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    labelText: l.newsCoin,
                    hintText: l.newsCoinHint,
                    isDense: true,
                    prefixIcon: const Icon(Icons.search),
                  ),
                  onSubmitted: (_) => _applyCoin(),
                ),
              ),
              if (filter.active) ...[
                const SizedBox(width: 8),
                TextButton.icon(
                  key: const Key('news-clear'),
                  onPressed: () {
                    _coin.clear();
                    widget.onChanged(const NewsFilter());
                  },
                  icon: const Icon(Icons.close, size: 16),
                  label: Text(l.newsClearFilters),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          // Every choice in sight at 360 dp, on a second line if needed.
          Wrap(
            spacing: 8,
            children: [
              sentiment('any', l.newsSentimentAny, null),
              for (final value in NewsSentiment.values)
                sentiment(value.wire, newsSentimentLabel(l, value), value),
            ],
          ),
          const SizedBox(height: 8),
          SegmentedButton<NewsRange>(
            key: const Key('news-range'),
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: NewsRange.day, label: Text(l.newsRange24h)),
              ButtonSegment(value: NewsRange.week, label: Text(l.newsRange7d)),
              ButtonSegment(
                value: NewsRange.month,
                label: Text(l.newsRange30d),
              ),
            ],
            selected: {filter.range},
            onSelectionChanged: (selection) =>
                widget.onChanged(filter.copyWith(range: selection.first)),
          ),
        ],
      ),
    );
  }
}
