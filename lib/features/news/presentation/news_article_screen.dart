import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/cp_tokens.dart';
import '../../../core/errors/api_failure.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/cp_colors.dart';
import '../../../core/web/web_links.dart';
import '../../../core/widgets/empty_state.dart';
import '../application/news_controller.dart';
import '../domain/news.dart';
import 'news_widgets.dart';

String _published(DateTime at) =>
    DateFormat('d MMM yyyy HH:mm').format(at.toLocal());

bool _gone(Object error) => switch (error) {
  ProblemFailure(:final problem) => problem.status == 404,
  UnexpectedFailure(:final status) => status == 404,
  _ => false,
};

/// An article of SCR-28 read in the app (D-129): source, time and
/// sentiment, the headline (and the outlet's when it was translated), the
/// coin tags, the cover image shown from the outlet, the article the AI
/// wrote again (its summary or excerpt until then), and at the end the
/// source with a link to the original. The original text is never stored
/// (BR-48).
class NewsArticleScreen extends ConsumerWidget {
  const NewsArticleScreen({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final article = ref.watch(newsArticleProvider(id));
    final Widget body = switch (article) {
      AsyncValue(:final value?) => _Article(detail: value),
      AsyncValue(:final error?) when _gone(error) => ListView(
        key: const Key('news-article-gone'),
        padding: const EdgeInsets.all(CpSpace.lg),
        children: [
          EmptyState(
            icon: Icons.search_off,
            message: '${l.newsGone}\n${l.newsGoneHint}',
          ),
          Center(
            child: OutlinedButton(
              key: const Key('news-all'),
              onPressed: () =>
                  context.canPop() ? context.pop() : context.go('/news'),
              child: Text(l.newsAll),
            ),
          ),
        ],
      ),
      AsyncValue(:final error?) => ListView(
        key: const Key('news-article-failure'),
        padding: const EdgeInsets.all(CpSpace.lg),
        children: [
          NewsFailure(
            failure: error,
            onRetry: () => ref.invalidate(newsArticleProvider(id)),
          ),
        ],
      ),
      _ => const Center(
        key: Key('news-article-loading'),
        child: CircularProgressIndicator(),
      ),
    };
    return Scaffold(
      appBar: AppBar(title: Text(l.newsTitle)),
      body: body,
    );
  }
}

class _Article extends ConsumerWidget {
  const _Article({required this.detail});

  final NewsArticleDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    final text = Theme.of(context).textTheme;
    final article = detail.article;
    final paragraphs = detail.paragraphs;
    final summary = article.summary;
    final url = article.originalUrl;
    final note = text.bodySmall?.copyWith(color: cp.muted);
    return ListView(
      key: const Key('news-article'),
      padding: const EdgeInsets.fromLTRB(CpSpace.page, 8, CpSpace.page, 32),
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              article.source,
              style: text.bodySmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            Text(
              '· ${l.newsPublished(_published(article.publishedAt))}',
              style: note,
            ),
            if (article.sentiment case final sentiment?)
              NewsSentimentTag(sentiment),
          ],
        ),
        const SizedBox(height: 8),
        Semantics(
          header: true,
          child: Text(
            article.title,
            style: text.titleLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        if (article.translated) ...[
          const SizedBox(height: 4),
          Text(l.newsOriginalTitle(article.originalTitle), style: note),
        ],
        if (article.coins.isNotEmpty) ...[
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            children: [
              for (final coin in article.coins)
                ActionChip(
                  key: Key('news-coin-$coin'),
                  label: Text(coin),
                  tooltip: l.newsOfCoin(coin),
                  onPressed: () => context.push(newsCoinLocation(coin)),
                ),
            ],
          ),
        ],
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(CpRadius.group),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: NewsCover(url: article.imageUrl),
          ),
        ),
        if (article.imageUrl != null) ...[
          const SizedBox(height: 4),
          Text(l.newsImageCredit(article.source), style: note),
        ],
        const SizedBox(height: 16),
        if (paragraphs.isNotEmpty)
          for (final paragraph in paragraphs)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(paragraph, style: text.bodyLarge),
            )
        else ...[
          Text(
            article.aiSummarized ? l.newsBodyPending : l.newsExcerptOnly,
            key: const Key('news-body-note'),
            style: note?.copyWith(fontStyle: FontStyle.italic),
          ),
          if (summary != null) ...[
            const SizedBox(height: 8),
            Text(summary, style: text.bodyLarge),
          ],
        ],
        const SizedBox(height: 16),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(CpSpace.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.newsSource, style: note),
                const SizedBox(height: 4),
                Text(
                  article.source,
                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(article.originalTitle, style: note),
                if (url != null) ...[
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    key: const Key('news-read-original'),
                    onPressed: () =>
                        ref.read(webLinksProvider).openAddress(url),
                    icon: const Icon(Icons.open_in_new, size: 16),
                    label: Text(l.newsReadOriginal),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (article.aiSummarized) ...[
          const SizedBox(height: 12),
          Row(
            key: const Key('news-ai-note'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.auto_awesome, size: 14, color: cp.muted),
              const SizedBox(width: 6),
              Expanded(child: Text(l.newsAiRewritten, style: note)),
            ],
          ),
        ],
      ],
    );
  }
}
