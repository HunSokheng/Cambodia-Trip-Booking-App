import 'package:cambodia_trip_booking/app/config/app_config.dart';
import 'package:cambodia_trip_booking/core/errors/app_exception.dart';
import 'package:cambodia_trip_booking/core/logging/app_logger.dart';
import 'package:cambodia_trip_booking/core/network/api_client.dart';
import 'package:cambodia_trip_booking/core/security/token_store.dart';
import 'package:cambodia_trip_booking/core/storage/key_value_store.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRequestHandler extends Mock implements RequestInterceptorHandler {}

class _MockTokenStore extends Mock implements TokenStore {}

class _MockResponseHandler extends Mock implements ResponseInterceptorHandler {}

void main() {
  setUpAll(() {
    registerFallbackValue(RequestOptions());
    registerFallbackValue(DioException(requestOptions: RequestOptions()));
  });

  group('createDio', () {
    test('disables automatic redirects for authenticated requests', () {
      final config = AppConfig(
        environment: AppEnvironment.dev,
        apiBaseUrl: Uri.parse('https://api.example.com'),
        useMockData: true,
      );
      final dio = createDio(config, TokenStore(InMemoryStore()));

      expect(dio.options.followRedirects, isFalse);
      expect(dio.interceptors, hasLength(3));
    });
  });

  group('HttpsOnlyInterceptor', () {
    test('passes HTTPS requests through', () {
      final handler = _MockRequestHandler();
      final options = RequestOptions(path: 'https://api.example.com/v1/trips');
      HttpsOnlyInterceptor(
        allowedOrigin: Uri.parse('https://api.example.com'),
      ).onRequest(options, handler);
      verify(() => handler.next(options)).called(1);
      verifyNever(() => handler.reject(any()));
    });

    test('blocks a different HTTPS origin before it is sent', () {
      final handler = _MockRequestHandler();
      final options = RequestOptions(path: 'https://attacker.example/collect');
      HttpsOnlyInterceptor(
        allowedOrigin: Uri.parse('https://api.example.com'),
      ).onRequest(options, handler);
      final error =
          verify(() => handler.reject(captureAny())).captured.single
              as DioException;
      expect(error.error, isA<NetworkException>());
      verifyNever(() => handler.next(any()));
    });

    test('blocks plain HTTP before it is sent', () {
      final handler = _MockRequestHandler();
      final options = RequestOptions(path: 'http://api.example.com/v1/trips');
      HttpsOnlyInterceptor(
        allowedOrigin: Uri.parse('https://api.example.com'),
      ).onRequest(options, handler);
      final error =
          verify(() => handler.reject(captureAny())).captured.single
              as DioException;
      expect(error.error, isA<NetworkException>());
      verifyNever(() => handler.next(any()));
    });
  });

  group('AuthInterceptor', () {
    test('adds a bearer token when one is stored', () async {
      final tokens = _MockTokenStore();
      when(tokens.readAccessToken).thenAnswer((_) async => 'abc');
      final handler = _MockRequestHandler();
      final options = RequestOptions(path: 'https://api.example.com');
      await AuthInterceptor(
        tokens,
        allowedOrigin: Uri.parse('https://api.example.com'),
      ).onRequest(options, handler);
      expect(options.headers['Authorization'], 'Bearer abc');
      verify(() => handler.next(options)).called(1);
    });

    test('does not send a token to another HTTPS origin', () async {
      final tokens = _MockTokenStore();
      when(tokens.readAccessToken).thenAnswer((_) async => 'abc');
      final handler = _MockRequestHandler();
      final options = RequestOptions(path: 'https://attacker.example/collect');
      await AuthInterceptor(
        tokens,
        allowedOrigin: Uri.parse('https://api.example.com'),
      ).onRequest(options, handler);
      expect(options.headers.containsKey('Authorization'), isFalse);
      verify(() => handler.next(options)).called(1);
    });

    test('sends no header without a token', () async {
      final handler = _MockRequestHandler();
      final options = RequestOptions(path: 'https://api.example.com');
      await AuthInterceptor(
        TokenStore(InMemoryStore()),
        allowedOrigin: Uri.parse('https://api.example.com'),
      ).onRequest(options, handler);
      expect(options.headers.containsKey('Authorization'), isFalse);
    });
  });

  group('LoggingInterceptor', () {
    test('does not include URL paths in log records', () {
      final records = <Map<String, Object?>>[];
      final previousSink = AppLogger.sink;
      final previousLevel = AppLogger.minLevel;
      AppLogger.sink = records.add;
      AppLogger.minLevel = LogLevel.debug;
      addTearDown(() {
        AppLogger.sink = previousSink;
        AppLogger.minLevel = previousLevel;
      });

      final options = RequestOptions(
        path: 'https://api.example.com/users/dara@example.com',
      );
      final response = Response(requestOptions: options, statusCode: 200);
      final handler = _MockResponseHandler();
      LoggingInterceptor().onResponse(response, handler);

      expect(records.single['data'], {'method': 'GET', 'status': 200});
      verify(() => handler.next(response)).called(1);
    });
  });

  group('mapDioException', () {
    DioException response(int status) => DioException(
      requestOptions: RequestOptions(path: '/v1/trips'),
      type: DioExceptionType.badResponse,
      response: Response(
        requestOptions: RequestOptions(path: '/v1/trips'),
        statusCode: status,
      ),
    );

    test('maps transport and HTTP errors to AppException types', () {
      expect(
        mapDioException(
          DioException(
            requestOptions: RequestOptions(),
            type: DioExceptionType.connectionTimeout,
          ),
        ),
        isA<NetworkException>(),
      );
      expect(mapDioException(response(401)), isA<UnauthorizedException>());
      expect(mapDioException(response(404)), isA<NotFoundException>());
      expect(mapDioException(response(422)), isA<ValidationException>());
      final server = mapDioException(response(503));
      expect(server, isA<ServerException>());
      expect((server as ServerException).statusCode, 503);
    });
  });
}
