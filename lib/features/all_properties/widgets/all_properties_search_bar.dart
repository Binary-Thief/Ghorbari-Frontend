import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';

import '../../../core/constants/colors.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../controllers/all_properties_controller.dart';

class AllPropertiesSearchBar extends StatelessWidget {
  final AllPropertiesController controller;

  const AllPropertiesSearchBar({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Obx(() {
        final bool hasText = controller.searchQuery.value.isNotEmpty;
        return CustomTextField(
          controller: controller.searchController,
          hintText: AppStrings.searchPropertiesHint.tr,
          prefixIcon: Icon(
            Icons.search_rounded,
            size: 20.sp,
            color: AppColor.gray400,
          ),
          suffixIcon: hasText
              ? IconButton(
                  onPressed: controller.clearSearch,
                  icon: Icon(
                    Icons.close_rounded,
                    size: 18.sp,
                    color: AppColor.gray500,
                  ),
                )
              : null,
          radius: 24.r,
          onChanged: controller.onSearchChanged,
        );
      }),
    );
  }
}
