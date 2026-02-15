import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'file_service.dart';

class _IoFileService implements FileService {
  @override
  Future<PickedFileData?> pickFile({
    List<String>? allowedExtensions,
    bool allowMultiple = false,
  }) async {
    // Mobile/desktop flows use image_picker elsewhere; keep this no-op.
    return null;
  }

  @override
  Future<void> downloadBytes({
    required Uint8List bytes,
    required String filename,
    String? mimeType,
    String? text,
  }) async {
    final directory = await getTemporaryDirectory();
    final path = '${directory.path}/$filename';
    final file = File(path)..createSync(recursive: true);
    await file.writeAsBytes(bytes);
    await Share.shareXFiles([XFile(path, mimeType: mimeType)], text: text);
  }

  @override
  Future<void> downloadUrl(
    String url, {
    String? filename,
  }) async {
    Directory? directory;
    if (Platform.isAndroid) {
      directory = Directory('/storage/emulated/0/Download');
      if (!directory.existsSync()) {
        directory = await getExternalStorageDirectory();
      }
    } else if (Platform.isIOS) {
      directory = await getApplicationDocumentsDirectory();
    } else {
      directory = await getDownloadsDirectory();
    }

    if (directory == null) return;

    final safeName = filename ??
        'file_${DateTime.now().millisecondsSinceEpoch.toString()}.bin';
    final savePath = '${directory.path}/$safeName';

    final dio = Dio();
    await dio.download(url, savePath);
  }

  @override
  Future<void> openPreview({
    required Uint8List bytes,
    String? mimeType,
    String? filename,
  }) async {
    await downloadBytes(
      bytes: bytes,
      filename: filename ?? 'preview.bin',
      mimeType: mimeType,
    );
  }
}

final FileService platformFileService = _IoFileService();
