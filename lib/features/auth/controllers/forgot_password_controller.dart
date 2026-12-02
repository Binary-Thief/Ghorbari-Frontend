import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

import '../../../core/localization/app_strings.dart';
import '../../../core/logger/app_logger.dart';
import '../../routes/app_routes.dart';
import '../services/auth_service.dart';

class ForgotPasswordController extends GetxController {
  final AuthService _authService = AuthService();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  late final TextEditingController emailController;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    emailController = TextEditingController();
    AppLogger.info('ForgotPasswordController initialized');
  }

  Future<void> sendResetLink() async {
    if (isLoading.value) return;
    if (!(formKey.currentState?.validate() ?? false)) return;

    isLoading.value = true;
    final String email = emailController.text.trim();
    AppLogger.info('Sending password reset OTP to: $email');
    EasyLoading.show(status: AppStrings.loading.tr);

    try {
      final response = await _authService.forgotPassword(email: email);
      EasyLoading.dismiss();
      if (response.success) {
        AppLogger.success('Password reset OTP sent to: $email');
        EasyLoading.showSuccess(AppStrings.otpSentSuccess.tr);
        Get.toNamed(
          AppRoutes.resetPassword,
          arguments: {'email': email},
        );
      } else {
        AppLogger.error(
          'Forgot password failed (${response.statusCode}): ${response.message}',
        );
        EasyLoading.showError(
          response.message.isNotEmpty
              ? response.message
              : AppStrings.somethingWentWrong.tr,
        );
      }
    } catch (e, stackTrace) {
      AppLogger.error('Unexpected forgot password error', e, stackTrace);
      EasyLoading.dismiss();
      EasyLoading.showError(AppStrings.somethingWentWrong.tr);
    } finally {
      isLoading.value = false;
    }
  }

  void backToSignIn() {
    Get.back();
  }

  @override
  void onClose() {
    emailController.dispose();
    AppLogger.info('ForgotPasswordController disposed');
    super.onClose();
  }
}
