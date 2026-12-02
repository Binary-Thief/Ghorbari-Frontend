import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';

import '../../../core/constants/colors.dart';
import '../../../core/font/font.dart';
import '../../../core/localization/app_strings.dart';
import '../controllers/sell_controller.dart';

class SellPhotoPicker extends StatelessWidget {
  final SellController controller;

  const SellPhotoPicker({
    super.key,
    required this.controller,
  });

  void _showSourcePicker() {
    Get.bottomSheet(
      SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 20.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: AppColor.gray300,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Expanded(
                    child: _SourceOptionTile(
                      icon: Icons.photo_library_outlined,
                      label: AppStrings.gallery.tr,
                      onTap: () {
                        Get.back();
                        controller.pickImagesFromGallery();
                      },
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: _SourceOptionTile(
                      icon: Icons.camera_alt_outlined,
                      label: AppStrings.camera.tr,
                      onTap: () {
                        Get.back();
                        controller.pickImageFromCamera();
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      backgroundColor: AppColor.whiteColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppStrings.propertyPhotos.tr,
              style: AppFont.style(
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: AppColor.brandNavy,
              ),
            ),
            Obx(
              () => Text(
                '${controller.selectedImages.length}/${SellController.maxPhotos}',
                style: AppFont.style(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColor.authGreen,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 4.h),
        Text(
          AppStrings.addPhotosHint.tr,
          style: AppFont.style(
            fontSize: 12.sp,
            color: AppColor.brandSubtitle,
          ),
        ),
        SizedBox(height: 12.h),
        Obx(() {
          final images = controller.selectedImages;
          final bool canAddMore = images.length < SellController.maxPhotos;

          return SizedBox(
            height: 104.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: images.length + (canAddMore ? 1 : 0),
              separatorBuilder: (_, _) => SizedBox(width: 10.w),
              itemBuilder: (context, index) {
                if (canAddMore && index == 0) {
                  return GestureDetector(
                    onTap: _showSourcePicker,
                    child: Container(
                      width: 104.w,
                      decoration: BoxDecoration(
                        color: AppColor.authGreenLight,
                        borderRadius: BorderRadius.circular(14.r),
                        border: Border.all(
                          color: AppColor.authGreen,
                          width: 1.2.w,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_a_photo_outlined,
                            size: 26.sp,
                            color: AppColor.authGreen,
                          ),
                          SizedBox(height: 6.h),
                          Text(
                            AppStrings.addPhoto.tr,
                            textAlign: TextAlign.center,
                            style: AppFont.style(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColor.authGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final int imgIndex = canAddMore ? index - 1 : index;
                final file = images[imgIndex];
                final bool isCover = imgIndex == 0;

                return GestureDetector(
                  onTap: () => controller.setAsCover(imgIndex),
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14.r),
                        child: Image.file(
                          file,
                          width: 104.w,
                          height: 104.h,
                          fit: BoxFit.cover,
                        ),
                      ),
                      if (isCover)
                        Positioned(
                          left: 6.w,
                          bottom: 6.h,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 7.w,
                              vertical: 2.h,
                            ),
                            decoration: BoxDecoration(
                              color: AppColor.authGreen,
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Text(
                              AppStrings.coverPhoto.tr,
                              style: AppFont.style(
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w600,
                                color: AppColor.whiteColor,
                              ),
                            ),
                          ),
                        ),
                      Positioned(
                        right: 4.w,
                        top: 4.h,
                        child: GestureDetector(
                          onTap: () => controller.removeImage(imgIndex),
                          child: Container(
                            padding: EdgeInsets.all(4.r),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.6),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.close_rounded,
                              size: 14.sp,
                              color: AppColor.whiteColor,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        }),
      ],
    );
  }
}

class _SourceOptionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SourceOptionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 18.h),
        decoration: BoxDecoration(
          color: AppColor.gray50,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: AppColor.gray200, width: 1.w),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 28.sp, color: AppColor.authGreen),
            SizedBox(height: 8.h),
            Text(
              label,
              style: AppFont.style(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: AppColor.brandNavy,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
