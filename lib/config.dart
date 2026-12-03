/// Compile-time config via `--dart-define` / `--dart-define-from-file`.
abstract final class AppConfig {
  static const apiKey = String.fromEnvironment('CAT_API_KEY');
  static const baseUrl = String.fromEnvironment(
    'CAT_API_BASE_URL',
    defaultValue: 'https://api.thecatapi.com/v1',
  );

  static bool get hasApiKey => apiKey.trim().isNotEmpty;
}
