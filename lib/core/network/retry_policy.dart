import 'app_exception.dart';

/// How often a failed provider is tried again on its own.
const maxNetworkRetries = 2;

/// The retry rule given to the app's `ProviderScope`.
///
/// Riverpod 3 tries a failed provider again by itself. Only a
/// [NetworkException] is worth that: the connection may come back. A
/// missing article, a server error or an answer the app cannot read will
/// fail the same way again, so those show their error at once. Returns
/// the wait before the next try (1 s, then 2 s), or null to stop.
Duration? retryNetworkErrors(int retryCount, Object error) {
  if (error is! NetworkException || retryCount >= maxNetworkRetries) {
    return null;
  }
  return Duration(seconds: 1 << retryCount);
}
