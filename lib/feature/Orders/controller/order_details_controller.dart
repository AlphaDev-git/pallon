import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../models/order_model.dart';
import '../function/order_function.dart';

class OrderDetailsController extends GetxController {
  final Rxn<OrderModel> order = Rxn<OrderModel>();
  final RxBool isLoading = false.obs;
  final RxString lastError = ''.obs;

  Future<void> fetchOrder(BuildContext context, String orderId) async {
    if (orderId.trim().isEmpty) return;
    isLoading.value = true;
    lastError.value = '';
    debugPrint('OrderDetailsController: fetchOrder $orderId');
    try {
      final result = await getOrderByReqId(context, orderId);
      order.value = result;
    } catch (e) {
      lastError.value = e.toString();
      debugPrint('OrderDetailsController: failed: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
