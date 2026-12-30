import 'package:flutter/material.dart';

/// Tells the reader that Wikipedia could not be reached and the article
/// shown is the copy saved on the phone, which may be out of date.
///
/// An icon and words, not only a colour, so the state is clear to every
/// reader and to screen readers.
class OfflineNotice extends StatelessWidget {
  const OfflineNotice({super.key});

  static const headline = 'You are offline.';
  static const detail = ' Showing the copy saved on your phone.';
  static const message = '$headline$detail';

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    // A border and a bold first sentence: in the user test the reader
    // took the saved copy for a page that was still loading (USER_TEST.md).
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.tertiaryContainer,
        border: Border.all(color: colors.onTertiaryContainer, width: 1.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(Icons.cloud_off, color: colors.onTertiaryContainer, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Text.rich(
                const TextSpan(
                  children: [
                    TextSpan(
                      text: headline,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(text: detail),
                  ],
                ),
                style: TextStyle(color: colors.onTertiaryContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
