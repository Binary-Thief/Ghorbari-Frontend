import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';

import '../../../core/constants/colors.dart';
import '../../../core/font/font.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/widgets/custom_buttons.dart';
import '../controllers/sell_controller.dart';
import '../widgets/sell_basic_info_section.dart';
import '../widgets/sell_contact_section.dart';
import '../widgets/sell_features_section.dart';
import '../widgets/sell_photo_picker.dart';
import '../widgets/sell_purpose_type_section.dart';
import '../widgets/sell_specs_section.dart';

class SellScreen extends StatelessWidget {
  const SellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SellController controller = Get.isRegistered<SellController>()
        ? Get.find<SellController>()
        : Get.put(SellController());

    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: AppBar(
        backgroundColor: AppColor.whiteColor,
        elevation: 0,
        centerTitle: true,
        title: Text(
          AppStrings.listProperty.tr,
          style: AppFont.style(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: AppColor.brandNavy,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Form(
            key: controller.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 8.h),
                SellPhotoPicker(controller: controller),
                SizedBox(height: 20.h),
                SellPurposeTypeSection(controller: controller),
                SizedBox(height: 22.h),
                SellBasicInfoSection(controller: controller),
                SizedBox(height: 22.h),
                SellSpecsSection(controller: controller),
                SizedBox(height: 22.h),
                SellFeaturesSection(controller: controller),
                SizedBox(height: 22.h),
                SellContactSection(controller: controller),
                SizedBox(height: 26.h),
                Obx(
                  () => CustomButton(
                    text: AppStrings.submitListing.tr,
                    height: 52.h,
                    radius: 26.r,
                    color: AppColor.authGreen,
                    textColor: AppColor.whiteColor,
                    prefixIcon: const Icon(Icons.add_circle_outline_rounded),
                    onPressed: controller.isSubmitting.value
                        ? null
                        : controller.submitListing,
                  ),
                ),
                SizedBox(height: 28.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
