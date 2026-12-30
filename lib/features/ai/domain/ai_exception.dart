/// Every way an AI answer can fail. Sealed, so the AI tools screen must
/// show each one with its own message. The article itself is never
/// changed by any of them.
sealed class AiException implements Exception {
  const AiException(this.message);

  /// A short sentence that is safe to show to the reader.
  final String message;

  /// Whether asking again may give a different result.
  bool get canRetry => true;

  @override
  String toString() => message;
}

/// The model did not answer in time.
final class AiTimeoutException extends AiException {
  const AiTimeoutException() : super('The AI took too long to answer.');
}

/// The model declined (for example a safety filter, or a request limit).
final class AiRefusedException extends AiException {
  const AiRefusedException([
    super.message = 'The AI would not answer for this article.',
  ]);

  @override
  bool get canRetry => false;
}

/// The model answered, but not with something the app can use: empty
/// text, or a quiz with missing options or an impossible right answer.
/// It is not shown.
final class AiInvalidAnswerException extends AiException {
  const AiInvalidAnswerException()
    : super(
        'The AI gave an answer that could not be used, so it is not shown.',
      );
}

/// The AI service could not be reached.
final class AiUnavailableException extends AiException {
  const AiUnavailableException([
    super.message = 'The AI service cannot be reached right now.',
  ]);
}
