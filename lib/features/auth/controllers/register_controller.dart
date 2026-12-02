import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

import '../../../core/localization/app_strings.dart';
import '../../../core/logger/app_logger.dart';
import '../../routes/app_routes.dart';
import '../services/auth_service.dart';

class RegisterController extends GetxController {
  final AuthService _authService = AuthService();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  late final TextEditingController nameController;
  late final TextEditingController emailController;
  late final TextEditingController phoneController;
  late final TextEditingController passwordController;
  late final TextEditingController confirmPasswordController;

  final RxBool isPasswordVisible = false.obs;
  final RxBool isConfirmPasswordVisible = false.obs;
  final RxBool agreeToTerms = false.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    nameController = TextEditingController();
    emailController = TextEditingController();
    phoneController = TextEditingController();
    passwordController = TextEditingController();
    confirmPasswordController = TextEditingController();
    AppLogger.info('RegisterController initialized');
  }

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void toggleConfirmPasswordVisibility() {
    isConfirmPasswordVisible.value = !isConfirmPasswordVisible.value;
  }

  void toggleAgreeToTerms(bool? value) {
    agreeToTerms.value = value ?? false;
  }

  Future<void> register() async {
    if (isLoading.value) return;

    if (!agreeToTerms.value) {
      EasyLoading.showInfo(AppStrings.termsRequiredMsg.tr);
      return;
    }

    if (!(formKey.currentState?.validate() ?? false)) return;

    isLoading.value = true;
    final String email = emailController.text.trim();
    AppLogger.info('Registering user: $email');
    EasyLoading.show(status: AppStrings.loading.tr);

    try {
      final response = await _authService.register(
        fullName: nameController.text.trim(),
        email: email,
        phone: phoneController.text.trim(),
        password: passwordController.text,
      );

      EasyLoading.dismiss();
      if (response.success) {
        AppLogger.success('Registration succeeded for: $email');
        EasyLoading.showSuccess(AppStrings.otpSentSuccess.tr);
        Get.toNamed(
          AppRoutes.verifyEmail,
          arguments: {'email': email},
        );
      } else {
        AppLogger.error(
          'Registration failed (${response.statusCode}): ${response.message}',
        );
        EasyLoading.showError(
          response.message.isNotEmpty
              ? response.message
              : AppStrings.somethingWentWrong.tr,
        );
      }
    } catch (e, stackTrace) {
      AppLogger.error('Unexpected registration error', e, stackTrace);
      EasyLoading.dismiss();
      EasyLoading.showError(AppStrings.somethingWentWrong.tr);
    } finally {
      isLoading.value = false;
    }
  }

  void goToSignIn() {
    Get.back();
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    AppLogger.info('RegisterController disposed');
    super.onClose();
  }
}
