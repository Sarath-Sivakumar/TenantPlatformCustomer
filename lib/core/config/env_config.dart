/// Runtime environment configuration supplied via `--dart-define` or safe
/// development defaults.
///
/// NOTE: Until the shared backend API contract and environment URLs are
/// confirmed, [useMockRepositories] defaults to `true` and [apiBaseUrl] uses a
/// clearly marked placeholder.
enum AppEnvironment {
  development,
  staging,
  production,
}

abstract final class EnvConfig {
  static const String _envName = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );

  /// Placeholder base URL until the shared platform backend URL is confirmed.
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.placeholder.triarch-loyalty.invalid/v1',
  );

  /// Controls whether mock repositories are used in place of live API calls.
  /// Must be set to `false` via `--dart-define=USE_MOCK_REPOSITORIES=false`
  /// once the shared backend endpoints are integrated.
  static const bool useMockRepositories = bool.fromEnvironment(
    'USE_MOCK_REPOSITORIES',
    defaultValue: true,
  );

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);

  static AppEnvironment get environment {
    switch (_envName.toLowerCase()) {
      case 'production':
      case 'prod':
        return AppEnvironment.production;
      case 'staging':
      case 'stage':
        return AppEnvironment.staging;
      default:
        return AppEnvironment.development;
    }
  }

  static bool get isMockMode => useMockRepositories;
}
