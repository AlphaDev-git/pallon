import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../Services/app_notifier.dart';

Future<bool> ensureCameraPermission(BuildContext context) async {
  if (kIsWeb) return true;
  final status = await Permission.camera.request();
  if (status.isGranted) {
    AppNotifier.instance.success('permissions_granted'.tr());
    return true;
  }
  AppNotifier.instance.warning('permissions_denied'.tr());
  await _showPermissionDialog(
    context,
    message: "permission_camera_body".tr(),
    openSettings: status.isPermanentlyDenied,
  );
  return false;
}

Future<bool> ensureGalleryPermission(BuildContext context) async {
  if (kIsWeb) return true;

  if (defaultTargetPlatform != TargetPlatform.android) {
    final status = await Permission.photos.request();
    if (status.isGranted) {
      AppNotifier.instance.success('permissions_granted'.tr());
      return true;
    }
    AppNotifier.instance.warning('permissions_denied'.tr());
    await _showPermissionDialog(
      context,
      message: "permission_gallery_body".tr(),
      openSettings: status.isPermanentlyDenied,
    );
    return false;
  }

  final photosStatus = await Permission.photos.request();
  if (photosStatus.isGranted) {
    AppNotifier.instance.success('permissions_granted'.tr());
    return true;
  }

  final storageStatus = await Permission.storage.request();
  if (storageStatus.isGranted) {
    AppNotifier.instance.success('permissions_granted'.tr());
    return true;
  }

  AppNotifier.instance.warning('permissions_denied'.tr());
  await _showPermissionDialog(
    context,
    message: "permission_gallery_body".tr(),
    openSettings: photosStatus.isPermanentlyDenied || storageStatus.isPermanentlyDenied,
  );
  return false;
}

Future<void> _showPermissionDialog(
  BuildContext context, {
  required String message,
  required bool openSettings,
}) async {
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (ctx) {
      return AlertDialog(
        title: Text("permission_required_title".tr()),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text("permission_cancel".tr()),
          ),
          if (openSettings)
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                openAppSettings();
              },
              child: Text("permission_open_settings".tr()),
            ),
        ],
      );
    },
  );
}
