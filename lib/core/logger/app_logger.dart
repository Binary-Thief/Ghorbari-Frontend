import 'dart:developer' as developer;

import 'package:flutter_easyloading/flutter_easyloading.dart';

class AppLogger {
  AppLogger._();

  static void info(String message) {
    developer.log('[INFO] $message', name: 'AppLogger');
  }

  static void success(String message) {
    developer.log('[SUCCESS] $message', name: 'AppLogger');
  }

  static void warning(String message) {
    developer.log('[WARNING] $message', name: 'AppLogger');
  }

  static void error(String message, [dynamic error, StackTrace? stackTrace]) {
    developer.log(
      '[ERROR] $message',
      name: 'AppLogger',
      error: error,
      stackTrace: stackTrace,
    );
  }

  static void debug(String message) {
    developer.log('[DEBUG] $message', name: 'AppLogger');
  }

  static void apiResponse({
    required String endpoint,
    required bool success,
    dynamic data,
    String message = '',
    String? title,
  }) {
    final prefix = title != null && title.isNotEmpty ? '[$title] ' : '';
    final status = success ? 'SUCCESS' : 'FAILED';
    developer.log(
      '$prefix[$status] $endpoint | message: $message | data: $data',
      name: 'AppLogger',
    );
  }

  static void apiError({
    required String endpoint,
    required String error,
    String? title,
  }) {
    final prefix = title != null && title.isNotEmpty ? '[$title] ' : '';
    developer.log(
      '$prefix[API ERROR] $endpoint | $error',
      name: 'AppLogger',
    );
  }

  static void dismiss() {
    EasyLoading.dismiss();
  }
}
