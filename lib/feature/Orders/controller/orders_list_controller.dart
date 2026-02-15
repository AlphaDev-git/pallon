import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../models/order_model.dart';
import '../../../models/req_data_model.dart';
import '../../../models/user_model.dart';
import '../../MainScreen/function/main_function.dart';

final FirebaseFirestore _ordersFirestore = FirebaseFirestore.instance;

class OrdersListController extends GetxController {
  final RxList<OrderModel> orders = <OrderModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString lastError = ''.obs;

  Future<void> fetchOrders() async {
    isLoading.value = true;
    lastError.value = '';
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid ?? '';

      UserModel? user;
      if (uid.isNotEmpty) {
        user = await GetUserData(uid);
      }

      final userType = (user?.type ?? '').toLowerCase();
      final isClient = userType == 'client';

      Query<Map<String, dynamic>> query = _ordersFirestore
          .collection('req')
          .where('jobOrderNumber', isGreaterThan: '')
          .orderBy('jobOrderNumber');

      if (isClient && uid.isNotEmpty) {
        query = query.where('createby', isEqualTo: uid);
      }

      final snap = await query.get();
      final docs = snap.docs;

      final List<OrderModel> result = docs.map((doc) {
        final req = _reqFromDoc(doc);
        return OrderModel()..req = req;
      }).where((order) {
        final status = (order.req?.status ?? '').toLowerCase().trim();
        return status != 'reject';
      }).toList();

      orders.assignAll(result);

      final ids = result.map((o) => o.req?.doc ?? '').where((id) => id.isNotEmpty).toList();
      debugPrint('fetchOrders: count=${ids.length} ids=${ids.take(3).toList()}');
    } catch (e) {
      lastError.value = e.toString();
      debugPrint('fetchOrders: failed: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void upsertOrder(OrderModel updated) {
    final id = updated.req?.doc ?? '';
    if (id.isEmpty) return;
    final idx = orders.indexWhere((o) => o.req?.doc == id);
    if (idx >= 0) {
      orders[idx] = updated;
    } else {
      orders.insert(0, updated);
    }
    orders.refresh();
    debugPrint('upsertOrder: id=$id listCount=${orders.length}');
  }

  void removeOrder(String id) {
    orders.removeWhere((o) => o.req?.doc == id);
    orders.refresh();
    debugPrint('removeOrder: id=$id listCount=${orders.length}');
  }
}

ReqDataModel _reqFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
  final data = doc.data() ?? {};
  final req = ReqDataModel(
    doc: doc.id,
    name: (data['name'] ?? "").toString(),
    fees: (data['fees'] ?? "0").toString(),
    total: (data['total'] ?? "0").toString(),
    des: [],
    item: [],
    float: (data['float'] ?? "").toString(),
    address: (data['address'] ?? "").toString(),
    date: ReqDataModel.normalizeDate(data['date']),
    hour: (data['hour'] ?? "").toString(),
    phone: (data['phone'] ?? "").toString(),
    createby: (data['createby'] ?? "").toString(),
    createname: (data['createname'] ?? "").toString(),
    deposite: (data['deposit'] ?? data['deposite'] ?? "0").toString(),
    design: (data['desgin'] ?? data['design'] ?? "").toString(),
    notes: (data['notes'] ?? "").toString(),
    ownerOfevent: (data['ownerofevent'] ?? "").toString(),
    status: (data['status'] ?? "").toString(),
    typeby: (data['typeCreate'] ?? "").toString(),
    typeOfBuilding: (data['typeofbuilding'] ?? "").toString(),
    typeOfEvent: (data['typeofevent'] ?? "").toString(),
    branch: (data['branch'] ?? "").toString(),
    typebank: (data['banktype'] ?? "").toString(),
    invoiceNumber: (data['invoiceNumber'] ?? data['invoice_number'] ?? "").toString(),
    eventName: (data['eventName'] ?? data['event_name'] ?? "").toString(),
    requestDate: ReqDataModel.normalizeDate(data['requestDate'] ?? data['request_date']),
    createdAt: ReqDataModel.normalizeDate(data['createdAt']),
  );

  req.orderNumber = (data['orderNumber'] ?? "").toString().trim();
  req.jobOrderNumber = (data['jobOrderNumber'] ?? "").toString().trim();
  req.task = (data['task'] ?? "").toString().trim();

  return req;
}
