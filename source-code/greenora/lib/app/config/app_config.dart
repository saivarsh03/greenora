/// Centralized application configuration.
///
/// Values can be supplied at build/run time via `--dart-define`.
final class AppConfig {
  const AppConfig._();

  static const String appName = 'Greenora';

  static const String environment = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'dev',
  );

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.greenora.example/v1',
  );

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);

  static bool get isProduction => environment == 'prod';
}
