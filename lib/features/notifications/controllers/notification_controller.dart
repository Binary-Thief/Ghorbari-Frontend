import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

import '../../../core/localization/app_strings.dart';
import '../../../core/logger/app_logger.dart';
import '../../home/controllers/home_controller.dart';
import '../models/notification_model.dart';
import '../services/notification_service.dart';

class NotificationController extends GetxController {
  final NotificationService _service = NotificationService();

  final RxList<NotificationModel> notifications = <NotificationModel>[].obs;
  final RxInt unreadCount = 0.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    AppLogger.info('NotificationController initialized');
    fetchNotifications();
  }

  Future<void> fetchNotifications() async {
    isLoading.value = true;
    AppLogger.info('Fetching notifications');

    try {
      final result = await _service.getNotifications();
      if (result.success) {
        notifications.assignAll(result.items);
        unreadCount.value = result.unreadCount;
        _syncHomeBadge();
        AppLogger.success('Loaded ${result.items.length} notifications');
      } else {
        AppLogger.error('Failed to fetch notifications: ${result.message}');
      }
    } catch (e, stackTrace) {
      AppLogger.error('Unexpected error fetching notifications', e, stackTrace);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> markAsRead(String id) async {
    final int index = notifications.indexWhere((n) => n.id == id);
    if (index == -1 || notifications[index].isRead) return;

    notifications[index] = notifications[index].copyWith(isRead: true);
    if (unreadCount.value > 0) unreadCount.value--;
    _syncHomeBadge();

    try {
      final response = await _service.markAsRead(id);
      if (!response.success) {
        notifications[index] = notifications[index].copyWith(isRead: false);
        unreadCount.value++;
        _syncHomeBadge();
        EasyLoading.showError(AppStrings.somethingWentWrong.tr);
      }
    } catch (e, stackTrace) {
      notifications[index] = notifications[index].copyWith(isRead: false);
      unreadCount.value++;
      _syncHomeBadge();
      AppLogger.error('Error marking notification read', e, stackTrace);
    }
  }

  Future<void> markAllAsRead() async {
    if (notifications.isEmpty) return;
    EasyLoading.show(status: AppStrings.loading.tr);

    try {
      final response = await _service.markAllAsRead();
      EasyLoading.dismiss();
      if (response.success) {
        notifications.assignAll(
          notifications.map((n) => n.copyWith(isRead: true)).toList(),
        );
        unreadCount.value = 0;
        _syncHomeBadge();
        AppLogger.success('Marked all notifications as read');
      } else {
        EasyLoading.showError(AppStrings.somethingWentWrong.tr);
      }
    } catch (e, stackTrace) {
      AppLogger.error('Error marking all notifications read', e, stackTrace);
      EasyLoading.dismiss();
      EasyLoading.showError(AppStrings.somethingWentWrong.tr);
    }
  }

  void _syncHomeBadge() {
    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().unreadNotifications.value = unreadCount.value;
    }
  }
}
