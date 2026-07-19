// import 'package:get_storage/get_storage.dart';

// class TLocalStorage {
//   static final TLocalStorage _instance = TLocalStorage._internal();

//   factory TLocalStorage() {
//     return _instance;
//   }

//   TLocalStorage._internal();

//   final _storage = GetStorage();

//   // Generic method to save data
//   Future<void> saveData<T>(String key, T value) async {
//     await _storage.write(key, value);
//   }

//   // Generic method to read data
//   T? readData<T>(String key) {
//     return _storage.read<T>(key);
//   }

//   // Generic method to remove data
//   Future<void> removeData(String key) async {
//     await _storage.remove(key);
//   }

//   // Clear all data in storage
//   Future<void> clearAll() async {
//     await _storage.erase();
//   }
// }



import 'package:get_storage/get_storage.dart';

class TLocalStorage {
  // =====================================================
  // Singleton Instance
  // =====================================================
  static final TLocalStorage _instance = TLocalStorage._internal();

  factory TLocalStorage() => _instance;

  TLocalStorage._internal();

  final GetStorage _storage = GetStorage();

  // =====================================================
  // Storage Keys
  // Keep all keys in one place to avoid typos.
  // =====================================================
  static const String authTokenKey = "auth_token";
  static const String isLoggedInKey = "is_logged_in";
  static const String rememberMeKey = "remember_me";

  // =====================================================
  // Generic Methods
  // =====================================================

  Future<void> saveData<T>(String key, T value) async {
    await _storage.write(key, value);
  }

  T? readData<T>(String key) {
    return _storage.read<T>(key);
  }

  Future<void> removeData(String key) async {
    await _storage.remove(key);
  }

  Future<void> clearAll() async {
    await _storage.erase();
  }

  // =====================================================
  // Authentication Helpers
  // =====================================================

  Future<void> saveToken(String token) async {
    await _storage.write(authTokenKey, token);
  }

  String? getToken() {
    return _storage.read<String>(authTokenKey);
  }

  Future<void> removeToken() async {
    await _storage.remove(authTokenKey);
  }

  Future<void> setLoggedIn(bool value) async {
    await _storage.write(isLoggedInKey, value);
  }

  bool isLoggedIn() {
    return _storage.read<bool>(isLoggedInKey) ?? false;
  }
}