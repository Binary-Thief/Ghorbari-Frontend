class ApiEndpoint {
  ApiEndpoint._();

  /// Base URL (/api/v1)
  static const String baseUrl = 'https://api.ghorbari.com/api/v1';

  /// ========================= SYSTEM ENDPOINTS =========================
  static const String health = '$baseUrl/health';

  /// ========================= AUTH ENDPOINTS =========================
  static const String register = '$baseUrl/auth/register';
  static const String signUp = register;
  static const String verifyEmail = '$baseUrl/auth/verify-email';
  static const String resendVerification = '$baseUrl/auth/resend-verification';
  static const String login = '$baseUrl/auth/login';
  static const String googleSignIn = '$baseUrl/auth/google';
  static const String refreshToken = '$baseUrl/auth/refresh';
  static const String logout = '$baseUrl/auth/logout';
  static const String forgotPassword = '$baseUrl/auth/forgot-password';
  static const String resetPassword = '$baseUrl/auth/reset-password';
  static const String sendPhoneOtp = '$baseUrl/auth/phone/send-otp';
  static const String verifyPhoneOtp = '$baseUrl/auth/phone/verify';

  /// ========================= USER ENDPOINTS =========================
  static const String userMe = '$baseUrl/users/me';
  static const String userMePassword = '$baseUrl/users/me/password';
  static const String userMeProperties = '$baseUrl/users/me/properties';
  static const String userMeFavorites = '$baseUrl/users/me/favorites';

  /// ========================= PROPERTY ENDPOINTS =========================
  static const String properties = '$baseUrl/properties';
  static const String featuredProperties = '$baseUrl/properties/featured';
  static String propertyDetail(String id) => '$baseUrl/properties/$id';
  static String toggleFavoriteProperty(String id) =>
      '$baseUrl/properties/$id/favorite';

  /// ========================= NOTIFICATION ENDPOINTS =========================
  static const String notifications = '$baseUrl/notifications';
  static String markNotificationRead(String id) =>
      '$baseUrl/notifications/$id/read';
  static const String markAllNotificationsRead =
      '$baseUrl/notifications/read-all';
}
