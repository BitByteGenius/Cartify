import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_storage/get_storage.dart';

/// Encrypted token storage backed by `flutter_secure_storage` on device.
/// Automatically performs a safe one-time migration from legacy plain
/// `GetStorage` keys (`TOKEN`, `REFRESH_TOKEN`) and deletes the legacy entries.
/// Keeps an in-memory cache for synchronous Dio header injection and safe
/// fallback in headless widget tests.
class SecureTokenStorage {
  SecureTokenStorage._({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(),
            );

  static final SecureTokenStorage instance = SecureTokenStorage._();

  static const String _accessKey = 'ojikart_access_token';
  static const String _refreshKey = 'ojikart_refresh_token';
  static const String _legacyAccessKey = 'TOKEN';
  static const String _legacyRefreshKey = 'REFRESH_TOKEN';

  final FlutterSecureStorage _storage;
  String? _cachedAccess;
  String? _cachedRefresh;
  bool _hydrated = false;

  GetStorage? get _legacyBox {
    try {
      return GetStorage();
    } catch (_) {
      return null;
    }
  }

  /// Hydrates encrypted tokens into memory on app startup and migrates any
  /// legacy plain-text tokens out of `GetStorage`.
  Future<void> hydrate() async {
    if (_hydrated) return;
    _hydrated = true;

    try {
      _cachedAccess = await _storage.read(key: _accessKey);
      _cachedRefresh = await _storage.read(key: _refreshKey);
    } on MissingPluginException {
      // Headless widget tests without platform channels
    } catch (_) {
      // Fail safe without throwing during boot
    }

    // One-time migration from legacy GetStorage
    final legacy = _legacyBox;
    if (legacy != null) {
      final legacyAccess = legacy.read(_legacyAccessKey)?.toString();
      final legacyRefresh = legacy.read(_legacyRefreshKey)?.toString();
      if ((_cachedAccess == null || _cachedAccess!.isEmpty) &&
          legacyAccess != null &&
          legacyAccess.isNotEmpty) {
        await saveAccessToken(legacyAccess);
      }
      if ((_cachedRefresh == null || _cachedRefresh!.isEmpty) &&
          legacyRefresh != null &&
          legacyRefresh.isNotEmpty) {
        await saveRefreshToken(legacyRefresh);
      }
      if (legacyAccess != null) await legacy.remove(_legacyAccessKey);
      if (legacyRefresh != null) await legacy.remove(_legacyRefreshKey);
    }
  }

  String? get accessTokenSync =>
      _cachedAccess ?? _legacyBox?.read(_legacyAccessKey)?.toString();

  Future<String?> getAccessToken() async {
    if (!_hydrated) await hydrate();
    if (_cachedAccess != null && _cachedAccess!.isNotEmpty) return _cachedAccess;
    try {
      _cachedAccess = await _storage.read(key: _accessKey);
    } catch (_) {}
    return _cachedAccess;
  }

  Future<String?> getRefreshToken() async {
    if (!_hydrated) await hydrate();
    if (_cachedRefresh != null && _cachedRefresh!.isNotEmpty) {
      return _cachedRefresh;
    }
    try {
      _cachedRefresh = await _storage.read(key: _refreshKey);
    } catch (_) {}
    return _cachedRefresh;
  }

  Future<void> saveAccessToken(String token) async {
    _cachedAccess = token;
    try {
      await _storage.write(key: _accessKey, value: token);
    } catch (_) {}
    await _legacyBox?.remove(_legacyAccessKey);
  }

  Future<void> saveRefreshToken(String token) async {
    _cachedRefresh = token;
    try {
      await _storage.write(key: _refreshKey, value: token);
    } catch (_) {}
    await _legacyBox?.remove(_legacyRefreshKey);
  }

  Future<void> clearTokens() async {
    _cachedAccess = null;
    _cachedRefresh = null;
    try {
      await _storage.delete(key: _accessKey);
      await _storage.delete(key: _refreshKey);
    } catch (_) {}
    await _legacyBox?.remove(_legacyAccessKey);
    await _legacyBox?.remove(_legacyRefreshKey);
  }
}
