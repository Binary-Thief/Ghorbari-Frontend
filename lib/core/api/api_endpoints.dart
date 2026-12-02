class ApiEndpoint {
  ApiEndpoint._();

  /// Base URL
  static const String baseUrl = 'https://api.raiztuapp.com';

  /// ========================= YOUR EXISTING AUTH ENDPOINTS =========================
  static const String signUp = '$baseUrl/auth/register';
  static const String login = '$baseUrl/auth/login';
  static const String googleSignIn = '$baseUrl/auth/google';
  static const String refreshToken = '$baseUrl/auth/refresh';

  /// ========================= PROPERTY ENDPOINTS =========================
  static const String properties = '$baseUrl/properties';
  static String propertyDetail(String id) => '$baseUrl/properties/$id';
  static String toggleFavoriteProperty(String id) =>
      '$baseUrl/properties/$id/favorite';
}
