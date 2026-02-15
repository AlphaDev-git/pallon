import 'dart:typed_data';

import 'file_service_stub.dart'
    if (dart.library.html) 'file_service_web.dart'
    if (dart.library.io) 'file_service_io.dart';

class PickedFileData {
  PickedFileData({
    required this.bytes,
    required this.name,
    this.mimeType,
  });

  final Uint8List bytes;
  final String name;
  final String? mimeType;
}

abstract class FileService {
  Future<PickedFileData?> pickFile({
    List<String>? allowedExtensions,
    bool allowMultiple = false,
  });

  Future<void> downloadBytes({
    required Uint8List bytes,
    required String filename,
    String? mimeType,
    String? text,
  });

  Future<void> downloadUrl(
    String url, {
    String? filename,
  });

  Future<void> openPreview({
    required Uint8List bytes,
    String? mimeType,
    String? filename,
  });
}

// Web/IO implementations are selected via conditional imports.
FileService get fileService => platformFileService;
