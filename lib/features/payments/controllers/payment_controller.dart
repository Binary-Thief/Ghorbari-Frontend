import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

import '../../../core/logger/app_logger.dart';
import '../services/payment_service.dart';

class PaymentController extends GetxController {
  final RxString selectedMethod = 'bkash'.obs;
  final RxString selectedMode = 'instant_demo'.obs;
  final RxInt selectedDurationDays = 30.obs;
  final RxBool isSubmitting = false.obs;
  final RxBool isLoadingHistory = false.obs;
  final RxList<Map<String, dynamic>> payments = <Map<String, dynamic>>[].obs;

  final TextEditingController accountController = TextEditingController();
  final TextEditingController trxIdController = TextEditingController();

  @override
  void onClose() {
    accountController.dispose();
    trxIdController.dispose();
    super.onClose();
  }

  Future<bool> submitPayment({
    required String type,
    String? propertyId,
  }) async {
    if (isSubmitting.value) return false;
    isSubmitting.value = true;

    AppLogger.info('Submitting $type payment via ${selectedMethod.value}');
    EasyLoading.show(status: 'Processing payment...');

    try {
      final response = await PaymentService.checkout(
        type: type,
        propertyId: propertyId,
        method: selectedMethod.value,
        durationDays: selectedDurationDays.value,
        payerAccount: accountController.text.trim(),
        transactionId: trxIdController.text.trim(),
        mode: selectedMode.value,
      );

      if (response.success) {
        AppLogger.success('Payment submitted: ${response.message}');
        EasyLoading.showSuccess(
          response.message.isNotEmpty ? response.message : 'Payment successful',
        );
        accountController.clear();
        trxIdController.clear();
        await fetchHistory();
        return true;
      } else {
        AppLogger.error('Payment failed: ${response.message}');
        EasyLoading.showError(
          response.message.isNotEmpty ? response.message : 'Payment failed',
        );
        return false;
      }
    } catch (e) {
      AppLogger.error('Payment error: $e');
      EasyLoading.showError('Unable to process payment');
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> fetchHistory() async {
    isLoadingHistory.value = true;
    try {
      final response = await PaymentService.fetchMyPayments();
      if (response.success && response.data is Map<String, dynamic>) {
        final raw = response.data['payments'];
        if (raw is List) {
          payments.assignAll(
            raw.whereType<Map<String, dynamic>>().toList(),
          );
        }
      }
    } catch (e) {
      AppLogger.error('Failed to load payment history: $e');
    } finally {
      isLoadingHistory.value = false;
    }
  }
}
