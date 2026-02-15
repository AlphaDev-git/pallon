import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../feature/Auth/view/auth_welcome_view.dart';
import '../../feature/splash/views/splash_view.dart';
import '../../feature/MainScreen/view/main_screen_view.dart';
import '../../feature/Orders/view/order_view.dart';
import '../../feature/Orders/view/order_details_by_id_view.dart';




Map<String, Widget Function(BuildContext)> appRoutes = {
  '/':(context)=>SplashView(),
  '/home':(context)=>MainScreenView(),
  '/order-list':(context)=>OrderView(),
  '/order-details':(context){
    final args = Get.arguments;
    final orderId = args is Map ? args['orderId']?.toString() : null;
    return OrderDetailsByIdView(orderId: orderId ?? '');
  },
  SplashView.id:(context)=>SplashView(),
  AuthLoginView.id:(context)=>AuthLoginView(),
  '/AuthLoginView':(context)=>AuthLoginView(),
};
