import 'package:cambodia_trip_booking/app/config/app_config.dart';
import 'package:cambodia_trip_booking/core/data/json_asset_source.dart';
import 'package:cambodia_trip_booking/core/errors/app_exception.dart';
import 'package:cambodia_trip_booking/core/logging/app_logger.dart';
import 'package:cambodia_trip_booking/core/security/token_store.dart';
import 'package:cambodia_trip_booking/core/storage/key_value_store.dart';
import 'package:cambodia_trip_booking/core/validators/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators', () {
    test('name', () {
      expect(Validators.requiredName(''), ValidationError.nameRequired);
      expect(Validators.requiredName('  '), ValidationError.nameRequired);
      expect(Validators.requiredName('A'), ValidationError.nameTooShort);
      expect(Validators.requiredName('x' * 61), ValidationError.nameTooLong);
      expect(Validators.requiredName('Sok Dara'), isNull);
      expect(Validators.requiredName('សុខ ដារា'), isNull, reason: 'Khmer');
    });

    test('email', () {
      expect(Validators.email(''), ValidationError.emailRequired);
      expect(Validators.email('dara@'), ValidationError.emailInvalid);
      expect(Validators.email('dara@example'), ValidationError.emailInvalid);
      expect(Validators.email('dara@example.com'), isNull);
    });

    test('phone', () {
      expect(Validators.phone(''), ValidationError.phoneRequired);
      expect(Validators.phone('012-abc'), ValidationError.phoneInvalidChars);
      expect(Validators.phone('1234'), ValidationError.phoneLength);
      expect(Validators.phone('+855 12 345 678'), isNull);
      expect(Validators.phone('(012) 345-678'), isNull);
    });

    test('maxLength and sanitize', () {
      expect(Validators.maxLength(3)('abcd'), ValidationError.tooLong);
      expect(Validators.maxLength(3)('abc'), isNull);
      expect(Validators.maxLength(3)(null), isNull);
      expect(Validators.sanitize('  Dara\u0000\u0007 '), 'Dara');
    });
  });

  group('AppConfig', () {
    AppConfig config(String url, {bool mock = true, AppEnvironment? env}) =>
        AppConfig(
          environment: env ?? AppEnvironment.dev,
          apiBaseUrl: Uri.parse(url),
          useMockData: mock,
        );

    test('defaults are safe: dev, HTTPS, mock data', () {
      final c = AppConfig.fromEnvironment();
      expect(c.environment, AppEnvironment.dev);
      expect(c.apiBaseUrl.scheme, 'https');
      expect(c.useMockData, isTrue);
    });

    test('rejects plain HTTP', () {
      expect(
        () => config('http://api.example.com').validate(),
        throwsStateError,
      );
    });

    test('rejects placeholder and local hosts in production', () {
      for (final host in [
        'https://api.example.invalid',
        'https://api.example.com',
        'https://localhost',
        'https://127.0.0.1',
      ]) {
        expect(
          () => config(
            host,
            mock: false,
            env: AppEnvironment.prod,
          ).validate(),
          throwsStateError,
          reason: 'Production must reject $host',
        );
      }
    });

    test('rejects mock data in production', () {
      expect(
        () => config(
          'https://api.example.com',
          env: AppEnvironment.prod,
        ).validate(),
        throwsStateError,
      );
      config(
        'https://api.example.com',
        mock: false,
        env: AppEnvironment.prod,
      ).validate();
    });
  });

  group('AppLogger', () {
    late List<Map<String, Object?>> records;

    setUp(() {
      records = [];
      AppLogger.sink = records.add;
    });
    tearDown(() => AppLogger.sink = null);

    test('redacts personal data, recursively', () {
      final out = AppLogger.redact({
        'tripId': 'angkor_sunrise',
        'email': 'dara@example.com',
        'fullName': 'Dara',
        'contact': {
          'phone': '+855',
          'city': 'Siem Reap',
          'travellers': [
            {
              'fullName': 'Dara',
              'email': 'dara@example.com',
            },
            {
              'name': 'Sok',
              'city': 'Phnom Penh',
            },
          ],
        },
        'Authorization': 'Bearer x',
      });
      expect(out['tripId'], 'angkor_sunrise');
      expect(out['email'], '***');
      expect(out['fullName'], '***');
      expect(out['Authorization'], '***');
      expect(out['contact'], {
        'phone': '***',
        'city': 'Siem Reap',
        'travellers': [
          {
            'fullName': '***',
            'email': '***',
          },
          {
            'name': '***',
            'city': 'Phnom Penh',
          },
        ],
      });
    });

    test('errors log the type, never the message', () {
      AppLogger.error(
        'test.failed',
        error: Exception('dara@example.com was rejected'),
      );
      final data = records.single['data']! as Map<String, Object?>;
      expect(data['errorType'], '_Exception');
      expect(records.single.toString(), isNot(contains('dara@example.com')));
    });
  });

  group('AppException', () {
    test('from() keeps app exceptions and wraps others', () {
      const e = NotFoundException('x');
      expect(UnexpectedException.from(e), same(e));
      expect(
        UnexpectedException.from(StateError('boom')),
        isA<UnexpectedException>(),
      );
    });
  });

  group('JsonAssetSource', () {
    test('reads the list under a key', () async {
      final source = JsonAssetSource(
        (_) async => '{"_notice": "sample", "items": [{"id": "a"}]}',
      );
      expect(await source.list('x.json', 'items'), [
        {'id': 'a'},
      ]);
    });

    test('wraps missing files and bad JSON in StorageException', () {
      final missing = JsonAssetSource((_) async => throw Exception('nope'));
      final bad = JsonAssetSource((_) async => '{not json');
      expect(missing.list('x', 'items'), throwsA(isA<StorageException>()));
      expect(bad.list('x', 'items'), throwsA(isA<StorageException>()));
    });
  });

  group('TokenStore', () {
    test('saves, reads and clears tokens', () async {
      final store = InMemoryStore();
      final tokens = TokenStore(store);
      expect(await tokens.readAccessToken(), isNull);
      await tokens.save(accessToken: 'a1', refreshToken: 'r1');
      expect(await tokens.readAccessToken(), 'a1');
      expect(await tokens.readRefreshToken(), 'r1');
      await tokens.clear();
      expect(store.data, isEmpty);
    });
  });
}
