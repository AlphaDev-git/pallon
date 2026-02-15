import 'dart:typed_data';

import 'file_service.dart';

class _UnsupportedFileService implements FileService {
  @override
  Future<PickedFileData?> pickFile({
    List<String>? allowedExtensions,
    bool allowMultiple = false,
  }) async {
    return null;
  }

  @override
  Future<void> downloadBytes({
    required Uint8List bytes,
    required String filename,
    String? mimeType,
    String? text,
  }) async {
    throw UnsupportedError('File downloads are not supported on this platform.');
  }

  @override
  Future<void> downloadUrl(
    String url, {
    String? filename,
  }) async {
    throw UnsupportedError('URL downloads are not supported on this platform.');
  }

  @override
  Future<void> openPreview({
    required Uint8List bytes,
    String? mimeType,
    String? filename,
  }) async {
    throw UnsupportedError('Preview is not supported on this platform.');
  }
}

final FileService platformFileService = _UnsupportedFileService();
