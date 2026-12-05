import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../../features/routes/app_routes.dart';
import '../logger/app_logger.dart';
import '../storage/shared_pref.dart';
import 'api_endpoints.dart';

class ApiResponse {
  final bool success;
  final int statusCode;
  final dynamic data;
  final String message;

  ApiResponse({
    required this.success,
    required this.statusCode,
    this.data,
    this.message = '',
  });
}

class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

  final http.Client _client = http.Client();

  final Duration timeout = Duration(seconds: 30);
  final Duration uploadTimeout = Duration(minutes: 5);

  bool _isLoggingOut = false;
  Completer<bool>? _refreshCompleter;

  /// System health check (GET /health)
  Future<ApiResponse> checkHealth() {
    return getData(
      endpoint: ApiEndpoint.health,
      withToken: false,
      debugTitle: 'System Health Check',
    );
  }

  /// Rotate access + refresh token pair (POST /auth/refresh)
  Future<bool> refreshAccessToken() async {
    final String currentRefresh = AppSharedPref.refresh.trim();
    if (currentRefresh.isEmpty) return false;

    if (_refreshCompleter != null) {
      return _refreshCompleter!.future;
    }

    _refreshCompleter = Completer<bool>();
    try {
      final response = await _client
          .post(
            _uri(ApiEndpoint.refreshToken, null),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({'refreshToken': currentRefresh}),
          )
          .timeout(timeout);

      final dynamic data = _decode(response.body);
      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          data is Map<String, dynamic>) {
        final dynamic inner = data['data'] is Map ? data['data'] : data;
        final dynamic tokenObj = inner is Map
            ? (inner['token'] ?? inner['tokens'] ?? inner)
            : null;
        final String newAccess = tokenObj is Map
            ? '${tokenObj['accessToken'] ?? ''}'.trim()
            : '';
        final String newRefresh = tokenObj is Map
            ? '${tokenObj['refreshToken'] ?? ''}'.trim()
            : '';

        if (newAccess.isNotEmpty) {
          await AppSharedPref.updateTokens(
            access: newAccess,
            refresh: newRefresh.isNotEmpty ? newRefresh : null,
          );
          AppLogger.success('Access token refreshed successfully');
          _refreshCompleter!.complete(true);
          return true;
        }
      }

      AppLogger.warning('Token refresh failed (${response.statusCode})');
      _refreshCompleter!.complete(false);
      return false;
    } catch (e) {
      AppLogger.error('Token refresh exception', e);
      _refreshCompleter!.complete(false);
      return false;
    } finally {
      _refreshCompleter = null;
    }
  }

  Future<http.Response> downloadBytes({
    required String endpoint,
    Map<String, String>? headers,
    bool withToken = true,
    String? debugTitle,
  }) async {
    try {
      final response = await _client
          .get(
            _uri(endpoint, null),
            headers: {
              'Accept': '*/*',
              if (withToken && AppSharedPref.bearerToken.isNotEmpty)
                'Authorization': AppSharedPref.bearerToken,
              ...?headers,
            },
          )
          .timeout(Duration(minutes: 2));
      AppLogger.debug(
        '[$debugTitle] download → ${response.statusCode} (${response.bodyBytes.length} bytes)',
      );
      return response;
    } catch (error) {
      AppLogger.apiError(
        endpoint: endpoint,
        error: error.toString(),
        title: debugTitle,
      );
      rethrow;
    }
  }

  Future<ApiResponse> getData({
    required String endpoint,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    bool withToken = true,
    String? debugTitle,
  }) async {
    try {
      final response = await _client
          .get(
            _uri(endpoint, query),
            headers: _headers(headers, withToken: withToken),
          )
          .timeout(timeout);
      return await _handleResponse(response, debugTitle: debugTitle);
    } catch (error) {
      return _handleError(error, debugTitle: debugTitle);
    }
  }

  Future<ApiResponse> postData({
    required String endpoint,
    dynamic body,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    bool withToken = true,
    String? debugTitle,
  }) async {
    try {
      final response = await _client
          .post(
            _uri(endpoint, query),
            headers: _headers(headers, withToken: withToken),
            body: jsonEncode(body ?? {}),
          )
          .timeout(timeout);
      return await _handleResponse(response, debugTitle: debugTitle);
    } catch (error) {
      return _handleError(error, debugTitle: debugTitle);
    }
  }

  Future<ApiResponse> updateData({
    required String endpoint,
    dynamic body,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    bool withToken = true,
    String? debugTitle,
  }) async {
    try {
      final response = await _client
          .put(
            _uri(endpoint, query),
            headers: _headers(headers, withToken: withToken),
            body: jsonEncode(body ?? {}),
          )
          .timeout(timeout);
      return await _handleResponse(response, debugTitle: debugTitle);
    } catch (error) {
      return _handleError(error, debugTitle: debugTitle);
    }
  }

  Future<ApiResponse> patchData({
    required String endpoint,
    dynamic body,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    bool withToken = true,
    String? debugTitle,
  }) async {
    try {
      final response = await _client
          .patch(
            _uri(endpoint, query),
            headers: _headers(headers, withToken: withToken),
            body: jsonEncode(body ?? {}),
          )
          .timeout(timeout);
      return await _handleResponse(response, debugTitle: debugTitle);
    } catch (error) {
      return _handleError(error, debugTitle: debugTitle);
    }
  }

  Future<ApiResponse> deleteData({
    required String endpoint,
    dynamic body,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    bool withToken = true,
    String? debugTitle,
  }) async {
    try {
      final response = await _client
          .delete(
            _uri(endpoint, query),
            headers: _headers(headers, withToken: withToken),
            body: body == null ? null : jsonEncode(body),
          )
          .timeout(timeout);
      return await _handleResponse(response, debugTitle: debugTitle);
    } catch (error) {
      return _handleError(error, debugTitle: debugTitle);
    }
  }

  Future<ApiResponse> uploadFile({
    required String endpoint,
    required File file,
    String fileField = 'files',
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    String method = 'POST',
    bool withToken = true,
    String? debugTitle,
  }) async {
    try {
      final request = http.MultipartRequest(method, _uri(endpoint, null));
      request.headers.addAll(_multipartHeaders(headers, withToken: withToken));
      if (body != null) {
        request.fields.addAll(body.map((k, v) => MapEntry(k, v.toString())));
      }
      request.files.add(
        await http.MultipartFile.fromPath(fileField, file.path),
      );
      final response = await http.Response.fromStream(
        await request.send().timeout(uploadTimeout),
      );
      return await _handleResponse(response, debugTitle: debugTitle);
    } catch (error) {
      return _handleError(error, debugTitle: debugTitle);
    }
  }

  Future<ApiResponse> uploadFiles({
    required String endpoint,
    required List<File> files,
    String fileField = 'files',
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    String method = 'POST',
    bool withToken = true,
    String? debugTitle,
  }) async {
    try {
      final request = http.MultipartRequest(method, _uri(endpoint, null));
      request.headers.addAll(_multipartHeaders(headers, withToken: withToken));
      if (body != null) {
        request.fields.addAll(body.map((k, v) => MapEntry(k, v.toString())));
      }
      for (final file in files) {
        request.files.add(
          await http.MultipartFile.fromPath(fileField, file.path),
        );
      }
      final response = await http.Response.fromStream(
        await request.send().timeout(uploadTimeout),
      );
      return await _handleResponse(response, debugTitle: debugTitle);
    } catch (error) {
      return _handleError(error, debugTitle: debugTitle);
    }
  }

  Future<ApiResponse> getMultipart({
    required String endpoint,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    bool withToken = true,
    String? debugTitle,
  }) async {
    try {
      final request = http.MultipartRequest('GET', _uri(endpoint, query));
      request.headers.addAll(_multipartHeaders(headers, withToken: withToken));
      final response = await http.Response.fromStream(
        await request.send().timeout(uploadTimeout),
      );
      return await _handleResponse(response, debugTitle: debugTitle);
    } catch (error) {
      return _handleError(error, debugTitle: debugTitle);
    }
  }

  /// Each entry in [files] is a (fieldName, File) pair.
  /// Each entry in [fileMimeTypes] is a (fieldName, mimeType) pair in the
  /// same order as [files]. e.g. ('mediaUrl', 'video/mp4').
  /// If [fileMimeTypes] is omitted or shorter than [files], the MIME type
  /// is inferred from the file extension automatically.
  Future<ApiResponse> postMultipart({
    required String endpoint,
    Map<String, String>? fields,
    List<MapEntry<String, String>>? stringParts,
    List<MapEntry<String, File>>? files,
    List<MapEntry<String, String>>? fileMimeTypes,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    bool withToken = true,
    String? debugTitle,
  }) async {
    try {
      final request = http.MultipartRequest('POST', _uri(endpoint, query));
      request.headers.addAll(_multipartHeaders(headers, withToken: withToken));
      if (fields != null) request.fields.addAll(fields);
      if (stringParts != null) {
        for (final entry in stringParts) {
          request.files.add(
            http.MultipartFile.fromString(entry.key, entry.value),
          );
        }
      }
      if (files != null) {
        for (int i = 0; i < files.length; i++) {
          final entry = files[i];
          final mimeString = (fileMimeTypes != null && i < fileMimeTypes.length)
              ? fileMimeTypes[i].value
              : null;
          request.files.add(
            await http.MultipartFile.fromPath(
              entry.key,
              entry.value.path,
              contentType: mimeString != null
                  ? MediaType.parse(mimeString)
                  : null,
            ),
          );
        }
      }
      final response = await http.Response.fromStream(
        await request.send().timeout(uploadTimeout),
      );
      return await _handleResponse(response, debugTitle: debugTitle);
    } catch (error) {
      return _handleError(error, debugTitle: debugTitle);
    }
  }

  /// Same MIME-type support as [postMultipart] but uses PATCH.
  Future<ApiResponse> patchMultipart({
    required String endpoint,
    Map<String, String>? fields,
    List<MapEntry<String, String>>? stringParts,
    List<MapEntry<String, File>>? files,
    List<MapEntry<String, String>>? fileMimeTypes,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    bool withToken = true,
    String? debugTitle,
  }) async {
    try {
      final request = http.MultipartRequest('PATCH', _uri(endpoint, query));
      request.headers.addAll(_multipartHeaders(headers, withToken: withToken));
      if (fields != null) request.fields.addAll(fields);
      if (stringParts != null) {
        for (final entry in stringParts) {
          request.files.add(
            http.MultipartFile.fromString(entry.key, entry.value),
          );
        }
      }
      if (files != null) {
        for (int i = 0; i < files.length; i++) {
          final entry = files[i];
          final mimeString = (fileMimeTypes != null && i < fileMimeTypes.length)
              ? fileMimeTypes[i].value
              : null;
          request.files.add(
            await http.MultipartFile.fromPath(
              entry.key,
              entry.value.path,
              contentType: mimeString != null
                  ? MediaType.parse(mimeString)
                  : null,
            ),
          );
        }
      }
      final response = await http.Response.fromStream(
        await request.send().timeout(uploadTimeout),
      );
      return await _handleResponse(response, debugTitle: debugTitle);
    } catch (error) {
      return _handleError(error, debugTitle: debugTitle);
    }
  }

  Future<ApiResponse> updateMultipart({
    required String endpoint,
    Map<String, String>? fields,
    List<MapEntry<String, File>>? files,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    bool withToken = true,
    String? debugTitle,
  }) async {
    try {
      final request = http.MultipartRequest('PUT', _uri(endpoint, query));
      request.headers.addAll(_multipartHeaders(headers, withToken: withToken));
      if (fields != null) request.fields.addAll(fields);
      if (files != null) {
        for (final entry in files) {
          request.files.add(
            await http.MultipartFile.fromPath(entry.key, entry.value.path),
          );
        }
      }
      final response = await http.Response.fromStream(
        await request.send().timeout(uploadTimeout),
      );
      return await _handleResponse(response, debugTitle: debugTitle);
    } catch (error) {
      return _handleError(error, debugTitle: debugTitle);
    }
  }

  Future<ApiResponse> deleteMultipart({
    required String endpoint,
    Map<String, String>? fields,
    List<MapEntry<String, File>>? files,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    bool withToken = true,
    String? debugTitle,
  }) async {
    try {
      final request = http.MultipartRequest('DELETE', _uri(endpoint, query));
      request.headers.addAll(_multipartHeaders(headers, withToken: withToken));
      if (fields != null) request.fields.addAll(fields);
      if (files != null) {
        for (final entry in files) {
          request.files.add(
            await http.MultipartFile.fromPath(entry.key, entry.value.path),
          );
        }
      }
      final response = await http.Response.fromStream(
        await request.send().timeout(uploadTimeout),
      );
      return await _handleResponse(response, debugTitle: debugTitle);
    } catch (error) {
      return _handleError(error, debugTitle: debugTitle);
    }
  }

  Uri _uri(String endpoint, Map<String, dynamic>? query) {
    final url = endpoint.startsWith('http')
        ? endpoint
        : '${ApiEndpoint.baseUrl}$endpoint';
    final uri = Uri.parse(url);
    if (query == null || query.isEmpty) return uri;
    return uri.replace(
      queryParameters: query.map((k, v) => MapEntry(k, v.toString())),
    );
  }

  Map<String, String> _headers(
    Map<String, String>? headers, {
    bool withToken = true,
  }) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (withToken && AppSharedPref.bearerToken.isNotEmpty)
        'Authorization': AppSharedPref.bearerToken,
      ...?headers,
    };
  }

  Map<String, String> _multipartHeaders(
    Map<String, String>? headers, {
    bool withToken = true,
  }) {
    return {
      'Accept': 'application/json',
      if (withToken && AppSharedPref.bearerToken.isNotEmpty)
        'Authorization': AppSharedPref.bearerToken,
      ...?headers,
    };
  }

  Future<ApiResponse> _handleResponse(
    http.Response response, {
    String? debugTitle,
  }) async {
    final data = _decode(response.body);
    final message = _message(data);

    if (_isSessionExpired(response.statusCode, message)) {
      final String url = response.request?.url.toString() ?? '';
      final bool isAuthEndpoint =
          url.contains('/auth/login') ||
          url.contains('/auth/register') ||
          url.contains('/auth/refresh') ||
          url.contains('/auth/logout') ||
          url.contains('/auth/verify-email') ||
          url.contains('/auth/forgot-password') ||
          url.contains('/auth/reset-password');

      if (!isAuthEndpoint && response.statusCode == 401) {
        final bool refreshed = await refreshAccessToken();
        if (refreshed) {
          final retried = await _retryRequest(response.request);
          if (retried != null) {
            return _handleResponse(retried, debugTitle: debugTitle);
          }
        }
      }

      if (!isAuthEndpoint) {
        await _handleSessionExpired();
      }
      final apiResponse = ApiResponse(
        success: false,
        statusCode: response.statusCode,
        data: data,
        message: isAuthEndpoint
            ? message
            : 'Session expired. Please login again.',
      );
      AppLogger.apiResponse(
        endpoint: url,
        success: false,
        data: data,
        message: apiResponse.message,
        title: debugTitle,
      );
      return apiResponse;
    }

    final apiResponse = ApiResponse(
      success: response.statusCode >= 200 && response.statusCode < 300,
      statusCode: response.statusCode,
      data: data,
      message: message,
    );
    AppLogger.apiResponse(
      endpoint: response.request?.url.toString() ?? '',
      success: apiResponse.success,
      data: apiResponse.data,
      message: apiResponse.message,
      title: debugTitle,
    );
    return apiResponse;
  }

  dynamic _decode(String body) {
    if (body.trim().isEmpty) return null;
    try {
      return jsonDecode(body);
    } catch (_) {
      return body;
    }
  }

  String _message(dynamic data) {
    if (data is Map) {
      final errors = data['errors'];
      if (errors is List && errors.isNotEmpty) {
        final List<String> messages = [];
        for (final item in errors) {
          String text = '';
          if (item is Map && item['message'] != null) {
            text = item['message'].toString().trim();
          } else if (item != null) {
            text = item.toString().trim();
          }
          if (text.isNotEmpty && !messages.contains(text)) {
            messages.add(text);
          }
        }
        if (messages.isNotEmpty) {
          return messages.join('\n');
        }
      }

      final message = data['message'];
      if (message is List) return message.map((e) => e.toString()).join('\n');
      final String? trimmed = message?.toString().trim();
      if (trimmed != null && trimmed.isNotEmpty) return trimmed;
      return data['error']?.toString() ??
          data['detail']?.toString() ??
          'Something went wrong';
    }
    return 'Something went wrong';
  }

  bool _isSessionExpired(int statusCode, String message) {
    final lower = message.toLowerCase();
    return statusCode == 401 ||
        statusCode == 403 ||
        lower.contains('session expired') ||
        lower.contains('invalid session') ||
        lower.contains('session invalid') ||
        lower.contains('please login') ||
        lower.contains('token expired') ||
        lower.contains('token invalid') ||
        lower.contains('jwt expired') ||
        lower.contains('unauthorized') ||
        lower.contains('not authenticated');
  }

  Future<void> _handleSessionExpired() async {
    if (_isLoggingOut) return;
    _isLoggingOut = true;
    AppLogger.info('Session expired. Please login again.');

    try {
      await AppSharedPref.logout();
    } catch (e) {
      AppLogger.debug('Error during session expiry cleanup: $e');
    } finally {
      AppLogger.dismiss();
      _isLoggingOut = false;
      Get.offAllNamed(AppRoutes.login);
    }
  }

  ApiResponse _handleError(Object error, {String? debugTitle}) {
    final response = switch (error) {
      TimeoutException() => ApiResponse(
        success: false,
        statusCode: 408,
        message: 'Request timeout',
      ),
      SocketException() => ApiResponse(
        success: false,
        statusCode: -1,
        message: 'No internet connection',
      ),
      _ => ApiResponse(
        success: false,
        statusCode: -1,
        message: error.toString(),
      ),
    };
    AppLogger.apiError(
      endpoint: 'NETWORK ERROR',
      error: response.message,
      title: debugTitle,
    );
    return response;
  }

  Future<http.Response?> _retryRequest(http.BaseRequest? original) async {
    if (original is! http.Request) return null;
    try {
      final retryReq = http.Request(original.method, original.url)
        ..headers.addAll(original.headers)
        ..bodyBytes = original.bodyBytes;
      if (AppSharedPref.bearerToken.isNotEmpty) {
        retryReq.headers['Authorization'] = AppSharedPref.bearerToken;
      }
      final streamed = await _client.send(retryReq).timeout(timeout);
      return await http.Response.fromStream(streamed);
    } catch (e) {
      AppLogger.debug('Retry request after token refresh failed: $e');
      return null;
    }
  }

  void close() => _client.close();
}
