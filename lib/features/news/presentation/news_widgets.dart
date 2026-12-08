import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/cp_tokens.dart';
import '../../../core/errors/api_failure.dart';
import '../../../core/errors/message_text.dart';
import '../../../core/format/age_format.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/cp_colors.dart';
import '../../../core/widgets/cp_tag.dart';
import '../domain/news.dart';

/// The page of an article in the app (D-129).
String newsArticleLocation(String id) => '/news/${Uri.encodeComponent(id)}';

/// The feed of one coin.
String newsCoinLocation(String coin) =>
    '/news?coin=${Uri.encodeQueryComponent(coin)}';

String newsSentimentLabel(AppLocalizations l, NewsSentiment sentiment) =>
    switch (sentiment) {
      NewsSentiment.bullish => l.newsBullish,
      NewsSentiment.neutral => l.newsNeutral,
      NewsSentiment.bearish => l.newsBearish,
    };

/// The sentiment chip: green, grey, red, always with its word.
class NewsSentimentTag extends StatelessWidget {
  const NewsSentimentTag(this.sentiment, {super.key});

  final NewsSentiment sentiment;

  @override
  Widget build(BuildContext context) {
    final cp = context.cp;
    return CpTag(
      newsSentimentLabel(AppLocalizations.of(context), sentiment),
      color: switch (sentiment) {
        NewsSentiment.bullish => cp.positive,
        NewsSentiment.bearish => cp.negative,
        NewsSentiment.neutral => null,
      },
    );
  }
}

/// The outlet's cover image, loaded from the outlet (D-129), or a quiet
/// placeholder when there is none, while it loads and when it fails.
/// Decorative: the headline is always written next to it.
class NewsCover extends StatelessWidget {
  const NewsCover({required this.url, super.key});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final cp = context.cp;
    final placeholder = ColoredBox(
      color: cp.raised,
      child: Center(
        child: Icon(
          Icons.newspaper_outlined,
          color: cp.muted.withValues(alpha: 0.6),
        ),
      ),
    );
    final url = this.url;
    return ExcludeSemantics(
      child: url == null
          ? placeholder
          : Image.network(
              url,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) =>
                  progress == null ? child : placeholder,
              errorBuilder: (_, _, _) => placeholder,
            ),
    );
  }
}

/// One SCR-28 item as a news site lists it: the cover, the headline, two
/// lines of the summary (or the excerpt), then the source, the age, the
/// sentiment and the coin tags. The whole card opens the article.
class NewsCard extends StatelessWidget {
  const NewsCard({required this.article, required this.now, super.key});

  final NewsArticle article;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    final text = Theme.of(context).textTheme;
    final summary = article.summary;
    return InkWell(
      key: Key('news-card-${article.id}'),
      onTap: () => context.push(newsArticleLocation(article.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: CpSpace.page,
          vertical: 10,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(CpRadius.chip),
              child: SizedBox(
                width: 96,
                height: 72,
                child: NewsCover(url: article.imageUrl),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    article.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleSmall,
                  ),
                  if (summary != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      summary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(color: cp.muted),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        '${article.source} · '
                        '${formatAge(l, article.publishedAt, now)}',
                        style: text.bodySmall?.copyWith(color: cp.muted),
                      ),
                      if (article.sentiment case final sentiment?)
                        NewsSentimentTag(sentiment),
                      for (final coin in article.coins) CpTag(coin),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What went wrong, with Try again.
class NewsFailure extends StatelessWidget {
  const NewsFailure({required this.failure, required this.onRetry, super.key});

  final Object failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final reason = switch (failure) {
      final ApiFailure failure => failureText(l, failure),
      _ => l.msg43(l.errorUnknownReference),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(reason, style: TextStyle(color: context.cp.muted)),
        TextButton(onPressed: onRetry, child: Text(l.commonRetry)),
      ],
    );
  }
}

/// Cards of grey blocks while the feed loads (shape of a [NewsCard]).
class NewsSkeleton extends StatelessWidget {
  const NewsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final grey = context.cp.raised;
    Widget bar(double? width, double height) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: grey,
        borderRadius: BorderRadius.circular(CpRadius.tag),
      ),
    );
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 6,
      itemBuilder: (_, _) => Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: CpSpace.page,
          vertical: 10,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            bar(96, 72),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  bar(double.infinity, 14),
                  const SizedBox(height: 6),
                  bar(180, 14),
                  const SizedBox(height: 12),
                  bar(120, 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
