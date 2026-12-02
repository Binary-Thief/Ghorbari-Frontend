import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';

import '../../../core/constants/colors.dart';
import '../../../core/font/font.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../controllers/sell_controller.dart';

class SellSpecsSection extends StatelessWidget {
  final SellController controller;

  const SellSpecsSection({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.propertySpecs.tr,
          style: AppFont.style(
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
            color: AppColor.brandNavy,
          ),
        ),
        SizedBox(height: 12.h),
        // Area + Unit selector
        CustomTextField(
          controller: controller.areaController,
          hintText: AppStrings.areaSizeHint.tr,
          keyboardType: TextInputType.number,
          prefixIcon: const Icon(Icons.square_foot_rounded),
          validator: (val) => val == null || val.trim().isEmpty
              ? AppStrings.enterArea.tr
              : null,
        ),
        SizedBox(height: 10.h),
        Obx(() {
          final String selectedUnit = controller.selectedAreaUnit.value;
          return Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: controller.areaUnits.map((unit) {
              final bool isSelected = selectedUnit == unit;
              return _SelectableChip(
                label: unit,
                isSelected: isSelected,
                onTap: () => controller.selectAreaUnit(unit),
              );
            }).toList(),
          );
        }),
        SizedBox(height: 14.h),
        // Dynamic fields depending on Plot/Land vs Residential/Commercial
        Obx(() {
          if (controller.isLandOrPlot) {
            return CustomTextField(
              controller: controller.roadWidthController,
              hintText: AppStrings.roadWidthHint.tr,
              prefixIcon: const Icon(Icons.add_road_rounded),
            );
          }

          final String selectedFurnishing = controller.selectedFurnishing.value;
          final String selectedCompletion =
              controller.selectedCompletionStatus.value;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: controller.bedsController,
                      hintText: AppStrings.beds.tr,
                      keyboardType: TextInputType.number,
                      prefixIcon: const Icon(Icons.hotel_outlined),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: CustomTextField(
                      controller: controller.bathsController,
                      hintText: AppStrings.baths.tr,
                      keyboardType: TextInputType.number,
                      prefixIcon: const Icon(Icons.bathtub_outlined),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: controller.balconiesController,
                      hintText: AppStrings.balconies.tr,
                      keyboardType: TextInputType.number,
                      prefixIcon: const Icon(Icons.balcony_outlined),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: CustomTextField(
                      controller: controller.floorLevelController,
                      hintText: AppStrings.floorLevelHint.tr,
                      prefixIcon: const Icon(Icons.layers_outlined),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 14.h),
              Text(
                AppStrings.furnishingStatus.tr,
                style: AppFont.style(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColor.gray700,
                ),
              ),
              SizedBox(height: 8.h),
              Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: controller.furnishingOptions.map((item) {
                  return _SelectableChip(
                    label: item['labelKey']!.tr,
                    isSelected: selectedFurnishing == item['key'],
                    onTap: () => controller.selectFurnishing(item['key']!),
                  );
                }).toList(),
              ),
              SizedBox(height: 14.h),
              Text(
                AppStrings.completionStatus.tr,
                style: AppFont.style(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColor.gray700,
                ),
              ),
              SizedBox(height: 8.h),
              Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: controller.completionOptions.map((item) {
                  return _SelectableChip(
                    label: item['labelKey']!.tr,
                    isSelected: selectedCompletion == item['key'],
                    onTap: () =>
                        controller.selectCompletionStatus(item['key']!),
                  );
                }).toList(),
              ),
            ],
          );
        }),
        SizedBox(height: 14.h),
        Text(
          AppStrings.facingDirection.tr,
          style: AppFont.style(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: AppColor.gray700,
          ),
        ),
        SizedBox(height: 8.h),
        Obx(() {
          final String selected = controller.selectedFacing.value;
          return Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: controller.facingOptions.map((facing) {
              return _SelectableChip(
                label: facing,
                isSelected: selected == facing,
                onTap: () => controller.selectFacing(facing),
              );
            }).toList(),
          );
        }),
      ],
    );
  }
}

class _SelectableChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SelectableChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected ? AppColor.authGreen : AppColor.whiteColor,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(
            color: isSelected ? AppColor.authGreen : AppColor.gray200,
            width: 1.w,
          ),
        ),
        child: Text(
          label,
          style: AppFont.style(
            fontSize: 12.sp,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? AppColor.whiteColor : AppColor.gray800,
          ),
        ),
      ),
    );
  }
}
