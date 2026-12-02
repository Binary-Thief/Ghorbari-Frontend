import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

import '../../../core/localization/app_strings.dart';
import '../../../core/logger/app_logger.dart';
import '../../../core/storage/shared_pref.dart';
import '../../routes/app_routes.dart';
import '../services/auth_service.dart';

class ResetPasswordController extends GetxController {
  final AuthService _authService = AuthService();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  late final String email;
  late final TextEditingController otpController;
  late final TextEditingController newPasswordController;
  late final TextEditingController confirmPasswordController;

  final RxBool isNewPasswordVisible = false.obs;
  final RxBool isConfirmPasswordVisible = false.obs;
  final RxBool hasMin8Chars = false.obs;
  final RxBool hasNumber = false.obs;
  final RxBool hasLetter = false.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    email = (args is Map && args['email'] != null)
        ? args['email'].toString().trim()
        : '';
    otpController = TextEditingController();
    newPasswordController = TextEditingController();
    confirmPasswordController = TextEditingController();
    newPasswordController.addListener(_validatePasswordRules);
    AppLogger.info('ResetPasswordController initialized');
  }

  void _validatePasswordRules() {
    final text = newPasswordController.text;
    hasMin8Chars.value = text.length >= 8;
    hasNumber.value = RegExp(r'[0-9]').hasMatch(text);
    hasLetter.value = RegExp(r'[a-zA-Z]').hasMatch(text);
  }

  void toggleNewPasswordVisibility() {
    isNewPasswordVisible.value = !isNewPasswordVisible.value;
  }

  void toggleConfirmPasswordVisibility() {
    isConfirmPasswordVisible.value = !isConfirmPasswordVisible.value;
  }

  Future<void> resetPassword() async {
    if (isLoading.value) return;
    if (!(formKey.currentState?.validate() ?? false)) return;

    if (!hasMin8Chars.value || !hasNumber.value || !hasLetter.value) {
      EasyLoading.showInfo(AppStrings.passwordRequirementsMsg.tr);
      return;
    }

    isLoading.value = true;
    AppLogger.info('Resetting password for: $email');
    EasyLoading.show(status: AppStrings.loading.tr);

    try {
      final response = await _authService.resetPassword(
        email: email,
        otp: otpController.text.trim(),
        newPassword: newPasswordController.text,
      );

      EasyLoading.dismiss();
      if (response.success) {
        await AppSharedPref.logout();
        AppLogger.success('Password successfully reset');
        Get.offNamed(AppRoutes.allSet);
      } else {
        AppLogger.error(
          'Reset password failed (${response.statusCode}): ${response.message}',
        );
        EasyLoading.showError(
          response.message.isNotEmpty
              ? response.message
              : AppStrings.somethingWentWrong.tr,
        );
      }
    } catch (e, stackTrace) {
      AppLogger.error('Unexpected reset password error', e, stackTrace);
      EasyLoading.dismiss();
      EasyLoading.showError(AppStrings.somethingWentWrong.tr);
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    newPasswordController.removeListener(_validatePasswordRules);
    otpController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    AppLogger.info('ResetPasswordController disposed');
    super.onClose();
  }
}
