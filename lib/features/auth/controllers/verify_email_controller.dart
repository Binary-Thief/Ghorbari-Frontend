import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

import '../../../core/localization/app_strings.dart';
import '../../../core/logger/app_logger.dart';
import '../../../core/storage/shared_pref.dart';
import '../../routes/app_routes.dart';
import '../services/auth_service.dart';

class VerifyEmailController extends GetxController {
  final AuthService _authService = AuthService();

  late final String email;
  late final TextEditingController otpController;

  final RxInt secondsRemaining = 60.obs;
  final RxBool canResend = false.obs;
  final RxBool isLoading = false.obs;
  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    otpController = TextEditingController();
    final args = Get.arguments;
    if (args is Map && args.containsKey('email')) {
      email = args['email'] as String;
    } else {
      email = AppSharedPref.mail;
    }
    startCountdown();
    AppLogger.info('VerifyEmailController initialized for $email');
  }

  void startCountdown({int seconds = 60}) {
    canResend.value = false;
    secondsRemaining.value = seconds;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (secondsRemaining.value > 0) {
        secondsRemaining.value--;
      } else {
        canResend.value = true;
        timer.cancel();
      }
    });
  }

  Future<void> resendEmail() async {
    if (!canResend.value || isLoading.value) return;

    isLoading.value = true;
    AppLogger.info('Resending verification OTP to $email');
    EasyLoading.show(status: AppStrings.loading.tr);

    try {
      final response = await _authService.resendVerification(email: email);
      EasyLoading.dismiss();
      if (response.success) {
        AppLogger.success('Verification OTP resent to $email');
        EasyLoading.showSuccess(AppStrings.otpSentSuccess.tr);
        startCountdown();
      } else {
        AppLogger.error(
          'Resend verification failed (${response.statusCode}): ${response.message}',
        );
        EasyLoading.showError(
          response.message.isNotEmpty
              ? response.message
              : AppStrings.somethingWentWrong.tr,
        );
      }
    } catch (e, stackTrace) {
      AppLogger.error('Unexpected resend verification error', e, stackTrace);
      EasyLoading.dismiss();
      EasyLoading.showError(AppStrings.somethingWentWrong.tr);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> onVerified() async {
    if (isLoading.value) return;
    final String otp = otpController.text.trim();
    if (otp.length < 4) {
      EasyLoading.showInfo(AppStrings.enterOtpHint.tr);
      return;
    }

    isLoading.value = true;
    AppLogger.info('Verifying email OTP for $email');
    EasyLoading.show(status: AppStrings.loading.tr);

    try {
      final response = await _authService.verifyEmail(email: email, otp: otp);
      EasyLoading.dismiss();
      if (response.success) {
        if (response.data is Map<String, dynamic>) {
          await AppSharedPref.saveLoginData(
            response.data as Map<String, dynamic>,
          );
        }
        AppLogger.success('Email verified successfully');
        Get.offNamed(AppRoutes.allSet);
      } else {
        AppLogger.error(
          'Verify email failed (${response.statusCode}): ${response.message}',
        );
        EasyLoading.showError(
          response.message.isNotEmpty
              ? response.message
              : AppStrings.somethingWentWrong.tr,
        );
      }
    } catch (e, stackTrace) {
      AppLogger.error('Unexpected verify email error', e, stackTrace);
      EasyLoading.dismiss();
      EasyLoading.showError(AppStrings.somethingWentWrong.tr);
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    _timer?.cancel();
    otpController.dispose();
    AppLogger.info('VerifyEmailController disposed');
    super.onClose();
  }
}
