import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/logger/app_logger.dart';
import '../../../core/storage/shared_pref.dart';
import '../../routes/app_routes.dart';
import '../models/property_model.dart';

class HomeController extends GetxController {
  final ApiClient _apiClient = ApiClient.instance;

  final RxInt currentBannerIndex = 0.obs;
  final RxString selectedCategory = 'Buy'.obs;
  final RxInt unreadNotifications = 0.obs;
  final RxBool isLoading = false.obs;

  final RxList<PropertyModel> featuredProperties = <PropertyModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    AppLogger.info('HomeController initialized');
    fetchFeaturedProperties();
    fetchUnreadNotificationCount();
  }

  Future<void> fetchFeaturedProperties() async {
    isLoading.value = true;
    AppLogger.info('Fetching featured properties');

    try {
      final response = await _apiClient.getData(
        endpoint: ApiEndpoint.featuredProperties,
        debugTitle: 'Fetch Featured Properties',
      );

      if (response.success) {
        final List<dynamic> rawList = _extractList(response.data);
        final items = rawList
            .whereType<Map<String, dynamic>>()
            .map(PropertyModel.fromJson)
            .toList();
        featuredProperties.assignAll(items);
        AppLogger.success('Loaded ${items.length} featured properties');
      } else {
        AppLogger.error(
          'Failed to fetch featured properties (${response.statusCode}): ${response.message}',
        );
      }
    } catch (e, stackTrace) {
      AppLogger.error('Unexpected error fetching featured properties', e, stackTrace);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchUnreadNotificationCount() async {
    if (!AppSharedPref.hasValidSession) return;
    try {
      final response = await _apiClient.getData(
        endpoint: ApiEndpoint.notifications,
        query: {'page': 1, 'limit': 1},
        debugTitle: 'Fetch Unread Notification Count',
      );
      if (response.success && response.data is Map) {
        final dynamic data = response.data['data'] ?? response.data;
        if (data is Map && data['unreadCount'] is num) {
          unreadNotifications.value = (data['unreadCount'] as num).toInt();
        } else if (response.data['unreadCount'] is num) {
          unreadNotifications.value =
              (response.data['unreadCount'] as num).toInt();
        }
      }
    } catch (e) {
      AppLogger.debug('Unread notification count fetch skipped: $e');
    }
  }

  List<dynamic> _extractList(dynamic data) {
    if (data is List) return data;
    if (data is Map) {
      if (data['data'] is List) return data['data'] as List;
      if (data['properties'] is List) return data['properties'] as List;
      if (data['result'] is Map) {
        final result = data['result'] as Map;
        if (result['data'] is List) return result['data'] as List;
        if (result['properties'] is List) return result['properties'] as List;
      }
    }
    return const [];
  }

  void selectCategory(String category) {
    selectedCategory.value = category;
    AppLogger.info('Selected category: $category');
  }

  void onBannerChanged(int index) {
    currentBannerIndex.value = index;
  }

  Future<void> toggleFavorite(String id) async {
    final index = featuredProperties.indexWhere((p) => p.id == id);
    if (index == -1) return;

    final previous = featuredProperties[index];
    featuredProperties[index] = previous.copyWith(
      isFavorite: !previous.isFavorite,
    );
    AppLogger.info('Toggled favorite for $id to ${!previous.isFavorite}');

    try {
      final response = await _apiClient.postData(
        endpoint: ApiEndpoint.toggleFavoriteProperty(id),
        debugTitle: 'Home Toggle Favorite ($id)',
      );
      if (!response.success) {
        final currentIdx = featuredProperties.indexWhere((p) => p.id == id);
        if (currentIdx != -1) {
          featuredProperties[currentIdx] = previous;
        }
        AppLogger.error(
          'Home toggle favorite failed (${response.statusCode}): ${response.message}',
        );
        EasyLoading.showError(AppStrings.somethingWentWrong.tr);
      }
    } catch (e, stackTrace) {
      final currentIdx = featuredProperties.indexWhere((p) => p.id == id);
      if (currentIdx != -1) {
        featuredProperties[currentIdx] = previous;
      }
      AppLogger.error('Home toggle favorite exception', e, stackTrace);
      EasyLoading.showError(AppStrings.somethingWentWrong.tr);
    }
  }

  void openPropertyDetail(PropertyModel property) {
    AppLogger.info('Opening property detail: ${property.title}');
    Get.toNamed(AppRoutes.propertyDetail, arguments: property);
  }

  void onSearchTap() {
    AppLogger.info('Navigating to search properties');
    Get.toNamed(AppRoutes.search);
  }

  void openAllProperties({String? purpose}) {
    final String selected = purpose ??
        (selectedCategory.value == 'Buy' || selectedCategory.value == 'Sell'
            ? selectedCategory.value
            : 'All');
    AppLogger.info('Navigating to all properties (purpose=$selected)');
    Get.toNamed(
      AppRoutes.allProperties,
      arguments: {'purpose': selected},
    );
  }

  void onNotificationTap() {
    AppLogger.info('Opening notifications screen');
    Get.toNamed(AppRoutes.notifications);
  }
}
