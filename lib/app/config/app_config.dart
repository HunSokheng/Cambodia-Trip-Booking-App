/// Build environments. Select with
/// `flutter run --dart-define-from-file=env/dev.json`.
enum AppEnvironment { dev, staging, prod }

/// Environment-based configuration, read from compile-time `--dart-define`
/// values. Nothing secret belongs here: anything compiled into the app can
/// be extracted from it. API keys must stay on the server.
class AppConfig {
  const AppConfig({
    required this.environment,
    required this.apiBaseUrl,
    required this.useMockData,
    this.connectTimeout = const Duration(seconds: 10),
    this.receiveTimeout = const Duration(seconds: 20),
  });

  /// Reads `APP_ENV`, `API_BASE_URL` and `USE_MOCK_DATA`.
  factory AppConfig.fromEnvironment() {
    const env = String.fromEnvironment('APP_ENV', defaultValue: 'dev');
    const baseUrl = String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'https://api.example.invalid',
    );
    const mock = bool.fromEnvironment('USE_MOCK_DATA', defaultValue: true);
    final config = AppConfig(
      environment: AppEnvironment.values.asNameMap()[env] ?? AppEnvironment.dev,
      apiBaseUrl: Uri.parse(baseUrl),
      useMockData: mock,
    );
    config.validate();
    return config;
  }

  final AppEnvironment environment;
  final Uri apiBaseUrl;

  /// When true, repositories read the bundled sample data in
  /// `assets/mock_data/` instead of calling the API.
  final bool useMockData;
  final Duration connectTimeout;
  final Duration receiveTimeout;

  bool get isProduction => environment == AppEnvironment.prod;

  /// Fails fast on insecure configuration.
  void validate() {
    if (apiBaseUrl.scheme != 'https' ||
        apiBaseUrl.host.isEmpty ||
        apiBaseUrl.userInfo.isNotEmpty ||
        apiBaseUrl.hasQuery ||
        apiBaseUrl.hasFragment) {
      throw StateError(
        'API_BASE_URL must be HTTPS without credentials, query or fragment.',
      );
    }
    if (isProduction && useMockData) {
      throw StateError('Production builds must not use mock data.');
    }
  }
}
