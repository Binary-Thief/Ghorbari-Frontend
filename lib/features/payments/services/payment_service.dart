import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';

class PaymentService {
  PaymentService._();

  static Future<ApiResponse> checkout({
    required String type,
    required String method,
    required int durationDays,
    String? propertyId,
    String payerAccount = '',
    String? transactionId,
    String mode = 'instant_demo',
  }) {
    final Map<String, dynamic> body = <String, dynamic>{
      'type': type,
      'method': method,
      'durationDays': durationDays,
      'payerAccount': payerAccount,
      'mode': mode,
    };
    if (propertyId != null && propertyId.isNotEmpty) {
      body['propertyId'] = propertyId;
    }
    if (transactionId != null && transactionId.trim().isNotEmpty) {
      body['transactionId'] = transactionId.trim();
    }
    return ApiClient.instance.postData(
      endpoint: ApiEndpoint.paymentCheckout,
      body: body,
      withToken: true,
      debugTitle: 'Payment Checkout',
    );
  }

  static Future<ApiResponse> fetchMyPayments() {
    return ApiClient.instance.getData(
      endpoint: ApiEndpoint.myPayments,
      withToken: true,
      debugTitle: 'Fetch My Payments',
    );
  }

  static Future<ApiResponse> fetchActiveBanners() {
    return ApiClient.instance.getData(
      endpoint: ApiEndpoint.banners,
      withToken: false,
      debugTitle: 'Fetch Active Banners',
    );
  }
}
