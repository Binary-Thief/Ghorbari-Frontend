import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';

import '../../../core/constants/colors.dart';
import '../../../core/font/font.dart';
import '../../../core/localization/app_strings.dart';
import '../controllers/sell_controller.dart';

class SellPurposeTypeSection extends StatelessWidget {
  final SellController controller;

  const SellPurposeTypeSection({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Purpose Selector (For Sale / For Rent)
        Row(
          children: controller.purposeOptions.map((option) {
            final String key = option['key']!;
            final String labelKey = option['labelKey']!;
            return Expanded(
              child: Obx(() {
                final bool isSelected =
                    controller.selectedPurpose.value == key;
                return GestureDetector(
                  onTap: () => controller.selectPurpose(key),
                  child: Container(
                    margin: EdgeInsets.symmetric(horizontal: 4.w),
                    padding: EdgeInsets.symmetric(vertical: 11.h),
                    decoration: BoxDecoration(
                      color:
                          isSelected ? AppColor.authGreen : AppColor.whiteColor,
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(
                        color:
                            isSelected ? AppColor.authGreen : AppColor.gray300,
                        width: 1.2.w,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        labelKey.tr,
                        style: AppFont.style(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? AppColor.whiteColor
                              : AppColor.gray800,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            );
          }).toList(),
        ),
        SizedBox(height: 20.h),
        Text(
          AppStrings.propertyType.tr,
          style: AppFont.style(
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
            color: AppColor.brandNavy,
          ),
        ),
        SizedBox(height: 10.h),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: controller.typeOptions.map((type) {
              final String key = type['key'] as String;
              final String labelKey = type['labelKey'] as String;
              final IconData icon = type['icon'] as IconData;
              return Obx(() {
                final bool isSelected = controller.selectedType.value == key;
                return GestureDetector(
                  onTap: () => controller.selectType(key),
                  child: Container(
                    width: 82.w,
                    margin: EdgeInsets.only(right: 10.w),
                    padding: EdgeInsets.symmetric(
                      vertical: 12.h,
                      horizontal: 6.w,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColor.authGreenLight
                          : AppColor.whiteColor,
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(
                        color:
                            isSelected ? AppColor.authGreen : AppColor.gray200,
                        width: 1.2.w,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          icon,
                          size: 24.sp,
                          color: isSelected
                              ? AppColor.authGreen
                              : AppColor.brandNavy,
                        ),
                        SizedBox(height: 6.h),
                        Text(
                          labelKey.tr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppFont.style(
                            fontSize: 11.sp,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: isSelected
                                ? AppColor.authGreen
                                : AppColor.gray800,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              });
            }).toList(),
          ),
        ),
      ],
    );
  }
}
