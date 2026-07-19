class ApiConstants {
  static const String baseUrl = "http://localhost:5000/api/";


  // Authentication paths
  static const String register = "auth/register";  // checked
  static const String login = "auth/login";  // checked
  //static const String profile = "auth/profile";
  static const String verifyEmail = "auth/verify-email"; // checked
  static const String verificationStatus = "auth/verification-status";  // checked
  static const String resendVerification = "auth/resend-verification";// checked
  static const String forgotPassword = "auth/forgot-password";
  static const String resetPassword = "auth/reset-password"; // append token dynamically

  // User paths
  static const String userProfile = "users/profile";  // checked
  static const String userProfileImage = "users/profile/image";  // checked

  // Address paths
   // Address
  static const String address = "users/address";

  static String updateAddress(String id) => "users/address/$id";

  static String deleteAddress(String id) => "users/address/$id";

  static String selectAddress(String id) => "users/address/$id/select";

  
  //Banners, Categories, Products, Coupons, Orders paths
  static const String banners = "banners";
  static const String categories = "categories";
  static const String products = "products";
  static const String coupons = "coupons";
  static const String orders = "orders";
}