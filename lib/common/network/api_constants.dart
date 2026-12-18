import 'package:cartify/core/config/app_env.dart';

class ApiConstants {
  static String get baseUrl => AppEnv.baseUrl;

  // App Config & Storefront v1 paths
  static const String appConfig = "v1/config";
  static const String homeFeed = "v1/home/feed";
  static const String homePromoConfig = "v1/home/promo-config";
  static const String searchCatalog = "v1/search";
  static const String searchSuggestions = "v1/search/suggestions";
  static const String locationServiceability = "v1/locations/serviceability";

  // Authentication paths (v1 Phone OTP + Refresh/Logout)
  static const String sendOtp = "v1/auth/send-otp";
  static const String verifyOtp = "v1/auth/verify-otp";
  static const String refreshToken = "v1/auth/refresh-token";
  static const String refresh = "auth/refresh";
  static const String logout = "auth/logout";
  static const String logoutAll = "auth/logout-all";
  // Legacy auth endpoints kept only for backend compatibility
  static const String register = "auth/register";
  static const String login = "auth/login";
  static const String forgotPassword = "auth/forgot-password";

  // User paths
  static const String userProfile = "users/profile";
  static const String userProfileImage = "users/profile/image";

  // Address paths
  static const String address = "users/address";
  static String updateAddress(String id) => "users/address/$id";
  static String deleteAddress(String id) => "users/address/$id";
  static String selectAddress(String id) => "users/address/$id/select";

  // Catalog, Cart & Order paths
  static const String banners = "banners";
  static const String categories = "categories";
  static String categorySubCategories(String id) => "v1/categories/$id/subcategories";
  static String categoryProducts(String id) => "v1/categories/$id/products";
  static String categoryFilters(String id) => "v1/categories/$id/filters";
  static const String products = "products";
  static String productById(String id) => "products/$id";
  static String productDetails(String id) => "v1/products/$id";
  static String productRecommendations(String id) =>
      "v1/products/$id/recommendations";
  static String productReviews(String id) => "v1/products/$id/reviews";
  static String productNotifyMe(String id) => "v1/products/$id/notify-me";
  static String reviewHelpful(String reviewId) =>
      "v1/reviews/$reviewId/helpful";
  static const String wishlistToggle = "v1/wishlist/toggle";
  static const String wishlistCollections = "v1/wishlist/collections";
  static String wishlistCollectionById(String id) =>
      "v1/wishlist/collections/$id";
  static const String wishlistItems = "v1/wishlist/items";
  static const String wishlistItemsMove = "v1/wishlist/items/move";
  static const String wishlistBulkAddToCart = "v1/wishlist/bulk-add-to-cart";
  static const String wishlistSuggestions = "v1/wishlist/suggestions";
  static const String brands = "brands";
  static String brandStorefront(String id) => "v1/brands/$id/storefront";
  static String brandProducts(String id) => "v1/brands/$id/products";
  static String brandFollowToggle(String id) => "v1/brands/$id/follow";
  static const String cartSync = "v1/cart/sync";
  static const String coupons = "coupons";
  static const String orders = "orders";
  static String orderById(String id) => "orders/$id";
}
