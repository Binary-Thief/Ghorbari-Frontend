import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/logger/app_logger.dart';
import '../../home/controllers/home_controller.dart';
import '../../home/models/property_model.dart';

class SellController extends GetxController {
  static const int maxPhotos = 8;
  static const int maxFileSizeBytes = 10 * 1024 * 1024; // 10 MB

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final ImagePicker _imagePicker = ImagePicker();

  // Basic info & pricing
  late final TextEditingController titleController;
  late final TextEditingController priceController;
  late final TextEditingController advanceDepositController;
  late final TextEditingController serviceChargeController;
  late final TextEditingController cityController;
  late final TextEditingController locationController;

  // Specifications
  late final TextEditingController areaController;
  late final TextEditingController bedsController;
  late final TextEditingController bathsController;
  late final TextEditingController balconiesController;
  late final TextEditingController floorLevelController;
  late final TextEditingController roadWidthController;
  late final TextEditingController descriptionController;

  // Contact
  late final TextEditingController contactNameController;
  late final TextEditingController contactPhoneController;
  late final TextEditingController whatsappController;

  // Reactive selections
  final RxList<File> selectedImages = <File>[].obs;
  final RxString selectedPurpose = 'For Sale'.obs;
  final RxString selectedType = 'Apartment'.obs;
  final RxBool isNegotiable = false.obs;
  final RxString selectedAreaUnit = 'Sq-ft'.obs;
  final RxString selectedFacing = 'South'.obs;
  final RxString selectedFurnishing = 'Unfurnished'.obs;
  final RxString selectedCompletionStatus = 'Ready to Move'.obs;
  final RxString selectedListedBy = 'Owner'.obs;
  final RxList<String> selectedFeatures = <String>[].obs;
  final RxBool isSubmitting = false.obs;
  final RxnString editingPropertyId = RxnString();

  bool get isEditMode => editingPropertyId.value != null;

  final List<Map<String, String>> purposeOptions = const [
    {'key': 'For Sale', 'labelKey': AppStrings.forSale},
    {'key': 'For Rent', 'labelKey': AppStrings.forRent},
  ];

  final List<Map<String, dynamic>> typeOptions = const [
    {
      'key': 'Apartment',
      'labelKey': AppStrings.apartment,
      'icon': Icons.apartment_rounded,
    },
    {
      'key': 'House',
      'labelKey': AppStrings.house,
      'icon': Icons.home_outlined,
    },
    {
      'key': 'Duplex',
      'labelKey': AppStrings.duplex,
      'icon': Icons.holiday_village_outlined,
    },
    {
      'key': 'Plot',
      'labelKey': AppStrings.plot,
      'icon': Icons.crop_square_rounded,
    },
    {
      'key': 'Land',
      'labelKey': AppStrings.land,
      'icon': Icons.landscape_outlined,
    },
    {
      'key': 'Commercial',
      'labelKey': AppStrings.commercial,
      'icon': Icons.business_outlined,
    },
  ];

  final List<String> areaUnits = const ['Sq-ft', 'Katha', 'Decimal', 'Bigha'];
  final List<String> facingOptions = const ['South', 'North', 'East', 'West'];

  final List<Map<String, String>> furnishingOptions = const [
    {'key': 'Unfurnished', 'labelKey': AppStrings.unfurnished},
    {'key': 'Semi-Furnished', 'labelKey': AppStrings.semiFurnished},
    {'key': 'Furnished', 'labelKey': AppStrings.furnished},
  ];

  final List<Map<String, String>> completionOptions = const [
    {'key': 'Ready to Move', 'labelKey': AppStrings.readyToMove},
    {'key': 'Under Construction', 'labelKey': AppStrings.underConstruction},
  ];

  final List<Map<String, String>> listedByOptions = const [
    {'key': 'Owner', 'labelKey': AppStrings.owner},
    {'key': 'Agent', 'labelKey': AppStrings.agent},
    {'key': 'Developer', 'labelKey': AppStrings.developer},
  ];

  final List<Map<String, String>> featureOptions = const [
    {'key': 'Parking', 'labelKey': AppStrings.parking},
    {'key': 'Lift', 'labelKey': AppStrings.lift},
    {'key': 'Gas Connection', 'labelKey': AppStrings.gasConnection},
    {'key': 'Generator Backup', 'labelKey': AppStrings.generatorBackup},
    {'key': 'Security', 'labelKey': AppStrings.security},
    {'key': 'Gated Community', 'labelKey': AppStrings.gatedCommunity},
    {'key': 'Air Condition', 'labelKey': AppStrings.airCondition},
    {'key': 'Garden', 'labelKey': AppStrings.garden},
    {'key': 'Rooftop Access', 'labelKey': AppStrings.rooftopAccess},
    {'key': 'Fire Safety', 'labelKey': AppStrings.fireSafety},
  ];

  bool get isLandOrPlot =>
      selectedType.value == 'Plot' || selectedType.value == 'Land';

  bool get isRent => selectedPurpose.value == 'For Rent';

  @override
  void onInit() {
    super.onInit();
    titleController = TextEditingController();
    priceController = TextEditingController();
    advanceDepositController = TextEditingController();
    serviceChargeController = TextEditingController();
    cityController = TextEditingController();
    locationController = TextEditingController();
    areaController = TextEditingController();
    bedsController = TextEditingController();
    bathsController = TextEditingController();
    balconiesController = TextEditingController();
    floorLevelController = TextEditingController();
    roadWidthController = TextEditingController();
    descriptionController = TextEditingController();
    contactNameController = TextEditingController();
    contactPhoneController = TextEditingController();
    whatsappController = TextEditingController();

    final args = Get.arguments;
    if (args is PropertyModel) {
      loadForEdit(args);
    }
    AppLogger.info('SellController initialized');
  }

  void loadForEdit(PropertyModel property) {
    editingPropertyId.value = property.id;
    selectedPurpose.value = property.purpose;
    selectedType.value = property.type;
    titleController.text = property.title;
    priceController.text = property.price.round().toString();
    locationController.text = property.location;
    areaController.text = property.sqft.toString();
    bedsController.text = property.beds.toString();
    bathsController.text = property.baths.toString();
    floorLevelController.text = property.floorLevel;
    descriptionController.text = property.description;
    selectedFeatures.assignAll(property.features);
    contactNameController.text = property.agentName;
    contactPhoneController.text = property.agentPhone;
    whatsappController.text = property.agentWhatsApp;
  }

  void selectPurpose(String purpose) {
    selectedPurpose.value = purpose;
  }

  void selectType(String type) {
    selectedType.value = type;
    if (type == 'Plot' || type == 'Land') {
      if (selectedAreaUnit.value == 'Sq-ft') {
        selectedAreaUnit.value = 'Katha';
      }
    } else {
      selectedAreaUnit.value = 'Sq-ft';
    }
  }

  void toggleNegotiable(bool value) {
    isNegotiable.value = value;
  }

  void selectAreaUnit(String unit) {
    selectedAreaUnit.value = unit;
  }

  void selectFacing(String facing) {
    selectedFacing.value = facing;
  }

  void selectFurnishing(String furnishing) {
    selectedFurnishing.value = furnishing;
  }

  void selectCompletionStatus(String status) {
    selectedCompletionStatus.value = status;
  }

  void selectListedBy(String role) {
    selectedListedBy.value = role;
  }

  void toggleFeature(String feature) {
    if (selectedFeatures.contains(feature)) {
      selectedFeatures.remove(feature);
    } else {
      selectedFeatures.add(feature);
    }
  }

  Future<void> pickImagesFromGallery() async {
    if (selectedImages.length >= maxPhotos) {
      EasyLoading.showInfo(AppStrings.maxPhotosReached.tr);
      return;
    }

    try {
      final List<XFile> picked = await _imagePicker.pickMultiImage(
        imageQuality: 82,
      );
      if (picked.isEmpty) return;
      await _addValidatedImages(picked);
    } catch (e, stackTrace) {
      AppLogger.error('Gallery image picker error', e, stackTrace);
      EasyLoading.showError(AppStrings.somethingWentWrong.tr);
    }
  }

  Future<void> pickImageFromCamera() async {
    if (selectedImages.length >= maxPhotos) {
      EasyLoading.showInfo(AppStrings.maxPhotosReached.tr);
      return;
    }

    try {
      final XFile? picked = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 82,
      );
      if (picked == null) return;
      await _addValidatedImages([picked]);
    } catch (e, stackTrace) {
      AppLogger.error('Camera image picker error', e, stackTrace);
      EasyLoading.showError(AppStrings.somethingWentWrong.tr);
    }
  }

  Future<void> _addValidatedImages(List<XFile> files) async {
    for (final xFile in files) {
      if (selectedImages.length >= maxPhotos) {
        EasyLoading.showInfo(AppStrings.maxPhotosReached.tr);
        break;
      }
      final File file = File(xFile.path);
      if (!await file.exists()) continue;

      final int size = await file.length();
      if (size > maxFileSizeBytes) {
        EasyLoading.showError(AppStrings.imageTooLarge.tr);
        continue;
      }
      selectedImages.add(file);
    }
    AppLogger.info('Selected property images count: ${selectedImages.length}');
  }

  void removeImage(int index) {
    if (index < 0 || index >= selectedImages.length) return;
    selectedImages.removeAt(index);
  }

  void setAsCover(int index) {
    if (index <= 0 || index >= selectedImages.length) return;
    final File chosen = selectedImages.removeAt(index);
    selectedImages.insert(0, chosen);
  }

  Future<void> submitListing() async {
    if (isSubmitting.value) return;

    if (selectedImages.isEmpty && !isEditMode) {
      EasyLoading.showInfo(AppStrings.addAtLeastOnePhoto.tr);
      return;
    }

    if (!(formKey.currentState?.validate() ?? false)) return;

    isSubmitting.value = true;
    AppLogger.info('Submitting new property listing: ${titleController.text}');
    EasyLoading.show(status: AppStrings.loading.tr);

    try {
      final String fullLocation = cityController.text.trim().isNotEmpty
          ? '${locationController.text.trim()}, ${cityController.text.trim()}'
          : locationController.text.trim();

      final Map<String, String> fields = {
        'purpose': isRent ? 'rent' : 'sale',
        'type': selectedType.value,
        'title': titleController.text.trim(),
        'price': priceController.text.trim(),
        'isNegotiable': isNegotiable.value.toString(),
        'city': cityController.text.trim(),
        'location': fullLocation,
        'area': areaController.text.trim(),
        'areaUnit': selectedAreaUnit.value,
        'facing': selectedFacing.value,
        'description': descriptionController.text.trim(),
        'features': selectedFeatures.join(','),
        'listedBy': selectedListedBy.value,
        'contactName': contactNameController.text.trim(),
        'contactPhone': contactPhoneController.text.trim(),
        'whatsappNumber': whatsappController.text.trim().isNotEmpty
            ? whatsappController.text.trim()
            : contactPhoneController.text.trim(),
        if (isRent && advanceDepositController.text.trim().isNotEmpty)
          'advanceDeposit': advanceDepositController.text.trim(),
        if (isRent && serviceChargeController.text.trim().isNotEmpty)
          'serviceCharge': serviceChargeController.text.trim(),
        if (!isLandOrPlot) ...{
          'beds': bedsController.text.trim(),
          'baths': bathsController.text.trim(),
          'balconies': balconiesController.text.trim(),
          'floorLevel': floorLevelController.text.trim(),
          'furnishing': selectedFurnishing.value,
          'completionStatus': selectedCompletionStatus.value,
        },
        if (isLandOrPlot && roadWidthController.text.trim().isNotEmpty)
          'roadWidth': roadWidthController.text.trim(),
      };

      final List<MapEntry<String, File>> fileParts = selectedImages
          .map((file) => MapEntry('images', file))
          .toList();

      final ApiResponse response = isEditMode
          ? (fileParts.isNotEmpty
                ? await ApiClient.instance.patchMultipart(
                    endpoint: ApiEndpoint.propertyDetail(
                      editingPropertyId.value!,
                    ),
                    fields: fields,
                    files: fileParts,
                    debugTitle: 'Edit Property Listing',
                  )
                : await ApiClient.instance.patchData(
                    endpoint: ApiEndpoint.propertyDetail(
                      editingPropertyId.value!,
                    ),
                    body: fields,
                    debugTitle: 'Edit Property Listing',
                  ))
          : await ApiClient.instance.postMultipart(
              endpoint: ApiEndpoint.properties,
              fields: fields,
              files: fileParts,
              debugTitle: 'Create Property Listing',
            );

      if (response.success) {
        final PropertyModel? created = _parseCreatedProperty(response.data);
        if (created != null && Get.isRegistered<HomeController>()) {
          Get.find<HomeController>().featuredProperties.insert(0, created);
        }
        AppLogger.success('New property listed: ${titleController.text.trim()}');
        EasyLoading.dismiss();
        EasyLoading.showSuccess(AppStrings.listingSubmittedSuccess.tr);
        _resetForm();
      } else {
        AppLogger.error(
          'Create listing failed (${response.statusCode}): ${response.message}',
        );
        EasyLoading.dismiss();
        EasyLoading.showError(
          response.message.isNotEmpty
              ? response.message
              : AppStrings.somethingWentWrong.tr,
        );
      }
    } catch (e, stackTrace) {
      AppLogger.error('Unexpected error creating listing', e, stackTrace);
      EasyLoading.dismiss();
      EasyLoading.showError(AppStrings.somethingWentWrong.tr);
    } finally {
      isSubmitting.value = false;
    }
  }

  PropertyModel? _parseCreatedProperty(dynamic data) {
    if (data is Map<String, dynamic>) {
      final dynamic inner = data['data'] ??
          (data['result'] is Map ? data['result']['data'] : null) ??
          data['property'] ??
          data;
      if (inner is Map<String, dynamic> &&
          (inner['id'] != null || inner['_id'] != null)) {
        return PropertyModel.fromJson(inner);
      }
    }
    return null;
  }

  void _resetForm() {
    selectedImages.clear();
    selectedPurpose.value = 'For Sale';
    selectedType.value = 'Apartment';
    isNegotiable.value = false;
    selectedAreaUnit.value = 'Sq-ft';
    selectedFacing.value = 'South';
    selectedFurnishing.value = 'Unfurnished';
    selectedCompletionStatus.value = 'Ready to Move';
    selectedListedBy.value = 'Owner';
    selectedFeatures.clear();

    titleController.clear();
    priceController.clear();
    advanceDepositController.clear();
    serviceChargeController.clear();
    cityController.clear();
    locationController.clear();
    areaController.clear();
    bedsController.clear();
    bathsController.clear();
    balconiesController.clear();
    floorLevelController.clear();
    roadWidthController.clear();
    descriptionController.clear();
    contactNameController.clear();
    contactPhoneController.clear();
    whatsappController.clear();
  }

  @override
  void onClose() {
    titleController.dispose();
    priceController.dispose();
    advanceDepositController.dispose();
    serviceChargeController.dispose();
    cityController.dispose();
    locationController.dispose();
    areaController.dispose();
    bedsController.dispose();
    bathsController.dispose();
    balconiesController.dispose();
    floorLevelController.dispose();
    roadWidthController.dispose();
    descriptionController.dispose();
    contactNameController.dispose();
    contactPhoneController.dispose();
    whatsappController.dispose();
    AppLogger.info('SellController disposed');
    super.onClose();
  }
}
