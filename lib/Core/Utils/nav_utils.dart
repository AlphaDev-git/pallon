import 'package:flutter/material.dart';
import 'package:get/get.dart';

Future<bool> safeBack({dynamic result}) async {
  try {
    final ctx = Get.context;
    if (ctx != null) {
      debugPrint('safeBack: using root navigator maybePop');
      return Navigator.of(ctx, rootNavigator: true).maybePop(result);
    }
    debugPrint('safeBack: no context, using Get.key.currentState maybePop');
    final popped = await Get.key.currentState?.maybePop(result);
    return popped ?? false;
  } catch (e) {
    debugPrint('safeBack: failed to pop: $e');
    return false;
  }
}
