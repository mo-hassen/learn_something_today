import 'package:dio/dio.dart';

/// The one family of errors the UI knows about.
///
/// Data sources translate whatever they throw into one of these, so a
/// screen can `switch` over the cases and never needs to import a plugin.
/// Because the class is `sealed`, adding a case makes every incomplete
/// `switch` fail to compile.
sealed class AppException implements Exception {
  const AppException(this.message);

  /// A short sentence that is safe to show to the user.
  final String message;

  @override
  String toString() => message;

  /// Maps a failed `dio` request to the closest [AppException], with a
  /// message the reader can act on. The rest of the app never sees dio.
  static AppException fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const NetworkException(
          'Wikipedia took too long to answer. Please try again.',
        );
      case DioExceptionType.connectionError:
        return const NetworkException(
          'No internet connection. Check your connection and try again.',
        );
      case DioExceptionType.badResponse:
        final status = e.response?.statusCode ?? 0;
        if (status == 404) {
          return const NotFoundException('Article not found.');
        }
        if (status == 429) {
          return const ServerException(
            429,
            'Wikipedia is busy. Please try again in a minute.',
          );
        }
        return ServerException(
          status,
          'Wikipedia is not available right now (error $status).',
        );
      case DioExceptionType.cancel:
        return const NetworkException('The request was cancelled.');
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return const NetworkException(
          'Wikipedia could not be reached. Please try again.',
        );
    }
  }
}

/// The thing that was asked for does not exist.
final class NotFoundException extends AppException {
  const NotFoundException(super.message);
}

/// The input was rejected (bad e-mail, wrong password, ...).
final class ValidationException extends AppException {
  const ValidationException(super.message);
}

/// The source could not be reached, or it did not answer in time.
/// Asking again may work, so the screens offer a retry.
final class NetworkException extends AppException {
  const NetworkException(super.message);
}

/// The source answered with an error (5xx, or 429 when it is busy).
final class ServerException extends AppException {
  const ServerException(this.statusCode, super.message);

  final int statusCode;
}

/// The answer did not have the shape the app expects.
final class ParseException extends AppException {
  const ParseException(super.message);
}

/// A user-facing sentence for any error that reaches the UI.
String describeError(Object error) {
  return switch (error) {
    final AppException e => e.message,
    _ => 'Something went wrong. Please try again.',
  };
}
