import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';

import '../../../core/constants/colors.dart';
import '../../../core/font/font.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../controllers/sell_controller.dart';

class SellFeaturesSection extends StatelessWidget {
  final SellController controller;

  const SellFeaturesSection({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.features.tr,
          style: AppFont.style(
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
            color: AppColor.brandNavy,
          ),
        ),
        SizedBox(height: 10.h),
        Obx(() {
          final List<String> selected = controller.selectedFeatures;
          return Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: controller.featureOptions.map((item) {
              final String key = item['key']!;
              final String labelKey = item['labelKey']!;
              final bool isChecked = selected.contains(key);
              return GestureDetector(
                onTap: () => controller.toggleFeature(key),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 8.h,
                  ),
                  decoration: BoxDecoration(
                    color: isChecked
                        ? AppColor.authGreenLight
                        : AppColor.whiteColor,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color:
                          isChecked ? AppColor.authGreen : AppColor.gray200,
                      width: 1.w,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isChecked
                            ? Icons.check_circle_rounded
                            : Icons.circle_outlined,
                        size: 16.sp,
                        color: isChecked
                            ? AppColor.authGreen
                            : AppColor.gray400,
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        labelKey.tr,
                        style: AppFont.style(
                          fontSize: 12.sp,
                          fontWeight:
                              isChecked ? FontWeight.w600 : FontWeight.w500,
                          color: isChecked
                              ? AppColor.authGreen
                              : AppColor.gray700,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
        }),
        SizedBox(height: 20.h),
        Text(
          AppStrings.description.tr,
          style: AppFont.style(
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
            color: AppColor.brandNavy,
          ),
        ),
        SizedBox(height: 10.h),
        CustomTextField(
          controller: controller.descriptionController,
          hintText: AppStrings.descriptionHint.tr,
          maxLines: 4,
          keyboardType: TextInputType.multiline,
        ),
      ],
    );
  }
}
