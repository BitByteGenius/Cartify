import 'package:hive_flutter/hive_flutter.dart';

class THiveStorage {
  static Box? _box(String name) =>
      Hive.isBoxOpen(name) ? Hive.box(name) : null;

  // --- Cart Caching ---
  static List<Map<String, dynamic>> getCart() {
    final List<dynamic>? rawCart = _box('cart_box')?.get('cart');
    if (rawCart == null) return [];
    return rawCart
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }

  static Future<void> saveCart(List<Map<String, dynamic>> cartJson) async {
    await _box('cart_box')?.put('cart', cartJson);
  }

  static Future<void> clearCart() async {
    await _box('cart_box')?.delete('cart');
  }

  // --- Wishlist Caching ---
  static List<String> getWishlist() {
    final List<dynamic>? rawWishlist = _box('wishlist_box')?.get('wishlist');
    if (rawWishlist == null) return [];
    return List<String>.from(rawWishlist);
  }

  static Future<void> saveWishlist(List<String> productIds) async {
    await _box('wishlist_box')?.put('wishlist', productIds);
  }

  // --- User Profile Caching ---
  static Map<String, dynamic>? getUserProfile() {
    final rawUser = _box('user_profile_box')?.get('user');
    if (rawUser == null) return null;
    return Map<String, dynamic>.from(rawUser as Map);
  }

  static Future<void> saveUserProfile(Map<String, dynamic> userJson) async {
    await _box('user_profile_box')?.put('user', userJson);
  }

  static Future<void> clearUserProfile() async {
    await _box('user_profile_box')?.delete('user');
  }

  // --- Products Caching (Last Loaded) ---
  static List<Map<String, dynamic>> getCachedProducts() {
    final List<dynamic>? rawProducts =
        _box('products_cache_box')?.get('products');
    if (rawProducts == null) return [];
    return rawProducts
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }

  static Future<void> saveCachedProducts(
    List<Map<String, dynamic>> productsJson,
  ) async {
    await _box('products_cache_box')?.put('products', productsJson);
  }

  // --- Orders Caching ---
  static List<Map<String, dynamic>> getOrders() {
    final List<dynamic>? rawOrders = _box('products_cache_box')?.get('orders');
    if (rawOrders == null) return [];
    return rawOrders
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }

  static Future<void> saveOrders(List<Map<String, dynamic>> ordersJson) async {
    await _box('products_cache_box')?.put('orders', ordersJson);
  }
}
