import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';

import '../../../core/constants/colors.dart';
import '../../../core/font/font.dart';
import '../../../core/localization/app_strings.dart';
import '../controllers/notification_controller.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final NotificationController controller =
        Get.find<NotificationController>();

    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: AppBar(
        backgroundColor: AppColor.whiteColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColor.brandNavy,
          ),
          onPressed: () => Get.back(),
        ),
        centerTitle: true,
        title: Text(
          AppStrings.notifications.tr,
          style: AppFont.style(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: AppColor.brandNavy,
          ),
        ),
        actions: [
          TextButton(
            onPressed: controller.markAllAsRead,
            child: Text(
              AppStrings.markAllRead.tr,
              style: AppFont.style(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: AppColor.authGreen,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value && controller.notifications.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: AppColor.authGreen),
            );
          }

          if (controller.notifications.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.notifications_none_rounded,
                    size: 48.sp,
                    color: AppColor.gray400,
                  ),
                  SizedBox(height: 10.h),
                  Text(
                    AppStrings.noNotifications.tr,
                    style: AppFont.style(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColor.brandSubtitle,
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            color: AppColor.authGreen,
            onRefresh: controller.fetchNotifications,
            child: ListView.separated(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              itemCount: controller.notifications.length,
              separatorBuilder: (_, _) => SizedBox(height: 10.h),
              itemBuilder: (_, index) {
                final item = controller.notifications[index];
                return InkWell(
                  onTap: () => controller.markAsRead(item.id),
                  borderRadius: BorderRadius.circular(14.r),
                  child: Container(
                    padding: EdgeInsets.all(14.r),
                    decoration: BoxDecoration(
                      color: item.isRead
                          ? AppColor.whiteColor
                          : AppColor.authGreenLight,
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(
                        color: item.isRead
                            ? AppColor.gray200
                            : AppColor.authGreen.withValues(alpha: 0.4),
                        width: 1.w,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          item.isRead
                              ? Icons.notifications_none_rounded
                              : Icons.notifications_active_outlined,
                          size: 22.sp,
                          color: item.isRead
                              ? AppColor.gray500
                              : AppColor.authGreen,
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: AppFont.style(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w700,
                                  color: AppColor.brandNavy,
                                ),
                              ),
                              if (item.body.isNotEmpty) ...[
                                SizedBox(height: 4.h),
                                Text(
                                  item.body,
                                  style: AppFont.style(
                                    fontSize: 12.sp,
                                    color: AppColor.gray600,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        }),
      ),
    );
  }
}
