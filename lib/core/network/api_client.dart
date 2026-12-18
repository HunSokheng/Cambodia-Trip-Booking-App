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
      connectTimeout: config.connectTimeout,
      receiveTimeout: config.receiveTimeout,
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
      // Do not forward Authorization headers through automatic redirects.
      followRedirects: false,
    ),
  );
  dio.interceptors.addAll([
    HttpsOnlyInterceptor(allowedOrigin: config.apiBaseUrl),
    AuthInterceptor(tokens, allowedOrigin: config.apiBaseUrl),
    LoggingInterceptor(),
  ]);
  return dio;
}

/// Allows HTTPS requests only to the configured API origin.
class HttpsOnlyInterceptor extends Interceptor {
  HttpsOnlyInterceptor({required Uri allowedOrigin})
    : _allowedOrigin = allowedOrigin;

  final Uri _allowedOrigin;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (options.uri.scheme != 'https' ||
        options.uri.origin != _allowedOrigin.origin) {
      handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.cancel,
          error: const NetworkException(
            'Blocked request outside the configured HTTPS API origin',
          ),
        ),
      );
      return;
    }
    handler.next(options);
  }
}

/// Adds `Authorization: Bearer <token>` when a token is stored.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._tokens, {required Uri allowedOrigin})
    : _allowedOrigin = allowedOrigin;

  final TokenStore _tokens;
  final Uri _allowedOrigin;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _tokens.readAccessToken();
    if (token != null &&
        token.isNotEmpty &&
        options.uri.origin == _allowedOrigin.origin) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
}

/// Logs method and status only: URL paths, headers, query values and bodies
/// may contain identifiers, tokens or personal data.
class LoggingInterceptor extends Interceptor {
  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    AppLogger.debug('http.response', {
      'method': response.requestOptions.method,
      'status': response.statusCode,
    });
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    AppLogger.warning('http.error', {
      'method': err.requestOptions.method,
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
