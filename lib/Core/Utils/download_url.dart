import '../../platform/file_service.dart';

Future<bool> downloadUrl(
  String url, {
  String? filename,
}) async {
  try {
    await fileService.downloadUrl(url, filename: filename);
    return true;
  } catch (_) {
    return false;
  }
}
