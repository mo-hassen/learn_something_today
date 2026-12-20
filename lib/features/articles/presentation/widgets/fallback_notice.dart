import 'package:flutter/material.dart';

/// Tells the reader that English is shown because Amharic Wikipedia has
/// nothing in Amharic here. The default [message] is for an article.
class FallbackNotice extends StatelessWidget {
  const FallbackNotice({this.message = articleMessage, super.key});

  static const articleMessage =
      'There is no Amharic article on this topic yet. '
      'Showing the English article.';

  /// For the "On this day" events, which Amharic Wikipedia does not have.
  static const eventsMessage =
      'Amharic Wikipedia has no "On this day" events. '
      'Showing them in English.';

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(Icons.info_outline, color: colors.onSecondaryContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: colors.onSecondaryContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
