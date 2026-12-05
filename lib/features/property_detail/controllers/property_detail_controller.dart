import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/constants/images.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/logger/app_logger.dart';
import '../../home/models/property_model.dart';

class PropertyDetailController extends GetxController {
  final ApiClient _apiClient = ApiClient.instance;

  late final Rx<PropertyModel> propertyRx;
  PropertyModel get property => propertyRx.value;

  final RxBool isFavorite = false.obs;
  final RxBool isDescriptionExpanded = false.obs;
  final RxInt currentImageIndex = 0.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    String? propertyId;

    if (args is PropertyModel) {
      propertyRx = args.obs;
      propertyId = args.id;
    } else if (args is String && args.trim().isNotEmpty) {
      propertyId = args.trim();
      propertyRx = _fallbackProperty(id: propertyId).obs;
    } else {
      propertyRx = _fallbackProperty(id: 'prop-fallback').obs;
    }

    isFavorite.value = property.isFavorite;
    AppLogger.info('PropertyDetailController initialized for: ${property.title}');

    if (propertyId != null &&
        propertyId.isNotEmpty &&
        !propertyId.startsWith('prop-')) {
      fetchPropertyDetail(propertyId);
    }
  }

  PropertyModel _fallbackProperty({required String id}) {
    return PropertyModel(
      id: id,
      title: 'Modern Duplex House',
      type: 'House',
      purpose: 'For Sale',
      price: 12500000,
      formattedPrice: '৳ 1,25,00,000',
      location: 'Gulshan, Dhaka',
      beds: 4,
      baths: 3,
      sqft: 2400,
      description: '',
      image: AppImages.onboarding1,
      images: [AppImages.onboarding1],
      isFavorite: false,
    );
  }

  Future<void> fetchPropertyDetail(String id) async {
    isLoading.value = true;
    AppLogger.info('Fetching property detail for id=$id');

    try {
      final response = await _apiClient.getData(
        endpoint: ApiEndpoint.propertyDetail(id),
        debugTitle: 'Fetch Property Detail ($id)',
      );

      if (response.success && response.data is Map<String, dynamic>) {
        final dynamic inner = response.data['data'] ??
            response.data['property'] ??
            response.data;
        if (inner is Map<String, dynamic>) {
          final parsed = PropertyModel.fromJson(inner);
          propertyRx.value = parsed;
          isFavorite.value = parsed.isFavorite;
          AppLogger.success('Loaded property detail: ${parsed.title}');
        }
      }
    } catch (e, stackTrace) {
      AppLogger.error('Error fetching property detail', e, stackTrace);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> toggleFavorite() async {
    final bool previous = isFavorite.value;
    isFavorite.value = !previous;
    AppLogger.info('Toggled favorite to: ${isFavorite.value}');

    try {
      final response = await _apiClient.postData(
        endpoint: ApiEndpoint.toggleFavoriteProperty(property.id),
        debugTitle: 'Detail Toggle Favorite (${property.id})',
      );
      if (!response.success) {
        isFavorite.value = previous;
        AppLogger.error(
          'Detail toggle favorite failed (${response.statusCode}): ${response.message}',
        );
        EasyLoading.showError(
          response.message.isNotEmpty
              ? response.message
              : AppStrings.somethingWentWrong.tr,
        );
      }
    } catch (e, stackTrace) {
      isFavorite.value = previous;
      AppLogger.error('Detail toggle favorite exception', e, stackTrace);
      EasyLoading.showError(AppStrings.somethingWentWrong.tr);
    }
  }

  Future<bool> updateProperty(Map<String, dynamic> fields) async {
    AppLogger.info('Updating property ${property.id}');
    EasyLoading.show(status: AppStrings.loading.tr);

    try {
      final response = await _apiClient.patchData(
        endpoint: ApiEndpoint.propertyDetail(property.id),
        body: fields,
        debugTitle: 'Update Property (${property.id})',
      );
      EasyLoading.dismiss();
      if (response.success) {
        if (response.data is Map<String, dynamic>) {
          final dynamic inner = response.data['data'] ?? response.data;
          if (inner is Map<String, dynamic>) {
            propertyRx.value = PropertyModel.fromJson(inner);
          }
        }
        AppLogger.success('Property updated: ${property.id}');
        EasyLoading.showSuccess(AppStrings.propertyUpdatedSuccess.tr);
        return true;
      }
      EasyLoading.showError(
        response.message.isNotEmpty
            ? response.message
            : AppStrings.somethingWentWrong.tr,
      );
      return false;
    } catch (e, stackTrace) {
      AppLogger.error('Error updating property', e, stackTrace);
      EasyLoading.dismiss();
      EasyLoading.showError(AppStrings.somethingWentWrong.tr);
      return false;
    }
  }

  Future<bool> deleteProperty() async {
    AppLogger.info('Deleting property ${property.id}');
    EasyLoading.show(status: AppStrings.loading.tr);

    try {
      final response = await _apiClient.deleteData(
        endpoint: ApiEndpoint.propertyDetail(property.id),
        debugTitle: 'Delete Property (${property.id})',
      );
      EasyLoading.dismiss();
      if (response.success) {
        AppLogger.success('Property deleted: ${property.id}');
        EasyLoading.showSuccess(AppStrings.propertyDeletedSuccess.tr);
        Get.back(result: true);
        return true;
      }
      EasyLoading.showError(
        response.message.isNotEmpty
            ? response.message
            : AppStrings.somethingWentWrong.tr,
      );
      return false;
    } catch (e, stackTrace) {
      AppLogger.error('Error deleting property', e, stackTrace);
      EasyLoading.dismiss();
      EasyLoading.showError(AppStrings.somethingWentWrong.tr);
      return false;
    }
  }

  void toggleDescription() {
    isDescriptionExpanded.value = !isDescriptionExpanded.value;
  }

  void callAgent() {
    AppLogger.info('Calling agent for ${property.title}');
  }

  void messageAgent() {
    AppLogger.info('Messaging agent for ${property.title}');
  }

  void shareProperty() {
    AppLogger.info('Sharing property ${property.title}');
  }
}
