import 'dart:collection';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

class SafeSnackbarQueue {
  final Queue<GetSnackBar> _queue = Queue<GetSnackBar>();
  bool _isShowing = false;
  bool _retryScheduled = false;
  bool _initialized = false;

  void ensureInitialized() {
    if (_initialized) return;
    _initialized = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _drain());
  }

  void show(GetSnackBar bar) {
    _queue.add(bar);
    _drain();
  }

  void _drain() {
    if (_isShowing || _queue.isEmpty) return;
    if (Get.overlayContext == null) {
      _scheduleRetry();
      return;
    }

    final next = _queue.removeFirst();
    _isShowing = true;
    Get.showSnackbar(next);

    final duration = next.duration ?? const Duration(seconds: 2);
    Future.delayed(duration + const Duration(milliseconds: 150), () {
      _isShowing = false;
      _drain();
    });
  }

  void _scheduleRetry() {
    if (_retryScheduled) return;
    _retryScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _retryScheduled = false;
      _drain();
    });
  }
}
