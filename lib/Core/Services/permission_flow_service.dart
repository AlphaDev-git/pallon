import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_notifier.dart';

class PermissionFlowService {
  PermissionFlowService._();

  static final PermissionFlowService instance = PermissionFlowService._();
  static const _prefsKey = 'initial_permissions_handled';

  bool _scheduled = false;
  bool _shownThisSession = false;

  void scheduleIfNeeded(BuildContext context, {bool force = false}) {
    if (_scheduled) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showIfNeeded(context, force: force);
    });
  }

  Future<void> showIfNeeded(BuildContext context, {bool force = false}) async {
    if (_shownThisSession) return;
    _shownThisSession = true;

    if (kIsWeb) return;
    final prefs = await SharedPreferences.getInstance();
    final handled = prefs.getBool(_prefsKey) ?? false;
    if (handled && !force) return;

    final proceed = await _showFirstLaunchDialog(context);
    await prefs.setBool(_prefsKey, true);
    if (proceed != true || !context.mounted) return;

    final result = await _requestPermissions();
    if (!context.mounted) return;

    if (result.allGranted) {
      AppNotifier.instance.success('permissions_granted'.tr());
    } else {
      AppNotifier.instance.warning('permissions_denied'.tr());
    }

    if (result.hasPermanentDenial) {
      await _showOpenSettingsDialog(context);
    }
  }

  Future<bool?> _showFirstLaunchDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('permission_required_title'.tr()),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _PermissionRow(
                icon: Icons.camera_alt_rounded,
                label: 'permission_camera_body'.tr(),
              ),
              const SizedBox(height: 8),
              _PermissionRow(
                icon: Icons.photo_library_rounded,
                label: 'permission_gallery_body'.tr(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text('permission_cancel'.tr()),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text('permission_allow'.tr()),
            ),
          ],
        );
      },
    );
  }

  Future<_PermissionResult> _requestPermissions() async {
    final cameraStatus = await Permission.camera.request();
    final galleryResult = await _requestGalleryPermission();

    return _PermissionResult(
      cameraGranted: cameraStatus.isGranted,
      galleryGranted: galleryResult.granted,
      hasPermanentDenial: cameraStatus.isPermanentlyDenied || galleryResult.permanentlyDenied,
    );
  }

  Future<_GalleryPermissionResult> _requestGalleryPermission() async {
    if (defaultTargetPlatform != TargetPlatform.android) {
      final status = await Permission.photos.request();
      return _GalleryPermissionResult(
        granted: status.isGranted,
        permanentlyDenied: status.isPermanentlyDenied,
      );
    }

    final photosStatus = await Permission.photos.request();
    final storageStatus = await Permission.storage.request();
    return _GalleryPermissionResult(
      granted: photosStatus.isGranted || storageStatus.isGranted,
      permanentlyDenied: photosStatus.isPermanentlyDenied || storageStatus.isPermanentlyDenied,
    );
  }

  Future<void> _showOpenSettingsDialog(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'permission_required_title'.tr(),
                  style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'permission_open_settings'.tr(),
                  textAlign: TextAlign.center,
                  style: Theme.of(sheetContext).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        child: Text('permission_cancel'.tr()),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(sheetContext).pop();
                          openAppSettings();
                        },
                        child: Text('permission_open_settings'.tr()),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PermissionResult {
  const _PermissionResult({
    required this.cameraGranted,
    required this.galleryGranted,
    required this.hasPermanentDenial,
  });

  final bool cameraGranted;
  final bool galleryGranted;
  final bool hasPermanentDenial;

  bool get allGranted => cameraGranted && galleryGranted;
}

class _GalleryPermissionResult {
  const _GalleryPermissionResult({
    required this.granted,
    required this.permanentlyDenied,
  });

  final bool granted;
  final bool permanentlyDenied;
}

class _PermissionRow extends StatelessWidget {
  const _PermissionRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.primary.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
