import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';

import '../../../core/constants/colors.dart';
import '../../../core/font/font.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../controllers/sell_controller.dart';

class SellBasicInfoSection extends StatelessWidget {
  final SellController controller;

  const SellBasicInfoSection({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.basicInfo.tr,
          style: AppFont.style(
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
            color: AppColor.brandNavy,
          ),
        ),
        SizedBox(height: 12.h),
        CustomTextField(
          controller: controller.titleController,
          hintText: AppStrings.propertyTitleHint.tr,
          prefixIcon: const Icon(Icons.title_rounded),
          validator: (val) => val == null || val.trim().isEmpty
              ? AppStrings.enterPropertyTitle.tr
              : null,
        ),
        SizedBox(height: 12.h),
        Obx(
          () => CustomTextField(
            controller: controller.priceController,
            hintText: controller.isRent
                ? AppStrings.monthlyRentHint.tr
                : AppStrings.priceBdtHint.tr,
            keyboardType: TextInputType.number,
            prefixIcon: const Icon(Icons.payments_outlined),
            validator: (val) => val == null || val.trim().isEmpty
                ? AppStrings.enterPrice.tr
                : null,
          ),
        ),
        SizedBox(height: 6.h),
        Obx(
          () => SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            dense: true,
            activeTrackColor: AppColor.authGreen,
            title: Text(
              AppStrings.negotiable.tr,
              style: AppFont.style(
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
                color: AppColor.gray700,
              ),
            ),
            value: controller.isNegotiable.value,
            onChanged: controller.toggleNegotiable,
          ),
        ),
        Obx(() {
          if (!controller.isRent) return const SizedBox.shrink();
          return Padding(
            padding: EdgeInsets.only(top: 6.h, bottom: 12.h),
            child: Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    controller: controller.advanceDepositController,
                    hintText: AppStrings.advanceDepositHint.tr,
                    keyboardType: TextInputType.number,
                    prefixIcon: const Icon(Icons.account_balance_wallet_outlined),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: CustomTextField(
                    controller: controller.serviceChargeController,
                    hintText: AppStrings.serviceChargeHint.tr,
                    keyboardType: TextInputType.number,
                    prefixIcon: const Icon(Icons.receipt_long_outlined),
                  ),
                ),
              ],
            ),
          );
        }),
        CustomTextField(
          controller: controller.cityController,
          hintText: AppStrings.cityHint.tr,
          prefixIcon: const Icon(Icons.location_city_outlined),
        ),
        SizedBox(height: 12.h),
        CustomTextField(
          controller: controller.locationController,
          hintText: AppStrings.locationHint.tr,
          prefixIcon: const Icon(Icons.location_on_outlined),
          validator: (val) => val == null || val.trim().isEmpty
              ? AppStrings.enterLocation.tr
              : null,
        ),
      ],
    );
  }
}
