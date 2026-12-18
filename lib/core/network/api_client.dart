import 'package:dio/dio.dart';

import '../../app/config/app_config.dart';
import '../errors/app_exception.dart';
import '../logging/app_logger.dart';
import '../security/token_store.dart';

/// Builds the single, centrally configured HTTP client.
///
/// Repositories get it from `dioProvider`. While `AppConfig.useMockData` is
/// true (the default until a backend exists), nothing calls it.
Dio createDio(AppConfig config, TokenStore tokens) {
  final dio = Dio(
    BaseOptions(
      baseUrl: config.apiBaseUrl.toString(),
      followRedirects: false,
      connectTimeout: config.connectTimeout,
      receiveTimeout: config.receiveTimeout,
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
    ),
  );
  dio.interceptors.addAll([
    HttpsOnlyInterceptor(),
    AuthInterceptor(tokens),
    LoggingInterceptor(),
  ]);
  return dio;
}

/// Rejects any request that is not HTTPS, even if a full URL is passed.
class HttpsOnlyInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (options.uri.scheme != 'https' ||
        (options.baseUrl.isNotEmpty &&
            options.uri.origin != Uri.parse(options.baseUrl).origin)) {
      handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.cancel,
          error: const NetworkException('Blocked non-HTTPS request'),
        ),
      );
      return;
    }
    handler.next(options);
  }
}

/// Adds `Authorization: Bearer <token>` when a token is stored.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._tokens);

  final TokenStore _tokens;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    String? token;
    try {
      token = await _tokens.readAccessToken();
    } on Object {
      handler.reject(
        DioException(
          requestOptions: options,
          error: const StorageException('Token unavailable'),
        ),
      );
      return;
    }
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
}

/// Logs method, path and status only: never headers, query values or bodies,
/// which may contain tokens or personal data.
class LoggingInterceptor extends Interceptor {
  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    AppLogger.debug('http.response', {
      'method': response.requestOptions.method,
      'path': response.requestOptions.uri.path,
      'status': response.statusCode,
    });
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    AppLogger.warning('http.error', {
      'method': err.requestOptions.method,
      'path': err.requestOptions.uri.path,
      'status': err.response?.statusCode,
      'type': err.type.name,
    });
    handler.next(err);
  }
}

/// Converts a [DioException] into the app's [AppException] hierarchy.
/// Remote data sources call this in their `catch` blocks.
AppException mapDioException(DioException e) {
  if (e.error is AppException) return e.error! as AppException;
  return switch (e.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.connectionError => NetworkException(e.type.name, e),
    DioExceptionType.badResponse => switch (e.response?.statusCode) {
      401 || 403 => const UnauthorizedException(),
      404 => NotFoundException(e.requestOptions.uri.path),
      400 || 422 => ValidationException('HTTP ${e.response?.statusCode}'),
      final code => ServerException('HTTP $code', statusCode: code, cause: e),
    },
    _ => UnexpectedException(e.type.name, e),
  };
}
