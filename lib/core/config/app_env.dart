/// Centralized environment & runtime mode configuration for OjiKart.
///
/// Switch from local mock payloads to live production REST APIs by either:
/// 1. Passing `--dart-define=USE_MOCK_API=false --dart-define=API_BASE_URL=https://api.ojikart.com/api/`
/// 2. Or flipping [useMockApi] defaultValue to `false`.
class AppEnv {
  const AppEnv._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:5000/api/',
  );

  /// Single master switch controlling Mock vs Production REST repositories.
  static const bool _defaultUseMockApi = bool.fromEnvironment(
    'USE_MOCK_API',
    defaultValue: true,
  );

  /// Mutable runtime override (useful for tests or QA environment switchers);
  /// defaults to [_defaultUseMockApi].
  static bool useMockApi = _defaultUseMockApi;

  /// Default TTL for read-heavy endpoints (config, home feed, categories, filters).
  static const Duration defaultCacheTtl = Duration(minutes: 5);

  /// Default search debounce duration.
  static const Duration searchDebounce = Duration(milliseconds: 300);

  /// Max automatic retries on transient GET network/timeout errors.
  static const int maxGetRetries = 2;
}
