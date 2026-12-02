import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../home/models/property_model.dart';
import '../models/property_filter_model.dart';

class PropertyListResult {
  final bool success;
  final int statusCode;
  final List<PropertyModel> items;
  final bool hasMore;
  final int total;
  final String message;

  const PropertyListResult({
    required this.success,
    required this.statusCode,
    this.items = const [],
    this.hasMore = false,
    this.total = 0,
    this.message = '',
  });
}

class AllPropertiesService {
  final ApiClient _apiClient = ApiClient.instance;

  Future<PropertyListResult> fetchProperties({
    required PropertyFilterModel filter,
    required int page,
    int limit = 10,
  }) async {
    final ApiResponse response = await _apiClient.getData(
      endpoint: ApiEndpoint.properties,
      query: filter.toQueryParams(page: page, limit: limit),
      debugTitle: 'Fetch All Properties (page $page)',
    );

    if (!response.success) {
      return PropertyListResult(
        success: false,
        statusCode: response.statusCode,
        message: response.message,
      );
    }

    final List<dynamic> rawList = _extractList(response.data);
    final List<PropertyModel> items = rawList
        .whereType<Map<String, dynamic>>()
        .map(PropertyModel.fromJson)
        .toList();

    final int total = _extractTotal(response.data, items.length);
    final bool hasMore = _extractHasMore(
      response.data,
      page: page,
      limit: limit,
      fetchedCount: items.length,
    );

    return PropertyListResult(
      success: true,
      statusCode: response.statusCode,
      items: items,
      hasMore: hasMore,
      total: total,
      message: response.message,
    );
  }

  Future<ApiResponse> toggleFavorite(String propertyId) {
    return _apiClient.postData(
      endpoint: ApiEndpoint.toggleFavoriteProperty(propertyId),
      debugTitle: 'Toggle Property Favorite ($propertyId)',
    );
  }

  List<dynamic> _extractList(dynamic data) {
    if (data is List) return data;
    if (data is Map) {
      if (data['data'] is List) return data['data'] as List;
      if (data['properties'] is List) return data['properties'] as List;
      if (data['items'] is List) return data['items'] as List;
      if (data['result'] is Map) {
        final result = data['result'] as Map;
        if (result['data'] is List) return result['data'] as List;
        if (result['properties'] is List) return result['properties'] as List;
        if (result['items'] is List) return result['items'] as List;
      }
    }
    return const [];
  }

  int _extractTotal(dynamic data, int fallback) {
    if (data is Map) {
      final meta = data['meta'] ?? data['pagination'] ?? data['result'];
      if (meta is Map && meta['total'] is num) {
        return (meta['total'] as num).toInt();
      }
      if (data['total'] is num) {
        return (data['total'] as num).toInt();
      }
    }
    return fallback;
  }

  bool _extractHasMore(
    dynamic data, {
    required int page,
    required int limit,
    required int fetchedCount,
  }) {
    if (data is Map) {
      final meta = data['meta'] ?? data['pagination'] ?? data['result'];
      if (meta is Map) {
        if (meta['hasMore'] is bool) return meta['hasMore'] as bool;
        if (meta['totalPages'] is num) {
          return page < (meta['totalPages'] as num).toInt();
        }
      }
      if (data['hasMore'] is bool) return data['hasMore'] as bool;
    }
    return fetchedCount >= limit;
  }
}
