import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/localization/app_strings.dart';
import '../../../core/logger/app_logger.dart';
import '../../../core/storage/shared_pref.dart';
import '../../auth/services/auth_service.dart';
import '../../home/models/property_model.dart';
import '../../routes/app_routes.dart';
import '../services/user_service.dart';

class ProfileController extends GetxController {
  final UserService _userService = UserService();
  final AuthService _authService = AuthService();
  final ImagePicker _imagePicker = ImagePicker();

  final RxString userName = ''.obs;
  final RxString userEmail = ''.obs;
  final RxString userPhone = ''.obs;
  final RxString profilePhoto = ''.obs;
  final RxBool isPhoneVerified = false.obs;
  final RxBool isBengali = false.obs;
  final RxBool isLoadingProfile = false.obs;

  final RxList<PropertyModel> myProperties = <PropertyModel>[].obs;
  final RxList<PropertyModel> savedProperties = <PropertyModel>[].obs;
  final RxBool isLoadingProperties = false.obs;
  final RxBool isLoadingFavorites = false.obs;

  late final TextEditingController editNameController;
  late final TextEditingController editPhoneController;
  late final TextEditingController currentPasswordController;
  late final TextEditingController newPasswordController;
  late final TextEditingController phoneOtpController;
  final Rxn<File> pickedPhoto = Rxn<File>();

  @override
  void onInit() {
    super.onInit();
    editNameController = TextEditingController();
    editPhoneController = TextEditingController();
    currentPasswordController = TextEditingController();
    newPasswordController = TextEditingController();
    phoneOtpController = TextEditingController();

    isBengali.value = Get.locale?.languageCode == 'bn';
    _loadCachedProfile();
    AppLogger.info('ProfileController initialized');
    fetchProfile();
  }

  void _loadCachedProfile() {
    userName.value =
        AppSharedPref.name.isNotEmpty ? AppSharedPref.name : 'Rafat';
    userEmail.value = AppSharedPref.mail.isNotEmpty
        ? AppSharedPref.mail
        : 'rafat@example.com';
    profilePhoto.value = AppSharedPref.photo;
    isPhoneVerified.value = AppSharedPref.getBool(AppSharedPref.isPhoneVerified);
  }

  Future<void> fetchProfile() async {
    if (!AppSharedPref.hasValidSession) return;
    isLoadingProfile.value = true;
    AppLogger.info('Fetching current user profile');

    try {
      final response = await _userService.getProfile();
      if (response.success && response.data is Map<String, dynamic>) {
        final dynamic inner = response.data['data'] ??
            response.data['user'] ??
            response.data;
        if (inner is Map<String, dynamic>) {
          _applyProfileMap(inner);
          AppLogger.success('User profile loaded');
        }
      }
    } catch (e, stackTrace) {
      AppLogger.error('Error fetching profile', e, stackTrace);
    } finally {
      isLoadingProfile.value = false;
    }
  }

  void _applyProfileMap(Map<String, dynamic> map) {
    final String name = (map['fullName'] ?? map['name'] ?? '').toString().trim();
    final String email = (map['email'] ?? '').toString().trim();
    final String phone = (map['phone'] ?? '').toString().trim();
    final String photo =
        (map['profilePhoto'] ?? map['photo'] ?? map['photoUrl'] ?? '')
            .toString()
            .trim();
    final String lang = (map['language'] ?? '').toString().toLowerCase();

    if (name.isNotEmpty) {
      userName.value = name;
      AppSharedPref.setString(AppSharedPref.fullName, name);
    }
    if (email.isNotEmpty) {
      userEmail.value = email;
      AppSharedPref.setString(AppSharedPref.email, email);
    }
    if (phone.isNotEmpty) {
      userPhone.value = phone;
    }
    if (photo.isNotEmpty) {
      profilePhoto.value = photo;
      AppSharedPref.setString(AppSharedPref.profilePhoto, photo);
    }
    if (map['isPhoneVerified'] is bool) {
      isPhoneVerified.value = map['isPhoneVerified'] as bool;
      AppSharedPref.setBool(
        AppSharedPref.isPhoneVerified,
        isPhoneVerified.value,
      );
    }
    if (lang == 'bn') {
      isBengali.value = true;
      Get.updateLocale(const Locale('bn', 'BD'));
    } else if (lang == 'en') {
      isBengali.value = false;
      Get.updateLocale(const Locale('en', 'US'));
    }
  }

  void prepareEditProfile() {
    editNameController.text = userName.value;
    editPhoneController.text = userPhone.value;
    pickedPhoto.value = null;
  }

  Future<void> pickProfilePhoto() async {
    try {
      final XFile? file = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (file != null) {
        pickedPhoto.value = File(file.path);
      }
    } catch (e, stackTrace) {
      AppLogger.error('Profile photo picker error', e, stackTrace);
    }
  }

  Future<void> saveProfile() async {
    AppLogger.info('Updating user profile');
    EasyLoading.show(status: AppStrings.loading.tr);

    try {
      final response = await _userService.updateProfile(
        fullName: editNameController.text.trim(),
        phone: editPhoneController.text.trim(),
        language: isBengali.value ? 'bn' : 'en',
        photo: pickedPhoto.value,
      );
      EasyLoading.dismiss();
      if (response.success) {
        if (response.data is Map<String, dynamic>) {
          final dynamic inner = response.data['data'] ??
              response.data['user'] ??
              response.data;
          if (inner is Map<String, dynamic>) {
            _applyProfileMap(inner);
          }
        }
        AppLogger.success('User profile updated');
        EasyLoading.showSuccess(AppStrings.profileUpdatedSuccess.tr);
        Get.back();
      } else {
        EasyLoading.showError(
          response.message.isNotEmpty
              ? response.message
              : AppStrings.somethingWentWrong.tr,
        );
      }
    } catch (e, stackTrace) {
      AppLogger.error('Error updating profile', e, stackTrace);
      EasyLoading.dismiss();
      EasyLoading.showError(AppStrings.somethingWentWrong.tr);
    }
  }

  Future<void> changePassword() async {
    final String current = currentPasswordController.text;
    final String next = newPasswordController.text;
    if (current.isEmpty || next.length < 8) {
      EasyLoading.showInfo(AppStrings.passwordRequirementsMsg.tr);
      return;
    }

    AppLogger.info('Changing user password');
    EasyLoading.show(status: AppStrings.loading.tr);

    try {
      final response = await _userService.changePassword(
        currentPassword: current,
        newPassword: next,
      );
      EasyLoading.dismiss();
      if (response.success) {
        currentPasswordController.clear();
        newPasswordController.clear();
        AppLogger.success('Password changed successfully');
        EasyLoading.showSuccess(AppStrings.passwordChangedSuccess.tr);
        Get.back();
      } else {
        EasyLoading.showError(
          response.message.isNotEmpty
              ? response.message
              : AppStrings.somethingWentWrong.tr,
        );
      }
    } catch (e, stackTrace) {
      AppLogger.error('Error changing password', e, stackTrace);
      EasyLoading.dismiss();
      EasyLoading.showError(AppStrings.somethingWentWrong.tr);
    }
  }

  Future<void> sendPhoneVerificationOtp() async {
    final String phone = editPhoneController.text.trim().isNotEmpty
        ? editPhoneController.text.trim()
        : userPhone.value.trim();
    if (phone.isEmpty) {
      EasyLoading.showInfo(AppStrings.enterContactPhone.tr);
      return;
    }

    AppLogger.info('Sending phone OTP to $phone');
    EasyLoading.show(status: AppStrings.loading.tr);

    try {
      final response = await _authService.sendPhoneOtp(phone: phone);
      EasyLoading.dismiss();
      if (response.success) {
        AppLogger.success('Phone OTP sent');
        EasyLoading.showSuccess(AppStrings.otpSentSuccess.tr);
      } else {
        EasyLoading.showError(
          response.message.isNotEmpty
              ? response.message
              : AppStrings.somethingWentWrong.tr,
        );
      }
    } catch (e, stackTrace) {
      AppLogger.error('Error sending phone OTP', e, stackTrace);
      EasyLoading.dismiss();
      EasyLoading.showError(AppStrings.somethingWentWrong.tr);
    }
  }

  Future<void> verifyPhoneOtp() async {
    final String phone = editPhoneController.text.trim().isNotEmpty
        ? editPhoneController.text.trim()
        : userPhone.value.trim();
    final String otp = phoneOtpController.text.trim();
    if (phone.isEmpty || otp.length < 4) {
      EasyLoading.showInfo(AppStrings.enterOtpHint.tr);
      return;
    }

    AppLogger.info('Verifying phone OTP');
    EasyLoading.show(status: AppStrings.loading.tr);

    try {
      final response = await _authService.verifyPhoneOtp(
        phone: phone,
        otp: otp,
      );
      EasyLoading.dismiss();
      if (response.success) {
        isPhoneVerified.value = true;
        userPhone.value = phone;
        await AppSharedPref.setBool(AppSharedPref.isPhoneVerified, true);
        phoneOtpController.clear();
        AppLogger.success('Phone verified successfully');
        EasyLoading.showSuccess(AppStrings.phoneVerifiedSuccess.tr);
        Get.back();
      } else {
        EasyLoading.showError(
          response.message.isNotEmpty
              ? response.message
              : AppStrings.somethingWentWrong.tr,
        );
      }
    } catch (e, stackTrace) {
      AppLogger.error('Error verifying phone OTP', e, stackTrace);
      EasyLoading.dismiss();
      EasyLoading.showError(AppStrings.somethingWentWrong.tr);
    }
  }

  Future<void> fetchMyProperties() async {
    isLoadingProperties.value = true;
    try {
      final items = await _userService.getMyProperties();
      myProperties.assignAll(items);
    } catch (e, stackTrace) {
      AppLogger.error('Error fetching my properties', e, stackTrace);
    } finally {
      isLoadingProperties.value = false;
    }
  }

  Future<void> fetchSavedProperties() async {
    isLoadingFavorites.value = true;
    try {
      final items = await _userService.getMyFavorites();
      savedProperties.assignAll(items);
    } catch (e, stackTrace) {
      AppLogger.error('Error fetching saved properties', e, stackTrace);
    } finally {
      isLoadingFavorites.value = false;
    }
  }

  Future<void> deleteMyProperty(String id) async {
    EasyLoading.show(status: AppStrings.loading.tr);
    try {
      final response = await _userService.deleteProperty(id);
      EasyLoading.dismiss();
      if (response.success) {
        myProperties.removeWhere((p) => p.id == id);
        EasyLoading.showSuccess(AppStrings.propertyDeletedSuccess.tr);
      } else {
        EasyLoading.showError(
          response.message.isNotEmpty
              ? response.message
              : AppStrings.somethingWentWrong.tr,
        );
      }
    } catch (e, stackTrace) {
      AppLogger.error('Error deleting my property', e, stackTrace);
      EasyLoading.dismiss();
      EasyLoading.showError(AppStrings.somethingWentWrong.tr);
    }
  }

  Future<void> removeFavorite(String id) async {
    final response = await _userService.toggleFavorite(id);
    if (response.success) {
      savedProperties.removeWhere((p) => p.id == id);
    }
  }

  Future<void> toggleLanguage() async {
    if (isBengali.value) {
      Get.updateLocale(const Locale('en', 'US'));
      isBengali.value = false;
      AppLogger.info('Locale switched to en_US');
    } else {
      Get.updateLocale(const Locale('bn', 'BD'));
      isBengali.value = true;
      AppLogger.info('Locale switched to bn_BD');
    }

    if (AppSharedPref.hasValidSession) {
      await _userService.updateProfile(
        language: isBengali.value ? 'bn' : 'en',
      );
    }
  }

  Future<void> logout() async {
    AppLogger.info('Logging out user');
    EasyLoading.show(status: AppStrings.loading.tr);

    try {
      final String refresh = AppSharedPref.refresh;
      if (refresh.isNotEmpty) {
        await _authService.logout(refreshToken: refresh);
      }
    } catch (e) {
      AppLogger.debug('Server logout skipped: $e');
    } finally {
      await AppSharedPref.logout();
      EasyLoading.dismiss();
      AppLogger.success('User logged out');
      Get.offAllNamed(AppRoutes.login);
    }
  }

  @override
  void onClose() {
    editNameController.dispose();
    editPhoneController.dispose();
    currentPasswordController.dispose();
    newPasswordController.dispose();
    phoneOtpController.dispose();
    super.onClose();
  }
}
