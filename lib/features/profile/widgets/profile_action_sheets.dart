import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';

import '../../../core/constants/colors.dart';
import '../../../core/font/font.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/widgets/custom_buttons.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../home/widgets/property_card.dart';
import '../../routes/app_routes.dart';
import '../controllers/profile_controller.dart';

class ProfileActionSheets {
  ProfileActionSheets._();

  static void showEditProfile(ProfileController controller) {
    controller.prepareEditProfile();
    Get.bottomSheet(
      SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 20.h),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.editProfile.tr,
                  style: AppFont.style(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColor.brandNavy,
                  ),
                ),
                SizedBox(height: 16.h),
                Center(
                  child: GestureDetector(
                    onTap: controller.pickProfilePhoto,
                    child: Obx(() {
                      final file = controller.pickedPhoto.value;
                      return CircleAvatar(
                        radius: 36.r,
                        backgroundColor: AppColor.authGreenLight,
                        backgroundImage: file != null ? FileImage(file) : null,
                        child: file == null
                            ? Icon(
                                Icons.camera_alt_outlined,
                                color: AppColor.authGreen,
                                size: 26.sp,
                              )
                            : null,
                      );
                    }),
                  ),
                ),
                SizedBox(height: 16.h),
                CustomTextField(
                  controller: controller.editNameController,
                  hintText: AppStrings.fullName.tr,
                  prefixIcon: const Icon(Icons.person_outline_rounded),
                ),
                SizedBox(height: 12.h),
                CustomTextField(
                  controller: controller.editPhoneController,
                  hintText: AppStrings.phoneNumber.tr,
                  keyboardType: TextInputType.phone,
                  prefixIcon: const Icon(Icons.phone_outlined),
                ),
                SizedBox(height: 20.h),
                CustomButton(
                  text: AppStrings.saveChanges.tr,
                  color: AppColor.authGreen,
                  radius: 25.r,
                  onPressed: controller.saveProfile,
                ),
              ],
            ),
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: AppColor.whiteColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
    );
  }

  static void showChangePassword(ProfileController controller) {
    Get.bottomSheet(
      SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 20.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.changePassword.tr,
                style: AppFont.style(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColor.brandNavy,
                ),
              ),
              SizedBox(height: 16.h),
              CustomTextField(
                controller: controller.currentPasswordController,
                hintText: AppStrings.currentPassword.tr,
                obscureText: true,
                prefixIcon: const Icon(Icons.lock_outline_rounded),
              ),
              SizedBox(height: 12.h),
              CustomTextField(
                controller: controller.newPasswordController,
                hintText: AppStrings.newPassword.tr,
                obscureText: true,
                prefixIcon: const Icon(Icons.lock_reset_rounded),
              ),
              SizedBox(height: 20.h),
              CustomButton(
                text: AppStrings.changePassword.tr,
                color: AppColor.authGreen,
                radius: 25.r,
                onPressed: controller.changePassword,
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: AppColor.whiteColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
    );
  }

  static void showVerifyPhone(ProfileController controller) {
    controller.editPhoneController.text = controller.userPhone.value;
    Get.bottomSheet(
      SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 20.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.verifyPhone.tr,
                style: AppFont.style(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColor.brandNavy,
                ),
              ),
              SizedBox(height: 14.h),
              CustomTextField(
                controller: controller.editPhoneController,
                hintText: AppStrings.contactPhoneHint.tr,
                keyboardType: TextInputType.phone,
                prefixIcon: const Icon(Icons.phone_outlined),
              ),
              SizedBox(height: 10.h),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: controller.sendPhoneVerificationOtp,
                  child: Text(
                    AppStrings.sendOtp.tr,
                    style: AppFont.style(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColor.authGreen,
                    ),
                  ),
                ),
              ),
              CustomTextField(
                controller: controller.phoneOtpController,
                hintText: AppStrings.enterOtpHint.tr,
                keyboardType: TextInputType.number,
                prefixIcon: const Icon(Icons.pin_outlined),
              ),
              SizedBox(height: 18.h),
              CustomButton(
                text: AppStrings.verifyOtp.tr,
                color: AppColor.authGreen,
                radius: 25.r,
                onPressed: controller.verifyPhoneOtp,
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: AppColor.whiteColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
    );
  }

  static void showPropertyListSheet({
    required ProfileController controller,
    required String title,
    required bool isFavorites,
  }) {
    if (isFavorites) {
      controller.fetchSavedProperties();
    } else {
      controller.fetchMyProperties();
    }

    Get.bottomSheet(
      SafeArea(
        child: SizedBox(
          height: Get.height * 0.75,
          child: Padding(
            padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppFont.style(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColor.brandNavy,
                  ),
                ),
                SizedBox(height: 12.h),
                Expanded(
                  child: Obx(() {
                    final bool loading = isFavorites
                        ? controller.isLoadingFavorites.value
                        : controller.isLoadingProperties.value;
                    final items = isFavorites
                        ? controller.savedProperties
                        : controller.myProperties;

                    if (loading) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColor.authGreen,
                        ),
                      );
                    }
                    if (items.isEmpty) {
                      return Center(
                        child: Text(
                          AppStrings.noPropertiesFound.tr,
                          style: AppFont.style(
                            fontSize: 14.sp,
                            color: AppColor.brandSubtitle,
                          ),
                        ),
                      );
                    }

                    return ListView.builder(
                      itemCount: items.length,
                      itemBuilder: (_, index) {
                        final property = items[index];
                        return Column(
                          children: [
                            PropertyCard(
                              property: property,
                              onTap: () {
                                Get.back();
                                Get.toNamed(
                                  AppRoutes.propertyDetail,
                                  arguments: property,
                                );
                              },
                              onFavoriteToggle: () {
                                if (isFavorites) {
                                  controller.removeFavorite(property.id);
                                }
                              },
                            ),
                            if (!isFavorites)
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton.icon(
                                    onPressed: () {
                                      Get.back();
                                      Get.toNamed(
                                        AppRoutes.sell,
                                        arguments: property,
                                      );
                                    },
                                    icon: Icon(
                                      Icons.edit_outlined,
                                      size: 16.sp,
                                      color: AppColor.authGreen,
                                    ),
                                    label: Text(
                                      AppStrings.edit.tr,
                                      style: AppFont.style(
                                        fontSize: 12.sp,
                                        color: AppColor.authGreen,
                                      ),
                                    ),
                                  ),
                                  TextButton.icon(
                                    onPressed: () => controller
                                        .deleteMyProperty(property.id),
                                    icon: Icon(
                                      Icons.delete_outline_rounded,
                                      size: 16.sp,
                                      color: AppColor.error500,
                                    ),
                                    label: Text(
                                      AppStrings.delete.tr,
                                      style: AppFont.style(
                                        fontSize: 12.sp,
                                        color: AppColor.error500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        );
                      },
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: AppColor.whiteColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
    );
  }
}
