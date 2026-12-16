class ApiConstants {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:5000/api/',
  );

  // Authentication paths (v1 Phone OTP + Legacy Refresh/Logout)
  static const String sendOtp = "v1/auth/send-otp";
  static const String verifyOtp = "v1/auth/verify-otp";
  static const String refreshToken = "v1/auth/refresh-token";
  static const String refresh = "auth/refresh";
  static const String logout = "auth/logout";
  static const String logoutAll = "auth/logout-all";
  // Legacy paths retained only for backend compatibility if needed
  static const String register = "auth/register";
  static const String login = "auth/login";
  static const String verifyEmail = "auth/verify-email";
  static const String verificationStatus = "auth/verification-status";
  static const String resendVerification = "auth/resend-verification";
  static const String forgotPassword = "auth/forgot-password";
  static const String resetPassword = "auth/reset-password";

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
  static const String homePromoConfig = "home/promo-config";
  static const String categories = "categories";
  static const String products = "products";
  static String productById(String id) => "products/$id";
  static const String brands = "brands";
  static const String coupons = "coupons";
  static const String orders = "orders";
  static String orderById(String id) => "orders/$id";
}
