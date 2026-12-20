import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'api_config.dart';

part 'dio_provider.g.dart';

/// Builds the one HTTP client of the app. Separate from the provider so
/// a test can check the configuration without Riverpod.
Dio createDio() {
  final dio = Dio(
    BaseOptions(
      connectTimeout: ApiConfig.connectTimeout,
      receiveTimeout: ApiConfig.receiveTimeout,
      responseType: ResponseType.json,
      headers: {
        'accept': 'application/json',
        // Android and iOS send this header; Wikimedia reads it.
        'user-agent': ApiConfig.userAgent,
        // Browsers do not let apps change User-Agent, so Wikimedia also
        // reads this one. Sending both is what its policy suggests.
        'api-user-agent': ApiConfig.userAgent,
      },
    ),
  );
  if (kDebugMode) {
    // One line per request while developing: the status and the address.
    // The bodies are left out; an article is thousands of characters.
    dio.interceptors.add(
      InterceptorsWrapper(
        onResponse: (response, handler) {
          debugPrint('HTTP ${response.statusCode} ${response.realUri}');
          handler.next(response);
        },
        onError: (error, handler) {
          debugPrint('HTTP ${error.type.name} ${error.requestOptions.uri}');
          handler.next(error);
        },
      ),
    );
  }
  return dio;
}

/// The HTTP client, kept for the whole run so its connections are reused.
@Riverpod(keepAlive: true)
Dio dio(Ref ref) {
  final dio = createDio();
  ref.onDispose(dio.close);
  return dio;
}
