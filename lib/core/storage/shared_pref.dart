import 'package:shared_preferences/shared_preferences.dart';

class AppSharedPref {
  AppSharedPref._();

  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  static SharedPreferences get prefs {
    if (_prefs == null) {
      throw Exception('Call AppSharedPref.init() first');
    }
    return _prefs!;
  }

  // keys
  static const String onboardingSeen = 'onboarding_seen';
  static const String isLogin = 'is_login';
  static const String accessToken = 'access_token';
  static const String refreshToken = 'refresh_token';
  static const String refreshTokenExpiresAt = 'refresh_token_expires_at';

  static const String userId = 'user_id';
  static const String fullName = 'full_name';
  static const String userName = 'user_name';
  static const String email = 'email';
  static const String role = 'role';
  static const String userType = 'user_type';
  static const String status = 'status';
  static const String profilePhoto = 'profile_photo';

  static const String isVerified = 'is_verified';
  static const String isPhoneVerified = 'is_phone_verified';
  static const String theme = 'theme';

  // set string
  static Future<bool> setString(String key, String value) {
    return prefs.setString(key, value);
  }

  // get string
  static String getString(String key, {String defaultValue = ''}) {
    return prefs.getString(key) ?? defaultValue;
  }

  // set bool
  static Future<bool> setBool(String key, bool value) {
    return prefs.setBool(key, value);
  }

  // get bool
  static bool getBool(String key, {bool defaultValue = false}) {
    return prefs.getBool(key) ?? defaultValue;
  }

  // remove
  static Future<bool> remove(String key) {
    return prefs.remove(key);
  }

  // save login data
  static Future<void> saveLoginData(Map<String, dynamic> response) async {
    final dynamic result = response['result'];
    final dynamic data = response['data'] is Map
        ? response['data']
        : (result is Map ? result['data'] : null);
    final dynamic user = data is Map
        ? data['user']
        : (response['user'] is Map ? response['user'] : null);
    final dynamic token = data is Map
        ? (data['token'] ?? data['tokens'])
        : (response['tokens'] ?? response['token']);

    // Prefer token from nested `data.token`/`tokens`, `data.accessToken`, `result.accessToken`, or top-level `accessToken`.
    final String access = token is Map
        ? '${token['accessToken'] ?? ''}'.trim()
        : (data is Map && data['accessToken'] != null
              ? '${data['accessToken'] ?? ''}'.trim()
              : (result is Map && result['accessToken'] != null
                    ? '${result['accessToken'] ?? ''}'.trim()
                    : '${response['accessToken'] ?? ''}'.trim()));

    final String refreshVal = token is Map
        ? '${token['refreshToken'] ?? ''}'.trim()
        : (data is Map && data['refreshToken'] != null
              ? '${data['refreshToken'] ?? ''}'.trim()
              : '${response['refreshToken'] ?? ''}'.trim());

    // Prefer user id from nested `data.user`, `user`, `result`, or top-level fallbacks.
    final String uid = user is Map
        ? '${user['id'] ?? user['_id'] ?? ''}'.trim()
        : (result is Map &&
                  (result['firebase_uid'] != null ||
                      result['id'] != null ||
                      result['userId'] != null)
              ? '${result['firebase_uid'] ?? result['id'] ?? result['userId'] ?? ''}'
                    .trim()
              : '${response['firebase_uid'] ?? response['id'] ?? response['userId'] ?? ''}'
                    .trim());

    if (access.isEmpty) return;

    await setString(accessToken, access);
    if (refreshVal.isNotEmpty) {
      await setString(refreshToken, refreshVal);
    }
    await setString(
      refreshTokenExpiresAt,
      token is Map ? '${token['refreshTokenExpiresAt'] ?? ''}' : '',
    );

    if (uid.isNotEmpty) {
      await setString(userId, uid);
    }
    await setString(
      fullName,
      user is Map
          ? '${user['fullName'] ?? ''}'
          : '${response['fullName'] ?? ''}',
    );
    await setString(
      userName,
      user is Map ? '${user['name'] ?? ''}' : '${response['fullName'] ?? ''}',
    );
    await setString(
      email,
      user is Map ? '${user['email'] ?? ''}' : '${response['email'] ?? ''}',
    );
    await setString(role, user is Map ? '${user['role'] ?? ''}' : '');
    await setString(userType, user is Map ? '${user['userType'] ?? ''}' : '');
    await setString(status, user is Map ? '${user['status'] ?? ''}' : '');
    await setString(
      profilePhoto,
      user is Map
          ? '${user['profilePhoto'] ?? ''}'
          : '${response['photoUrl'] ?? ''}',
    );

    await setBool(isVerified, user is Map ? user['isVerified'] == true : true);
    await setBool(
      isPhoneVerified,
      user is Map ? user['isPhoneVerified'] == true : false,
    );
    await setBool(onboardingSeen, true);
    await setBool(isLogin, true);
  }

  // easy access
  static bool get hasSeenOnboarding => getBool(onboardingSeen);

  static Future<bool> markOnboardingSeen() => setBool(onboardingSeen, true);

  static bool get loggedIn => getBool(isLogin);

  static String get token => getString(accessToken);

  static bool get hasValidSession => loggedIn && token.trim().isNotEmpty;

  static String get bearerToken {
    if (token.isEmpty) return '';
    return 'Bearer $token';
  }

  static String get refresh => getString(refreshToken);

  static String get id => getString(userId);

  static String get name => getString(fullName);

  static String get handle => getString(userName);

  static String get photo => getString(profilePhoto);

  static String get mail => getString(email);

  static String get appTheme => getString(theme, defaultValue: 'SYSTEM');

  static Future<void> updateTokens({
    required String access,
    String? refresh,
  }) async {
    if (access.trim().isNotEmpty) {
      await setString(accessToken, access.trim());
    }
    if (refresh != null && refresh.trim().isNotEmpty) {
      await setString(refreshToken, refresh.trim());
    }
  }

  // logout
  static Future<void> logout() async {
    await remove(accessToken);
    await remove(refreshToken);
    await remove(refreshTokenExpiresAt);

    await remove(userId);
    await remove(fullName);
    await remove(userName);
    await remove(email);
    await remove(role);
    await remove(userType);
    await remove(status);
    await remove(profilePhoto);

    await remove(isVerified);
    await remove(isPhoneVerified);

    await setBool(isLogin, false);
  }

  // clear all
  static Future<bool> clearAll() {
    return prefs.clear();
  }
}
