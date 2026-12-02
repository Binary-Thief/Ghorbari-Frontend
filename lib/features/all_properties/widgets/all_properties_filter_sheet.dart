import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';

import '../../../core/constants/colors.dart';
import '../../../core/font/font.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/widgets/custom_buttons.dart';
import '../controllers/all_properties_controller.dart';
import '../models/property_filter_model.dart';

class AllPropertiesFilterSheet extends StatelessWidget {
  final AllPropertiesController controller;

  const AllPropertiesFilterSheet({
    super.key,
    required this.controller,
  });

  static void show(AllPropertiesController controller) {
    controller.prepareFilterSheet();
    Get.bottomSheet(
      AllPropertiesFilterSheet(controller: controller),
      isScrollControlled: true,
      backgroundColor: AppColor.whiteColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 20.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: AppColor.gray300,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ),
              SizedBox(height: 14.h),
              // Sheet header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppStrings.filter.tr,
                    style: AppFont.style(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColor.brandNavy,
                    ),
                  ),
                  TextButton(
                    onPressed: controller.resetDraftFilters,
                    child: Text(
                      AppStrings.resetFilters.tr,
                      style: AppFont.style(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColor.authGreen,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8.h),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSortSection(),
                      SizedBox(height: 20.h),
                      _buildPriceRangeSection(),
                      SizedBox(height: 20.h),
                      _buildPropertyTypeSection(),
                      SizedBox(height: 20.h),
                      _buildBedroomsSection(),
                      SizedBox(height: 20.h),
                      _buildFeaturesSection(),
                      SizedBox(height: 12.h),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 12.h),
              CustomButton(
                text: AppStrings.applyFilters.tr,
                height: 50.h,
                radius: 25.r,
                color: AppColor.authGreen,
                textColor: AppColor.whiteColor,
                prefixIcon: const Icon(Icons.filter_alt_outlined),
                onPressed: controller.applyDraftFilters,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSortSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.sortBy.tr,
          style: AppFont.style(
            fontSize: 15.sp,
            fontWeight: FontWeight.w700,
            color: AppColor.brandNavy,
          ),
        ),
        SizedBox(height: 10.h),
        Obx(() {
          final String selected = controller.draftFilter.value.sortBy;
          return Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: controller.sortOptions.map((opt) {
              final bool isSelected = selected == opt['key'];
              return GestureDetector(
                onTap: () => controller.updateDraftSortBy(opt['key']!),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 8.h,
                  ),
                  decoration: BoxDecoration(
                    color:
                        isSelected ? AppColor.authGreen : AppColor.whiteColor,
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(
                      color:
                          isSelected ? AppColor.authGreen : AppColor.gray200,
                      width: 1.w,
                    ),
                  ),
                  child: Text(
                    opt['labelKey']!.tr,
                    style: AppFont.style(
                      fontSize: 12.sp,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                      color:
                          isSelected ? AppColor.whiteColor : AppColor.gray800,
                    ),
                  ),
                ),
              );
            }).toList(),
          );
        }),
      ],
    );
  }

  Widget _buildPriceRangeSection() {
    return Obx(() {
      final filter = controller.draftFilter.value;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.priceRange.tr,
            style: AppFont.style(
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: AppColor.brandNavy,
            ),
          ),
          SizedBox(height: 8.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatCurrency(filter.minPrice),
                style: AppFont.style(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColor.gray700,
                ),
              ),
              Text(
                filter.maxPrice >= PropertyFilterModel.defaultMaxPrice
                    ? '${_formatCurrency(filter.maxPrice)}+'
                    : _formatCurrency(filter.maxPrice),
                style: AppFont.style(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColor.gray700,
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: AppColor.authGreen,
              inactiveTrackColor: AppColor.gray200,
              thumbColor: AppColor.whiteColor,
              thumbShape: const RoundSliderThumbShape(
                enabledThumbRadius: 10,
                elevation: 3,
              ),
              overlayColor: AppColor.authGreen.withValues(alpha: 0.1),
              trackHeight: 4,
            ),
            child: RangeSlider(
              values: RangeValues(filter.minPrice, filter.maxPrice),
              min: PropertyFilterModel.defaultMinPrice,
              max: PropertyFilterModel.defaultMaxPrice,
              divisions: 50,
              onChanged: controller.updateDraftPriceRange,
            ),
          ),
        ],
      );
    });
  }

  Widget _buildPropertyTypeSection() {
    final types = controller.propertyTypeOptions
        .where((item) => item['key'] != 'All')
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.propertyType.tr,
          style: AppFont.style(
            fontSize: 15.sp,
            fontWeight: FontWeight.w700,
            color: AppColor.brandNavy,
          ),
        ),
        SizedBox(height: 10.h),
        Obx(() {
          final String selected = controller.draftFilter.value.propertyType;
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: types.map((type) {
              final String key = type['key'] as String;
              final String labelKey = type['labelKey'] as String;
              final bool isSelected = selected == key;
              return GestureDetector(
                onTap: () => controller.updateDraftPropertyType(
                  isSelected ? 'All' : key,
                ),
                child: Container(
                  width: 74.w,
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColor.authGreenLight
                        : AppColor.whiteColor,
                    borderRadius: BorderRadius.circular(16.r),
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
                        type['icon'] as IconData,
                        size: 24.sp,
                        color: isSelected
                            ? AppColor.authGreen
                            : AppColor.brandNavy,
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        labelKey.tr,
                        style: AppFont.style(
                          fontSize: 11.sp,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w500,
                          color: isSelected
                              ? AppColor.authGreen
                              : AppColor.gray800,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
        }),
      ],
    );
  }

  Widget _buildBedroomsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.bedrooms.tr,
          style: AppFont.style(
            fontSize: 15.sp,
            fontWeight: FontWeight.w700,
            color: AppColor.brandNavy,
          ),
        ),
        SizedBox(height: 10.h),
        Obx(() {
          final int? selectedBeds = controller.draftFilter.value.minBeds;
          return Row(
            children: controller.bedroomOptions.map((beds) {
              final bool isSelected = selectedBeds == beds;
              final String label =
                  beds == null ? AppStrings.any.tr : '$beds+';
              return Expanded(
                child: GestureDetector(
                  onTap: () => controller.updateDraftMinBeds(beds),
                  child: Container(
                    margin: EdgeInsets.only(right: 6.w),
                    padding: EdgeInsets.symmetric(vertical: 9.h),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColor.authGreen
                          : AppColor.whiteColor,
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: isSelected
                            ? AppColor.authGreen
                            : AppColor.gray200,
                        width: 1.w,
                      ),
                    ),
                    child: Text(
                      label,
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
      ],
    );
  }

  Widget _buildFeaturesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.features.tr,
          style: AppFont.style(
            fontSize: 15.sp,
            fontWeight: FontWeight.w700,
            color: AppColor.brandNavy,
          ),
        ),
        SizedBox(height: 8.h),
        Obx(() {
          final List<String> selected = controller.draftFilter.value.features;
          return Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: controller.featureOptions.map((item) {
              final String key = item['key']!;
              final String labelKey = item['labelKey']!;
              final bool isChecked = selected.contains(key);
              return GestureDetector(
                onTap: () => controller.toggleDraftFeature(key),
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
      ],
    );
  }

  String _formatCurrency(double value) {
    final String str = value.round().toString();
    final String formatted = str.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]},',
    );
    return '৳ $formatted';
  }
}
