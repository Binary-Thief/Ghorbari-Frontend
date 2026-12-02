import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';

import '../../../core/constants/colors.dart';
import '../controllers/all_properties_controller.dart';
import '../widgets/all_properties_filter_chips.dart';
import '../widgets/all_properties_filter_sheet.dart';
import '../widgets/all_properties_header.dart';
import '../widgets/all_properties_list.dart';
import '../widgets/all_properties_search_bar.dart';

class AllPropertiesScreen extends StatelessWidget {
  const AllPropertiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AllPropertiesController controller =
        Get.find<AllPropertiesController>();

    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      body: SafeArea(
        child: Column(
          children: [
            AllPropertiesHeader(
              controller: controller,
              onFilterTap: () => AllPropertiesFilterSheet.show(controller),
            ),
            SizedBox(height: 6.h),
            AllPropertiesSearchBar(controller: controller),
            SizedBox(height: 12.h),
            AllPropertiesFilterChips(controller: controller),
            SizedBox(height: 6.h),
            Expanded(
              child: AllPropertiesList(controller: controller),
            ),
          ],
        ),
      ),
    );
  }
}
