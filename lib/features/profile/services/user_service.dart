import 'dart:io';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../home/models/property_model.dart';

class UserService {
  final ApiClient _apiClient = ApiClient.instance;

  Future<ApiResponse> getProfile() {
    return _apiClient.getData(
      endpoint: ApiEndpoint.userMe,
      debugTitle: 'Get User Profile',
    );
  }

  Future<ApiResponse> updateProfile({
    String? fullName,
    String? phone,
    String? language,
    File? photo,
  }) {
    final Map<String, String> fields = {
      if (fullName != null && fullName.trim().isNotEmpty)
        'fullName': fullName.trim(),
      if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
      if (language != null && language.trim().isNotEmpty)
        'language': language.trim(),
    };

    if (photo != null) {
      return _apiClient.patchMultipart(
        endpoint: ApiEndpoint.userMe,
        fields: fields,
        files: [MapEntry('profilePhoto', photo)],
        debugTitle: 'Update User Profile (Multipart)',
      );
    }

    return _apiClient.patchData(
      endpoint: ApiEndpoint.userMe,
      body: fields,
      debugTitle: 'Update User Profile',
    );
  }

  Future<ApiResponse> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return _apiClient.patchData(
      endpoint: ApiEndpoint.userMePassword,
      body: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      },
      debugTitle: 'Change Password',
    );
  }

  Future<List<PropertyModel>> getMyProperties({
    int page = 1,
    int limit = 20,
  }) async {
    final response = await _apiClient.getData(
      endpoint: ApiEndpoint.userMeProperties,
      query: {'page': page, 'limit': limit},
      debugTitle: 'Get My Properties',
    );
    if (!response.success) return const [];
    return _extractProperties(response.data);
  }

  Future<List<PropertyModel>> getMyFavorites({
    int page = 1,
    int limit = 20,
  }) async {
    final response = await _apiClient.getData(
      endpoint: ApiEndpoint.userMeFavorites,
      query: {'page': page, 'limit': limit},
      debugTitle: 'Get My Favorites',
    );
    if (!response.success) return const [];
    return _extractProperties(response.data);
  }

  Future<ApiResponse> deleteProperty(String propertyId) {
    return _apiClient.deleteData(
      endpoint: ApiEndpoint.propertyDetail(propertyId),
      debugTitle: 'Delete My Property ($propertyId)',
    );
  }

  Future<ApiResponse> toggleFavorite(String propertyId) {
    return _apiClient.postData(
      endpoint: ApiEndpoint.toggleFavoriteProperty(propertyId),
      debugTitle: 'Toggle Favorite ($propertyId)',
    );
  }

  List<PropertyModel> _extractProperties(dynamic data) {
    List<dynamic> list = const [];
    if (data is List) {
      list = data;
    } else if (data is Map) {
      if (data['data'] is List) {
        list = data['data'] as List;
      } else if (data['properties'] is List) {
        list = data['properties'] as List;
      } else if (data['favorites'] is List) {
        list = data['favorites'] as List;
      } else if (data['result'] is Map && data['result']['data'] is List) {
        list = data['result']['data'] as List;
      }
    }
    return list
        .whereType<Map<String, dynamic>>()
        .map(PropertyModel.fromJson)
        .toList();
  }
}
