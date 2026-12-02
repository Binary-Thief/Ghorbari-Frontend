import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';

import '../../../core/constants/colors.dart';
import '../../../core/font/font.dart';
import '../../../core/localization/app_strings.dart';
import '../controllers/all_properties_controller.dart';

class AllPropertiesHeader extends StatelessWidget {
  final AllPropertiesController controller;
  final VoidCallback onFilterTap;

  const AllPropertiesHeader({
    super.key,
    required this.controller,
    required this.onFilterTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Get.back(),
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 20.sp,
              color: AppColor.brandNavy,
            ),
          ),
          Expanded(
            child: Center(
              child: Text(
                AppStrings.allProperties.tr,
                style: AppFont.style(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColor.brandNavy,
                ),
              ),
            ),
          ),
          Obx(() {
            final int filterCount =
                controller.activeFilter.value.activeAdvancedFilterCount;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                InkWell(
                  onTap: onFilterTap,
                  borderRadius: BorderRadius.circular(12.r),
                  child: Container(
                    width: 40.w,
                    height: 40.w,
                    decoration: BoxDecoration(
                      color: filterCount > 0
                          ? AppColor.authGreenLight
                          : AppColor.gray50,
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: filterCount > 0
                            ? AppColor.authGreen
                            : AppColor.gray200,
                        width: 1.w,
                      ),
                    ),
                    child: Icon(
                      Icons.tune_rounded,
                      size: 20.sp,
                      color: filterCount > 0
                          ? AppColor.authGreen
                          : AppColor.brandNavy,
                    ),
                  ),
                ),
                if (filterCount > 0)
                  Positioned(
                    right: -4.w,
                    top: -4.h,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 5.w,
                        vertical: 1.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColor.authGreen,
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Text(
                        '$filterCount',
                        style: AppFont.style(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColor.whiteColor,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          }),
        ],
      ),
    );
  }
}
