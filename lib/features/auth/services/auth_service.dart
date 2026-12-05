import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';

class AuthService {
  final ApiClient _apiClient = ApiClient.instance;

  Future<ApiResponse> checkHealth() {
    return _apiClient.checkHealth();
  }

  Future<ApiResponse> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) {
    return _apiClient.postData(
      endpoint: ApiEndpoint.register,
      withToken: false,
      body: {
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'password': password,
      },
      debugTitle: 'Auth Register',
    );
  }

  Future<ApiResponse> verifyEmail({
    required String email,
    required String otp,
  }) {
    return _apiClient.postData(
      endpoint: ApiEndpoint.verifyEmail,
      withToken: false,
      body: {
        'email': email,
        'code': otp,
      },
      debugTitle: 'Auth Verify Email',
    );
  }

  Future<ApiResponse> resendVerification({required String email}) {
    return _apiClient.postData(
      endpoint: ApiEndpoint.resendVerification,
      withToken: false,
      body: {'email': email},
      debugTitle: 'Auth Resend Verification',
    );
  }

  Future<ApiResponse> login({
    required String identifier,
    required String password,
  }) {
    final bool isEmail = identifier.contains('@');
    return _apiClient.postData(
      endpoint: ApiEndpoint.login,
      withToken: false,
      body: {
        if (isEmail) 'email': identifier else 'phone': identifier,
        'identifier': identifier,
        'password': password,
      },
      debugTitle: 'Auth Login',
    );
  }

  Future<ApiResponse> googleSignIn({required String idToken}) {
    return _apiClient.postData(
      endpoint: ApiEndpoint.googleSignIn,
      withToken: false,
      body: {'idToken': idToken},
      debugTitle: 'Auth Google Sign In',
    );
  }

  Future<ApiResponse> refreshToken({required String refreshToken}) {
    return _apiClient.postData(
      endpoint: ApiEndpoint.refreshToken,
      withToken: false,
      body: {'refreshToken': refreshToken},
      debugTitle: 'Auth Refresh Token',
    );
  }

  Future<ApiResponse> logout({required String refreshToken}) {
    return _apiClient.postData(
      endpoint: ApiEndpoint.logout,
      withToken: false,
      body: {'refreshToken': refreshToken},
      debugTitle: 'Auth Logout',
    );
  }

  Future<ApiResponse> forgotPassword({required String email}) {
    return _apiClient.postData(
      endpoint: ApiEndpoint.forgotPassword,
      withToken: false,
      body: {'email': email},
      debugTitle: 'Auth Forgot Password',
    );
  }

  Future<ApiResponse> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) {
    return _apiClient.postData(
      endpoint: ApiEndpoint.resetPassword,
      withToken: false,
      body: {
        'email': email,
        'code': otp,
        'newPassword': newPassword,
      },
      debugTitle: 'Auth Reset Password',
    );
  }

  Future<ApiResponse> getMe() {
    return _apiClient.getData(
      endpoint: ApiEndpoint.authMe,
      withToken: true,
      debugTitle: 'Auth Get Me',
    );
  }

  Future<ApiResponse> sendPhoneOtp({required String phone}) {
    return _apiClient.postData(
      endpoint: ApiEndpoint.sendPhoneOtp,
      withToken: true,
      body: {'phone': phone},
      debugTitle: 'Auth Send Phone OTP',
    );
  }

  Future<ApiResponse> verifyPhoneOtp({
    required String phone,
    required String otp,
  }) {
    return _apiClient.postData(
      endpoint: ApiEndpoint.verifyPhoneOtp,
      withToken: true,
      body: {
        'code': otp,
      },
      debugTitle: 'Auth Verify Phone OTP',
    );
  }
}
