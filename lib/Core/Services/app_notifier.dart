import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'safe_snackbar_queue.dart';

class AppNotifier {
  AppNotifier._();

  static final AppNotifier instance = AppNotifier._();

  final SafeSnackbarQueue _queue = SafeSnackbarQueue();
  bool _translationErrorShown = false;

  void init() {
    _queue.ensureInitialized();
  }

  void info(String message) => _show(message, _NotifierTone.info);
  void success(String message) => _show(message, _NotifierTone.success);
  void warning(String message) => _show(message, _NotifierTone.warning);
  void error(String message) => _show(message, _NotifierTone.error);

  void showTranslationLoadErrorOnce(String message) {
    if (_translationErrorShown) return;
    _translationErrorShown = true;
    warning(message);
  }

  void _show(String message, _NotifierTone tone) {
    if (message.trim().isEmpty) return;
    final scheme = Get.theme.colorScheme;
    final config = _toneConfig(tone, scheme);

    _queue.show(
      GetSnackBar(
        message: message,
        duration: const Duration(seconds: 3),
        snackPosition: SnackPosition.TOP,
        margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        borderRadius: 14,
        backgroundColor: config.backgroundColor,
        icon: Icon(config.icon, color: Colors.white),
        messageText: Text(
          message,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
    );

    if (!kIsWeb) {
      _playHaptic(tone);
    }
  }

  void _playHaptic(_NotifierTone tone) {
    switch (tone) {
      case _NotifierTone.success:
        HapticFeedback.lightImpact();
        break;
      case _NotifierTone.info:
        HapticFeedback.selectionClick();
        break;
      case _NotifierTone.warning:
        HapticFeedback.mediumImpact();
        break;
      case _NotifierTone.error:
        HapticFeedback.heavyImpact();
        break;
    }
  }

  _NotifierConfig _toneConfig(_NotifierTone tone, ColorScheme scheme) {
    switch (tone) {
      case _NotifierTone.success:
        return _NotifierConfig(
          icon: Icons.check_circle_rounded,
          backgroundColor: scheme.tertiary,
        );
      case _NotifierTone.info:
        return _NotifierConfig(
          icon: Icons.info_rounded,
          backgroundColor: scheme.primary,
        );
      case _NotifierTone.warning:
        return _NotifierConfig(
          icon: Icons.warning_amber_rounded,
          backgroundColor: scheme.secondary,
        );
      case _NotifierTone.error:
        return _NotifierConfig(
          icon: Icons.error_rounded,
          backgroundColor: scheme.error,
        );
    }
  }
}

enum _NotifierTone { info, success, warning, error }

class _NotifierConfig {
  const _NotifierConfig({
    required this.icon,
    required this.backgroundColor,
  });

  final IconData icon;
  final Color backgroundColor;
}
