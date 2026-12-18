import 'dart:async';

class _CacheEntry<T> {
  _CacheEntry({required this.value, required this.expiresAt});

  final T value;
  final DateTime expiresAt;

  bool get isExpired => DateTime.now().isAfter(expiresAt);
}

/// Lightweight in-memory TTL response cache with stale-while-revalidate support
/// and in-flight request deduplication.
class ApiResponseCache {
  ApiResponseCache._();

  static final ApiResponseCache instance = ApiResponseCache._();

  final Map<String, _CacheEntry<dynamic>> _store = {};
  final Map<String, Future<dynamic>> _inFlight = {};

  /// Returns cached data if fresh; if expired and [staleWhileRevalidate] is true,
  /// returns stale data immediately while refreshing silently in the background.
  Future<T> getOrFetch<T>({
    required String key,
    required Future<T> Function() fetcher,
    Duration ttl = const Duration(minutes: 5),
    bool staleWhileRevalidate = true,
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh) {
      final entry = _store[key];
      if (entry != null) {
        if (!entry.isExpired) {
          return entry.value as T;
        }
        if (staleWhileRevalidate) {
          _refreshSilently<T>(key: key, fetcher: fetcher, ttl: ttl);
          return entry.value as T;
        }
      }
    }

    final active = _inFlight[key];
    if (active != null) {
      return await active as T;
    }

    final future = fetcher().then((result) {
      _store[key] = _CacheEntry<T>(
        value: result,
        expiresAt: DateTime.now().add(ttl),
      );
      return result;
    });

    _inFlight[key] = future;
    try {
      return await future;
    } finally {
      _inFlight.remove(key);
    }
  }

  void _refreshSilently<T>({
    required String key,
    required Future<T> Function() fetcher,
    required Duration ttl,
  }) {
    if (_inFlight.containsKey(key)) return;
    final future = fetcher().then((result) {
      _store[key] = _CacheEntry<T>(
        value: result,
        expiresAt: DateTime.now().add(ttl),
      );
      return result;
    }).catchError((Object error, StackTrace _) {
      return _store[key]?.value as T;
    });
    _inFlight[key] = future;
    future.whenComplete(() => _inFlight.remove(key));
  }

  void invalidate(String key) {
    _store.remove(key);
  }

  void invalidatePrefix(String prefix) {
    _store.removeWhere((k, _) => k.startsWith(prefix));
  }

  void clear() {
    _store.clear();
    _inFlight.clear();
  }
}
