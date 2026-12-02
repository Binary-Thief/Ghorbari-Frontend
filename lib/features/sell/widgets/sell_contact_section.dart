import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';

import '../../../core/constants/colors.dart';
import '../../../core/font/font.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../controllers/sell_controller.dart';

class SellContactSection extends StatelessWidget {
  final SellController controller;

  const SellContactSection({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.contactInformation.tr,
          style: AppFont.style(
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
            color: AppColor.brandNavy,
          ),
        ),
        SizedBox(height: 10.h),
        Text(
          AppStrings.listedBy.tr,
          style: AppFont.style(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: AppColor.gray700,
          ),
        ),
        SizedBox(height: 8.h),
        Obx(() {
          final String selected = controller.selectedListedBy.value;
          return Row(
            children: controller.listedByOptions.map((item) {
              final String key = item['key']!;
              final String labelKey = item['labelKey']!;
              final bool isSelected = selected == key;
              return Expanded(
                child: GestureDetector(
                  onTap: () => controller.selectListedBy(key),
                  child: Container(
                    margin: EdgeInsets.only(right: 8.w),
                    padding: EdgeInsets.symmetric(vertical: 9.h),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColor.authGreen
                          : AppColor.whiteColor,
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(
                        color:
                            isSelected ? AppColor.authGreen : AppColor.gray200,
                        width: 1.w,
                      ),
                    ),
                    child: Text(
                      labelKey.tr,
                      style: AppFont.style(
                        fontSize: 12.sp,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w500,
                        color: isSelected
                            ? AppColor.whiteColor
                            : AppColor.gray800,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          );
        }),
        SizedBox(height: 12.h),
        CustomTextField(
          controller: controller.contactNameController,
          hintText: AppStrings.contactNameHint.tr,
          prefixIcon: const Icon(Icons.person_outline_rounded),
          validator: (val) => val == null || val.trim().isEmpty
              ? AppStrings.enterContactName.tr
              : null,
        ),
        SizedBox(height: 12.h),
        CustomTextField(
          controller: controller.contactPhoneController,
          hintText: AppStrings.contactPhoneHint.tr,
          keyboardType: TextInputType.phone,
          prefixIcon: const Icon(Icons.phone_outlined),
          validator: (val) => val == null || val.trim().isEmpty
              ? AppStrings.enterContactPhone.tr
              : null,
        ),
        SizedBox(height: 12.h),
        CustomTextField(
          controller: controller.whatsappController,
          hintText: AppStrings.whatsappNumberHint.tr,
          keyboardType: TextInputType.phone,
          prefixIcon: const Icon(Icons.chat_outlined),
        ),
      ],
    );
  }
}
