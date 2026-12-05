import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

import '../../../core/localization/app_strings.dart';
import '../../../core/logger/app_logger.dart';
import '../../../core/storage/shared_pref.dart';
import '../../routes/app_routes.dart';
import '../services/auth_service.dart';

class LoginController extends GetxController {
  final AuthService _authService = AuthService();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  late final TextEditingController emailController;
  late final TextEditingController passwordController;

  final RxBool isPasswordVisible = false.obs;
  final RxBool rememberMe = false.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    emailController = TextEditingController();
    passwordController = TextEditingController();
    AppLogger.info('LoginController initialized');
  }

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void toggleRememberMe(bool? value) {
    rememberMe.value = value ?? false;
  }

  Future<void> login() async {
    if (isLoading.value) return;
    if (!(formKey.currentState?.validate() ?? false)) return;

    final String identifier = emailController.text.trim();
    final String password = passwordController.text;

    isLoading.value = true;
    AppLogger.info('Attempting login for: $identifier');
    EasyLoading.show(status: AppStrings.loading.tr);

    try {
      final response = await _authService.login(
        identifier: identifier,
        password: password,
      );

      EasyLoading.dismiss();
      if (response.success) {
        if (response.data is Map<String, dynamic>) {
          await AppSharedPref.saveLoginData(
            response.data as Map<String, dynamic>,
          );
        }
        AppLogger.success('Login succeeded for: $identifier');
        Get.offAllNamed(AppRoutes.home);
      } else {
        AppLogger.error(
          'Login failed (${response.statusCode}): ${response.message}',
        );
        EasyLoading.showError(
          response.message.isNotEmpty
              ? response.message
              : AppStrings.somethingWentWrong.tr,
        );
      }
    } catch (e, stackTrace) {
      AppLogger.error('Unexpected login error', e, stackTrace);
      EasyLoading.dismiss();
      EasyLoading.showError(AppStrings.somethingWentWrong.tr);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signInWithGoogle({String? idToken}) async {
    if (isLoading.value) return;
    if (idToken == null || idToken.trim().isEmpty) {
      AppLogger.info('Google sign-in triggered without ID token');
      EasyLoading.showInfo(AppStrings.googleSignInUnavailable.tr);
      return;
    }

    isLoading.value = true;
    AppLogger.info('Attempting Google sign-in');
    EasyLoading.show(status: AppStrings.loading.tr);

    try {
      final response = await _authService.googleSignIn(idToken: idToken.trim());
      EasyLoading.dismiss();
      if (response.success) {
        if (response.data is Map<String, dynamic>) {
          await AppSharedPref.saveLoginData(
            response.data as Map<String, dynamic>,
          );
        }
        AppLogger.success('Google sign-in succeeded');
        Get.offAllNamed(AppRoutes.home);
      } else {
        AppLogger.error(
          'Google sign-in failed (${response.statusCode}): ${response.message}',
        );
        EasyLoading.showError(
          response.message.isNotEmpty
              ? response.message
              : AppStrings.somethingWentWrong.tr,
        );
      }
    } catch (e, stackTrace) {
      AppLogger.error('Unexpected Google sign-in error', e, stackTrace);
      EasyLoading.dismiss();
      EasyLoading.showError(AppStrings.somethingWentWrong.tr);
    } finally {
      isLoading.value = false;
    }
  }

  void signInWithFacebook() {
    AppLogger.info('Facebook sign-in clicked');
  }

  void signInWithApple() {
    AppLogger.info('Apple sign-in clicked');
  }

  void goToForgotPassword() {
    Get.toNamed(AppRoutes.forgotPassword);
  }

  void goToRegister() {
    Get.toNamed(AppRoutes.register);
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    AppLogger.info('LoginController disposed');
    super.onClose();
  }
}
