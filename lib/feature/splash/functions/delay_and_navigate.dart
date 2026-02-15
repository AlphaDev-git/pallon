import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../Auth/view/auth_welcome_view.dart';
import '../../MainScreen/view/main_screen_view.dart';

Future<void> delayAndNavigate(BuildContext context) async {
  final auth = FirebaseAuth.instance;
  await Future.delayed(const Duration(seconds: 4));
  if (!context.mounted) return;
  final user = auth.currentUser;
  final route = user != null ? 'Main' : 'AuthLogin';
  debugPrint('[splash] user=${user?.uid ?? "null"} -> route=$route');
  if (user != null) {
    Get.offAll(
      () => MainScreenView(),
      duration: const Duration(seconds: 1),
      transition: Transition.zoom,
    );
  } else {
    Get.offAll(
      () => AuthLoginView(),
      duration: const Duration(seconds: 1),
      transition: Transition.zoom,
    );
  }
}
