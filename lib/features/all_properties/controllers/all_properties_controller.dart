import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

import '../../../core/localization/app_strings.dart';
import '../../../core/logger/app_logger.dart';
import '../../home/models/property_model.dart';
import '../../routes/app_routes.dart';
import '../models/property_filter_model.dart';
import '../services/all_properties_service.dart';

class AllPropertiesController extends GetxController {
  final AllPropertiesService _service = AllPropertiesService();

  late final TextEditingController searchController;
  late final ScrollController scrollController;
  late final Worker _searchWorker;

  final RxList<PropertyModel> properties = <PropertyModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool hasMore = true.obs;
  final RxInt totalCount = 0.obs;
  final RxString errorMessage = ''.obs;

  final RxString searchQuery = ''.obs;
  final Rx<PropertyFilterModel> activeFilter = const PropertyFilterModel().obs;
  final Rx<PropertyFilterModel> draftFilter = const PropertyFilterModel().obs;

  int _currentPage = 1;
  static const int _pageSize = 10;
  bool _isFetching = false;
  int _requestToken = 0;

  final List<Map<String, String>> purposeOptions = const [
    {'key': 'All', 'labelKey': AppStrings.all},
    {'key': 'Buy', 'labelKey': AppStrings.buy},
    {'key': 'Sell', 'labelKey': AppStrings.sell},
    {'key': 'Rent', 'labelKey': AppStrings.rent},
  ];

  final List<Map<String, dynamic>> propertyTypeOptions = const [
    {'key': 'All', 'labelKey': AppStrings.all, 'icon': Icons.apps_rounded},
    {'key': 'House', 'labelKey': AppStrings.house, 'icon': Icons.home_outlined},
    {
      'key': 'Apartment',
      'labelKey': AppStrings.apartment,
      'icon': Icons.apartment_rounded,
    },
    {
      'key': 'Duplex',
      'labelKey': AppStrings.duplex,
      'icon': Icons.holiday_village_outlined,
    },
    {
      'key': 'Plot',
      'labelKey': AppStrings.plot,
      'icon': Icons.local_offer_outlined,
    },
  ];

  final List<Map<String, String>> featureOptions = const [
    {'key': 'Parking', 'labelKey': AppStrings.parking},
    {'key': 'Gated Community', 'labelKey': AppStrings.gatedCommunity},
    {'key': 'Lift', 'labelKey': AppStrings.lift},
    {'key': 'Air Condition', 'labelKey': AppStrings.airCondition},
    {'key': 'Garden', 'labelKey': AppStrings.garden},
    {'key': 'Security', 'labelKey': AppStrings.security},
  ];

  final List<Map<String, String>> sortOptions = const [
    {'key': 'newest', 'labelKey': AppStrings.newest},
    {'key': 'price_asc', 'labelKey': AppStrings.priceLowToHigh},
    {'key': 'price_desc', 'labelKey': AppStrings.priceHighToLow},
  ];

  final List<int?> bedroomOptions = const [null, 1, 2, 3, 4];

  @override
  void onInit() {
    super.onInit();
    searchController = TextEditingController();
    scrollController = ScrollController()..addListener(_onScroll);

    _applyInitialArguments();

    _searchWorker = debounce<String>(
      searchQuery,
      (value) {
        activeFilter.value = activeFilter.value.copyWith(search: value.trim());
        fetchProperties(reset: true);
      },
      time: const Duration(milliseconds: 500),
    );

    AppLogger.info('AllPropertiesController initialized');
    fetchProperties(reset: true);
  }

  void _applyInitialArguments() {
    final args = Get.arguments;
    if (args is Map<String, dynamic>) {
      final String? initialPurpose = args['purpose']?.toString();
      if (initialPurpose != null &&
          purposeOptions.any((e) => e['key'] == initialPurpose)) {
        activeFilter.value = activeFilter.value.copyWith(
          purpose: initialPurpose,
        );
      }
    }
  }

  void _onScroll() {
    if (!scrollController.hasClients) return;
    if (_isFetching || !hasMore.value || isLoading.value) return;

    final double threshold = scrollController.position.maxScrollExtent - 200;
    if (scrollController.position.pixels >= threshold) {
      fetchProperties(reset: false);
    }
  }

  Future<void> fetchProperties({
    bool reset = false,
    bool showOverlayLoading = false,
  }) async {
    if (_isFetching && !reset) return;

    final int requestId = ++_requestToken;
    _isFetching = true;

    if (reset) {
      _currentPage = 1;
      hasMore.value = true;
      errorMessage.value = '';
      isLoading.value = true;
    } else {
      isLoadingMore.value = true;
    }

    if (showOverlayLoading) {
      EasyLoading.show(status: AppStrings.loading.tr);
    }

    AppLogger.info(
      'Fetching properties page=$_currentPage filter=${activeFilter.value.toQueryParams(page: _currentPage, limit: _pageSize)}',
    );

    try {
      final PropertyListResult result = await _service.fetchProperties(
        filter: activeFilter.value,
        page: _currentPage,
        limit: _pageSize,
      );

      // Ignore stale responses if a newer search/filter request started.
      if (requestId != _requestToken) return;

      if (result.success) {
        if (reset) {
          properties.assignAll(result.items);
        } else {
          properties.addAll(result.items);
        }
        hasMore.value = result.hasMore;
        totalCount.value = result.total > 0 ? result.total : properties.length;
        if (result.items.isNotEmpty) {
          _currentPage++;
        }
        errorMessage.value = '';
        AppLogger.success(
          'Loaded ${result.items.length} properties (total=${totalCount.value})',
        );
      } else {
        final String friendlyMessage = AppStrings.somethingWentWrong.tr;
        AppLogger.error(
          'Failed to fetch properties (${result.statusCode}): ${result.message}',
        );
        if (reset) {
          errorMessage.value = friendlyMessage;
          properties.clear();
          totalCount.value = 0;
        }
        EasyLoading.showError(friendlyMessage);
      }
    } catch (e, stackTrace) {
      if (requestId != _requestToken) return;
      AppLogger.error('Unexpected error fetching properties', e, stackTrace);
      final String friendlyMessage = AppStrings.somethingWentWrong.tr;
      if (reset) {
        errorMessage.value = friendlyMessage;
        properties.clear();
        totalCount.value = 0;
      }
      EasyLoading.showError(friendlyMessage);
    } finally {
      if (requestId == _requestToken) {
        _isFetching = false;
        isLoading.value = false;
        isLoadingMore.value = false;
      }
      if (showOverlayLoading) {
        EasyLoading.dismiss();
      }
    }
  }

  Future<void> refreshProperties() async {
    AppLogger.info('Refreshing all properties list');
    await fetchProperties(reset: true);
  }

  void onSearchChanged(String value) {
    searchQuery.value = value;
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
    activeFilter.value = activeFilter.value.copyWith(search: '');
    fetchProperties(reset: true);
  }

  void selectPurpose(String purpose) {
    if (activeFilter.value.purpose == purpose) return;
    AppLogger.info('Selected purpose filter: $purpose');
    activeFilter.value = activeFilter.value.copyWith(purpose: purpose);
    fetchProperties(reset: true);
  }

  void selectQuickPropertyType(String type) {
    if (activeFilter.value.propertyType == type) return;
    AppLogger.info('Selected property type filter: $type');
    activeFilter.value = activeFilter.value.copyWith(propertyType: type);
    fetchProperties(reset: true);
  }

  // --- Draft Filter Sheet Operations ---
  void prepareFilterSheet() {
    draftFilter.value = activeFilter.value;
  }

  void updateDraftPropertyType(String type) {
    draftFilter.value = draftFilter.value.copyWith(propertyType: type);
  }

  void updateDraftPriceRange(RangeValues values) {
    draftFilter.value = draftFilter.value.copyWith(
      minPrice: values.start,
      maxPrice: values.end,
    );
  }

  void updateDraftMinBeds(int? beds) {
    draftFilter.value = draftFilter.value.copyWith(
      minBeds: beds,
      clearMinBeds: beds == null,
    );
  }

  void toggleDraftFeature(String feature) {
    final List<String> updated = List<String>.from(draftFilter.value.features);
    if (updated.contains(feature)) {
      updated.remove(feature);
    } else {
      updated.add(feature);
    }
    draftFilter.value = draftFilter.value.copyWith(features: updated);
  }

  void updateDraftSortBy(String sortKey) {
    draftFilter.value = draftFilter.value.copyWith(sortBy: sortKey);
  }

  void resetDraftFilters() {
    draftFilter.value = PropertyFilterModel(
      purpose: activeFilter.value.purpose,
      search: activeFilter.value.search,
    );
  }

  void applyDraftFilters() {
    activeFilter.value = draftFilter.value;
    AppLogger.info(
      'Applying advanced filters: ${activeFilter.value.toQueryParams(page: 1)}',
    );
    Get.back();
    fetchProperties(reset: true, showOverlayLoading: true);
  }

  void resetAllFilters() {
    AppLogger.info('Resetting all property filters');
    searchController.clear();
    searchQuery.value = '';
    activeFilter.value = const PropertyFilterModel();
    fetchProperties(reset: true);
  }

  Future<void> toggleFavorite(String propertyId) async {
    final int index = properties.indexWhere((p) => p.id == propertyId);
    if (index == -1) return;

    final PropertyModel previous = properties[index];
    final bool nextFavorite = !previous.isFavorite;
    properties[index] = previous.copyWith(isFavorite: nextFavorite);
    AppLogger.info('Toggling favorite for $propertyId -> $nextFavorite');

    try {
      final response = await _service.toggleFavorite(propertyId);
      if (!response.success) {
        // Revert optimistic update on failure.
        final int currentIdx = properties.indexWhere((p) => p.id == propertyId);
        if (currentIdx != -1) {
          properties[currentIdx] = previous;
        }
        AppLogger.error(
          'Toggle favorite failed (${response.statusCode}): ${response.message}',
        );
        EasyLoading.showError(AppStrings.somethingWentWrong.tr);
      } else {
        AppLogger.success('Favorite updated for $propertyId');
      }
    } catch (e, stackTrace) {
      final int currentIdx = properties.indexWhere((p) => p.id == propertyId);
      if (currentIdx != -1) {
        properties[currentIdx] = previous;
      }
      AppLogger.error('Toggle favorite exception', e, stackTrace);
      EasyLoading.showError(AppStrings.somethingWentWrong.tr);
    }
  }

  void openPropertyDetail(PropertyModel property) {
    AppLogger.info('Opening property detail: ${property.title}');
    Get.toNamed(AppRoutes.propertyDetail, arguments: property);
  }

  @override
  void onClose() {
    _searchWorker.dispose();
    searchController.dispose();
    scrollController.dispose();
    AppLogger.info('AllPropertiesController disposed');
    super.onClose();
  }
}
