import 'dart:typed_data';

import '../../platform/file_service.dart';

Future<void> shareOrDownloadBytes({
  required Uint8List bytes,
  required String filename,
  String? mimeType,
  String? text,
}) {
  return fileService.downloadBytes(
    bytes: bytes,
    filename: filename,
    mimeType: mimeType,
    text: text,
  );
}
