import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SafeSnackbar {
  static void show({
    required String title,
    required String message,
    SnackPosition snackPosition = SnackPosition.BOTTOM,
    Duration duration = const Duration(seconds: 3),
  }) {
    void run() {
      if (Get.overlayContext == null) return;
      if (Get.isSnackbarOpen) Get.closeAllSnackbars();
      Get.snackbar(
        title,
        message,
        snackPosition: snackPosition,
        duration: duration,
      );
    }

    if (Get.overlayContext != null) {
      run();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => run());
    }
  }
}
