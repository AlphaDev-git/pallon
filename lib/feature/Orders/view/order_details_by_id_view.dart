import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controller/order_details_controller.dart';
import '../widget/order_details_widget.dart';

class OrderDetailsByIdView extends StatefulWidget {
  final String orderId;
  const OrderDetailsByIdView({super.key, required this.orderId});

  @override
  State<OrderDetailsByIdView> createState() => _OrderDetailsByIdViewState();
}

class _OrderDetailsByIdViewState extends State<OrderDetailsByIdView> {
  late final OrderDetailsController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<OrderDetailsController>()
        ? Get.find<OrderDetailsController>()
        : Get.put(OrderDetailsController());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.fetchOrder(context, widget.orderId);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.orderId.trim().isEmpty) {
      return Scaffold(
        body: Center(child: Text("No items found.".tr)),
      );
    }
    return Obx(() {
      if (_controller.isLoading.value) {
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      }

      if (_controller.lastError.value.isNotEmpty) {
        return Scaffold(
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_controller.lastError.value, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => _controller.fetchOrder(context, widget.orderId),
                  child: Text("Retry".tr),
                ),
              ],
            ),
          ),
        );
      }

      final order = _controller.order.value;
      if (order == null) {
        return Scaffold(
          body: Center(child: Text("No items found.".tr)),
        );
      }

      return OrderDetailsWidget(order);
    });
  }
}
