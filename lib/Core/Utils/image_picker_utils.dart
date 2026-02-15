import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../Services/app_notifier.dart';
import '../Widgets/choose_source_sheet.dart';
import 'permission_utils.dart';

final ImagePicker _picker = ImagePicker();

Future<XFile?> pickImageWithPermission(
  BuildContext context, {
  required ImageSource source,
  int? imageQuality,
}) async {
  try {
    final ok = source == ImageSource.camera
        ? await ensureCameraPermission(context)
        : await ensureGalleryPermission(context);
    if (!ok) return null;
    final picked = await _picker.pickImage(
      source: source,
      imageQuality: imageQuality,
    );
    if (picked != null) {
      AppNotifier.instance.success('image_pick_success'.tr());
    }
    return picked;
  } catch (_) {
    AppNotifier.instance.warning('image_pick_failed'.tr());
    return null;
  }
}

Future<List<XFile>> pickMultiImageWithPermission(
  BuildContext context, {
  int? imageQuality,
}) async {
  try {
    final ok = await ensureGalleryPermission(context);
    if (!ok) return <XFile>[];
    final picked = await _picker.pickMultiImage(imageQuality: imageQuality);
    final result = picked ?? <XFile>[];
    if (result.isNotEmpty) {
      AppNotifier.instance.success('image_pick_success'.tr());
    }
    return result;
  } catch (_) {
    AppNotifier.instance.warning('image_pick_failed'.tr());
    return <XFile>[];
  }
}

Future<XFile?> pickImageFromSourceSheet(
  BuildContext context, {
  int? imageQuality,
}) async {
  final source = await showChooseSourceSheet(context);
  if (source == null) return null;
  return pickImageWithPermission(
    context,
    source: source,
    imageQuality: imageQuality,
  );
}
