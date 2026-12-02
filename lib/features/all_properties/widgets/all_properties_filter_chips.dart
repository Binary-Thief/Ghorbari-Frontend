import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';

import '../../../core/constants/colors.dart';
import '../../../core/font/font.dart';
import '../../../core/localization/app_strings.dart';
import '../controllers/all_properties_controller.dart';

class AllPropertiesFilterChips extends StatelessWidget {
  final AllPropertiesController controller;

  const AllPropertiesFilterChips({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Purpose Tabs: All / Buy / Sell / Rent
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Row(
            children: controller.purposeOptions.map((option) {
              final String key = option['key']!;
              final String labelKey = option['labelKey']!;
              return Obx(() {
                final bool isSelected =
                    controller.activeFilter.value.purpose == key;
                return GestureDetector(
                  onTap: () => controller.selectPurpose(key),
                  child: Container(
                    margin: EdgeInsets.only(right: 8.w),
                    padding: EdgeInsets.symmetric(
                      horizontal: 18.w,
                      vertical: 8.h,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColor.authGreen
                          : AppColor.whiteColor,
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(
                        color: isSelected
                            ? AppColor.authGreen
                            : AppColor.gray200,
                        width: 1.w,
                      ),
                    ),
                    child: Text(
                      labelKey.tr,
                      style: AppFont.style(
                        fontSize: 13.sp,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: isSelected
                            ? AppColor.whiteColor
                            : AppColor.gray800,
                      ),
                    ),
                  ),
                );
              });
            }).toList(),
          ),
        ),
        SizedBox(height: 10.h),
        // Property Type Quick Pills: All / House / Apartment / Duplex / Plot
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Row(
            children: controller.propertyTypeOptions.map((option) {
              final String key = option['key'] as String;
              final String labelKey = option['labelKey'] as String;
              final IconData icon = option['icon'] as IconData;
              return Obx(() {
                final bool isSelected =
                    controller.activeFilter.value.propertyType == key;
                return GestureDetector(
                  onTap: () => controller.selectQuickPropertyType(key),
                  child: Container(
                    margin: EdgeInsets.only(right: 8.w),
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColor.authGreenLight
                          : AppColor.gray50,
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(
                        color: isSelected
                            ? AppColor.authGreen
                            : AppColor.gray200,
                        width: 1.w,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          icon,
                          size: 14.sp,
                          color: isSelected
                              ? AppColor.authGreen
                              : AppColor.gray600,
                        ),
                        SizedBox(width: 5.w),
                        Text(
                          labelKey.tr,
                          style: AppFont.style(
                            fontSize: 12.sp,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: isSelected
                                ? AppColor.authGreen
                                : AppColor.gray700,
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
        SizedBox(height: 12.h),
        // Count + Clear Filters Row
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Obx(() {
            final bool hasFilters = controller.activeFilter.value.hasAnyFilter;
            final int count = controller.totalCount.value;
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$count ${AppStrings.propertiesFound.tr}',
                  style: AppFont.style(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColor.brandSubtitle,
                  ),
                ),
                if (hasFilters)
                  GestureDetector(
                    onTap: controller.resetAllFilters,
                    child: Text(
                      AppStrings.resetFilters.tr,
                      style: AppFont.style(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColor.authGreen,
                      ),
                    ),
                  ),
              ],
            );
          }),
        ),
      ],
    );
  }
}
