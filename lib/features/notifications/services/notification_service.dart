import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../models/notification_model.dart';

class NotificationListResult {
  final bool success;
  final List<NotificationModel> items;
  final int unreadCount;
  final String message;

  const NotificationListResult({
    required this.success,
    this.items = const [],
    this.unreadCount = 0,
    this.message = '',
  });
}

class NotificationService {
  final ApiClient _apiClient = ApiClient.instance;

  Future<NotificationListResult> getNotifications({
    int page = 1,
    int limit = 20,
  }) async {
    final response = await _apiClient.getData(
      endpoint: ApiEndpoint.notifications,
      query: {'page': page, 'limit': limit},
      debugTitle: 'Fetch Notifications',
    );

    if (!response.success) {
      return NotificationListResult(
        success: false,
        message: response.message,
      );
    }

    List<dynamic> rawList = const [];
    int unreadCount = 0;

    if (response.data is List) {
      rawList = response.data as List;
    } else if (response.data is Map) {
      final map = response.data as Map;
      final dynamic inner = map['data'] ?? map;
      if (inner is List) {
        rawList = inner;
      } else if (inner is Map) {
        if (inner['notifications'] is List) {
          rawList = inner['notifications'] as List;
        } else if (inner['items'] is List) {
          rawList = inner['items'] as List;
        } else if (inner['data'] is List) {
          rawList = inner['data'] as List;
        }
        if (inner['unreadCount'] is num) {
          unreadCount = (inner['unreadCount'] as num).toInt();
        }
      }
      if (unreadCount == 0 && map['unreadCount'] is num) {
        unreadCount = (map['unreadCount'] as num).toInt();
      }
    }

    final items = rawList
        .whereType<Map<String, dynamic>>()
        .map(NotificationModel.fromJson)
        .toList();

    return NotificationListResult(
      success: true,
      items: items,
      unreadCount: unreadCount,
      message: response.message,
    );
  }

  Future<ApiResponse> markAsRead(String id) {
    return _apiClient.patchData(
      endpoint: ApiEndpoint.markNotificationRead(id),
      debugTitle: 'Mark Notification Read ($id)',
    );
  }

  Future<ApiResponse> markAllAsRead() {
    return _apiClient.patchData(
      endpoint: ApiEndpoint.markAllNotificationsRead,
      debugTitle: 'Mark All Notifications Read',
    );
  }
}
