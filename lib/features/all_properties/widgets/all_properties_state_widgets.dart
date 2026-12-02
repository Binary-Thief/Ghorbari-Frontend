import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';

import '../../../core/constants/colors.dart';
import '../../../core/font/font.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/widgets/custom_buttons.dart';

class AllPropertiesLoadingList extends StatelessWidget {
  const AllPropertiesLoadingList({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
      itemCount: 5,
      itemBuilder: (_, _) => Container(
        margin: EdgeInsets.only(bottom: 14.h),
        padding: EdgeInsets.all(10.r),
        decoration: BoxDecoration(
          color: AppColor.whiteColor,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: AppColor.gray200, width: 1.w),
        ),
        child: Row(
          children: [
            Container(
              width: 125.w,
              height: 95.h,
              decoration: BoxDecoration(
                color: AppColor.gray100,
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SkeletonBar(width: 64.w, height: 18.h, radius: 10.r),
                  SizedBox(height: 10.h),
                  _SkeletonBar(width: 120.w, height: 16.h, radius: 6.r),
                  SizedBox(height: 8.h),
                  _SkeletonBar(width: 150.w, height: 12.h, radius: 6.r),
                  SizedBox(height: 8.h),
                  _SkeletonBar(width: 110.w, height: 12.h, radius: 6.r),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SkeletonBar extends StatelessWidget {
  final double width;
  final double height;
  final double radius;

  const _SkeletonBar({
    required this.width,
    required this.height,
    required this.radius,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColor.gray100,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

class AllPropertiesEmptyState extends StatelessWidget {
  final bool hasActiveFilters;
  final VoidCallback onResetFilters;

  const AllPropertiesEmptyState({
    super.key,
    required this.hasActiveFilters,
    required this.onResetFilters,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72.w,
              height: 72.w,
              decoration: const BoxDecoration(
                color: AppColor.authGreenLight,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.home_work_outlined,
                size: 34.sp,
                color: AppColor.authGreen,
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              AppStrings.noPropertiesFound.tr,
              textAlign: TextAlign.center,
              style: AppFont.style(
                fontSize: 17.sp,
                fontWeight: FontWeight.w700,
                color: AppColor.brandNavy,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              AppStrings.noPropertiesFoundDesc.tr,
              textAlign: TextAlign.center,
              style: AppFont.style(
                fontSize: 13.sp,
                color: AppColor.brandSubtitle,
              ),
            ),
            if (hasActiveFilters) ...[
              SizedBox(height: 20.h),
              CustomButton(
                text: AppStrings.resetFilters.tr,
                width: 160.w,
                height: 44.h,
                radius: 22.r,
                color: AppColor.authGreen,
                textColor: AppColor.whiteColor,
                onPressed: onResetFilters,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class AllPropertiesErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const AllPropertiesErrorState({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72.w,
              height: 72.w,
              decoration: const BoxDecoration(
                color: AppColor.error50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.wifi_off_rounded,
                size: 34.sp,
                color: AppColor.error500,
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              message.isNotEmpty ? message : AppStrings.somethingWentWrong.tr,
              textAlign: TextAlign.center,
              style: AppFont.style(
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: AppColor.brandNavy,
              ),
            ),
            SizedBox(height: 20.h),
            CustomButton(
              text: AppStrings.retry.tr,
              width: 150.w,
              height: 44.h,
              radius: 22.r,
              color: AppColor.authGreen,
              textColor: AppColor.whiteColor,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
