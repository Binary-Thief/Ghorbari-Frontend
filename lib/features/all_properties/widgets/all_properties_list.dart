import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';

import '../../../core/constants/colors.dart';
import '../../home/widgets/property_card.dart';
import '../controllers/all_properties_controller.dart';
import 'all_properties_state_widgets.dart';

class AllPropertiesList extends StatelessWidget {
  final AllPropertiesController controller;

  const AllPropertiesList({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value && controller.properties.isEmpty) {
        return const AllPropertiesLoadingList();
      }

      if (controller.errorMessage.value.isNotEmpty &&
          controller.properties.isEmpty) {
        return AllPropertiesErrorState(
          message: controller.errorMessage.value,
          onRetry: () => controller.fetchProperties(reset: true),
        );
      }

      if (controller.properties.isEmpty) {
        return AllPropertiesEmptyState(
          hasActiveFilters: controller.activeFilter.value.hasAnyFilter,
          onResetFilters: controller.resetAllFilters,
        );
      }

      final int itemCount = controller.properties.length +
          (controller.isLoadingMore.value ? 1 : 0);

      return RefreshIndicator(
        color: AppColor.authGreen,
        onRefresh: controller.refreshProperties,
        child: ListView.builder(
          controller: controller.scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
          itemCount: itemCount,
          itemBuilder: (context, index) {
            if (index >= controller.properties.length) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 16.h),
                child: const Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColor.authGreen,
                    ),
                  ),
                ),
              );
            }

            final property = controller.properties[index];
            return PropertyCard(
              property: property,
              onTap: () => controller.openPropertyDetail(property),
              onFavoriteToggle: () => controller.toggleFavorite(property.id),
            );
          },
        ),
      );
    });
  }
}
