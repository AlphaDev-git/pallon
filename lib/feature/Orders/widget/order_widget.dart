import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'custom_list_orders.dart';
import '../controller/orders_list_controller.dart';
import '../../../models/req_data_model.dart';
import 'package:pallon_lastversion/Core/Utils/nav_utils.dart';


class OrderWidget extends StatefulWidget{
  @override
  State<StatefulWidget> createState() {
    return _OrderWidget();
  }
}

class _OrderWidget extends State<OrderWidget>{
  late final OrdersListController _controller;

  Future<bool> _handleBack() async {
    final popped = await safeBack();
    if (!popped) {
      debugPrint('OrderWidget: no back stack, navigating to /home');
      Get.offAllNamed('/home');
    }
    return popped;
  }

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<OrdersListController>()
        ? Get.find<OrdersListController>()
        : Get.put(OrdersListController());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.fetchOrders();
    });
  }
  @override
  Widget build(BuildContext context) {
    List<ReqDataModel> _asReqList() {
      return _controller.orders
          .map((o) => o.req)
          .whereType<ReqDataModel>()
          .toList();
    }

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
          backgroundColor: const Color(0xFF07933E),
          title: Text("order".tr,style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold),),
        leading: IconButton(onPressed: (){
          _handleBack();
        }, icon: Icon(Icons.arrow_back,color: Colors.white,)),
      ),
      body: Obx(() {
        if (_controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (_controller.lastError.value.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_controller.lastError.value, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _controller.fetchOrders,
                  child: Text("Retry".tr),
                ),
              ],
            ),
          );
        }

        return CustomListOrders(context, _asReqList());
      }),
    );
  }
}
