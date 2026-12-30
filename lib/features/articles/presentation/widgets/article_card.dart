import 'package:flutter/material.dart';

import '../../domain/article.dart';
import 'fallback_notice.dart';
import 'offline_notice.dart';

/// A tappable summary of an article, used on the home screen.
class ArticleCard extends StatelessWidget {
  const ArticleCard({
    required this.article,
    required this.onTap,
    this.heading,
    super.key,
  });

  final Article article;
  final VoidCallback onTap;

  /// A small label above the title, such as "Article of the day".
  final String? heading;

  /// What TalkBack reads for the whole card, in reading order: why it is
  /// in English or the saved copy first, then the article.
  String get semanticsLabel => [
    if (article.isFallback) FallbackNotice.articleMessage,
    if (article.fromCache) OfflineNotice.message,
    ?heading,
    article.title,
    '${article.language.englishName}, ${article.readingMinutes} min read',
    article.summary,
  ].join('. ');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // One focus stop for the card (ACCESSIBILITY.md rows 2 and 3): the
    // label above replaces the separate texts and chips.
    return Semantics(
      button: true,
      label: semanticsLabel,
      excludeSemantics: true,
      onTap: onTap,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // The notices come first, so the reader knows why the text is
                // in English or the saved copy before reading it.
                if (article.isFallback) ...[
                  const FallbackNotice(),
                  const SizedBox(height: 12),
                ],
                if (article.fromCache) ...[
                  const OfflineNotice(),
                  const SizedBox(height: 12),
                ],
                if (heading != null)
                  Text(
                    heading!,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Chip(label: Text(article.language.nativeName)),
                    Chip(label: Text('${article.readingMinutes} min read')),
                  ],
                ),
                const SizedBox(height: 8),
                Text(article.title, style: theme.textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text(article.summary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
