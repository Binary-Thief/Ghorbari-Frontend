import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';

import '../../../core/constants/colors.dart';
import '../../../core/font/font.dart';
import '../controllers/payment_controller.dart';

class PaymentCheckoutSheet {
  PaymentCheckoutSheet._();

  static void show({
    required String type,
    required String title,
    String? propertyId,
  }) {
    final PaymentController controller = Get.isRegistered<PaymentController>()
        ? Get.find<PaymentController>()
        : Get.put(PaymentController());

    controller.selectedDurationDays.value =
        type == 'featured_boost' ? 7 : 30;

    final List<Map<String, dynamic>> plans = type == 'featured_boost'
        ? <Map<String, dynamic>>[
            {'days': 7, 'price': 500, 'label': '7 Days • ৳500'},
            {'days': 15, 'price': 900, 'label': '15 Days • ৳900'},
            {'days': 30, 'price': 1500, 'label': '30 Days • ৳1,500'},
          ]
        : <Map<String, dynamic>>[
            {'days': 30, 'price': 2000, 'label': '1 Month • ৳2,000'},
            {'days': 90, 'price': 5000, 'label': '3 Months • ৳5,000'},
            {'days': 365, 'price': 15000, 'label': '1 Year • ৳15,000'},
          ];

    Get.bottomSheet(
      Container(
        padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
        decoration: BoxDecoration(
          color: AppColor.whiteColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: AppColor.gray200,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                title,
                style: AppFont.style(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColor.brandNavy,
                ),
              ),
              SizedBox(height: 12.h),
              Text(
                'Select Plan',
                style: AppFont.style(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColor.gray500,
                ),
              ),
              SizedBox(height: 8.h),
              Obx(
                () => Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: plans.map((plan) {
                    final bool selected =
                        controller.selectedDurationDays.value == plan['days'];
                    return ChoiceChip(
                      label: Text(plan['label'] as String),
                      selected: selected,
                      selectedColor: AppColor.authGreenLight,
                      onSelected: (_) => controller.selectedDurationDays.value =
                          plan['days'] as int,
                    );
                  }).toList(),
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                'Payment Method',
                style: AppFont.style(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColor.gray500,
                ),
              ),
              SizedBox(height: 8.h),
              Obx(
                () => Row(
                  children: ['bkash', 'nagad', 'card'].map((m) {
                    final bool selected = controller.selectedMethod.value == m;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: m == 'card' ? 0 : 8.w),
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: selected
                                ? AppColor.authGreenLight
                                : AppColor.whiteColor,
                            side: BorderSide(
                              color: selected
                                  ? AppColor.authGreen
                                  : AppColor.gray200,
                            ),
                          ),
                          onPressed: () => controller.selectedMethod.value = m,
                          child: Text(
                            m.toUpperCase(),
                            style: AppFont.style(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColor.brandNavy,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              SizedBox(height: 14.h),
              Obx(
                () => Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Text('Instant Demo'),
                        selected:
                            controller.selectedMode.value == 'instant_demo',
                        onSelected: (_) =>
                            controller.selectedMode.value = 'instant_demo',
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: ChoiceChip(
                        label: const Text('Manual TrxID'),
                        selected: controller.selectedMode.value == 'manual_trx',
                        onSelected: (_) =>
                            controller.selectedMode.value = 'manual_trx',
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: controller.accountController,
                decoration: const InputDecoration(
                  labelText: 'bKash / Nagad Number or Card Last 4',
                  border: OutlineInputBorder(),
                ),
              ),
              Obx(
                () => controller.selectedMode.value == 'manual_trx'
                    ? Padding(
                        padding: EdgeInsets.only(top: 10.h),
                        child: TextField(
                          controller: controller.trxIdController,
                          decoration: const InputDecoration(
                            labelText: 'Transaction ID (TrxID)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              SizedBox(height: 18.h),
              SizedBox(
                width: double.infinity,
                height: 48.h,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColor.authGreen,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                  ),
                  onPressed: () async {
                    final ok = await controller.submitPayment(
                      type: type,
                      propertyId: propertyId,
                    );
                    if (ok && (Get.isBottomSheetOpen ?? false)) {
                      Get.back();
                    }
                  },
                  child: Text(
                    'Confirm & Pay',
                    style: AppFont.style(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColor.whiteColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  static void showHistory() {
    final PaymentController controller = Get.isRegistered<PaymentController>()
        ? Get.find<PaymentController>()
        : Get.put(PaymentController());
    controller.fetchHistory();

    Get.bottomSheet(
      Container(
        height: 420.h,
        padding: EdgeInsets.all(20.r),
        decoration: BoxDecoration(
          color: AppColor.whiteColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'My Payments',
              style: AppFont.style(
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                color: AppColor.brandNavy,
              ),
            ),
            SizedBox(height: 12.h),
            Expanded(
              child: Obx(() {
                if (controller.isLoadingHistory.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (controller.payments.isEmpty) {
                  return const Center(child: Text('No payments yet.'));
                }
                return ListView.separated(
                  itemCount: controller.payments.length,
                  separatorBuilder: (_, _) => const Divider(),
                  itemBuilder: (_, index) {
                    final p = controller.payments[index];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('${p['type']} • ৳${p['amount']}'),
                      subtitle: Text(
                        '${p['method']?.toString().toUpperCase()} • ${p['transactionId']}',
                      ),
                      trailing: Chip(
                        label: Text(p['status']?.toString() ?? 'completed'),
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
