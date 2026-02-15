import 'dart:async';
import 'dart:html' as html;
import 'dart:typed_data';

import 'file_service.dart';

class _WebFileService implements FileService {
  @override
  Future<PickedFileData?> pickFile({
    List<String>? allowedExtensions,
    bool allowMultiple = false,
  }) async {
    final input = html.FileUploadInputElement();
    input.multiple = allowMultiple;
    if (allowedExtensions != null && allowedExtensions.isNotEmpty) {
      input.accept = allowedExtensions.map((ext) => '.$ext').join(',');
    }

    final completer = Completer<PickedFileData?>();
    input.onChange.listen((_) async {
      final files = input.files;
      if (files == null || files.isEmpty) {
        completer.complete(null);
        return;
      }

      final file = files.first;
      final reader = html.FileReader();
      reader.readAsArrayBuffer(file);
      await reader.onLoad.first;
      final buffer = reader.result as ByteBuffer;
      final bytes = buffer.asUint8List();
      completer.complete(
        PickedFileData(
          bytes: bytes,
          name: file.name,
          mimeType: file.type.isEmpty ? null : file.type,
        ),
      );
    });

    // Web-only file picker via input element.
    input.click();
    return completer.future;
  }

  @override
  Future<void> downloadBytes({
    required Uint8List bytes,
    required String filename,
    String? mimeType,
    String? text,
  }) async {
    final blob = html.Blob([bytes], mimeType ?? 'application/octet-stream');
    final url = html.Url.createObjectUrlFromBlob(blob);
    final anchor = html.AnchorElement(href: url)
      ..download = filename
      ..style.display = 'none';
    html.document.body?.children.add(anchor);
    anchor.click();
    anchor.remove();
    html.Url.revokeObjectUrl(url);
  }

  @override
  Future<void> downloadUrl(
    String url, {
    String? filename,
  }) async {
    final anchor = html.AnchorElement(href: url)
      ..download = filename ?? ''
      ..target = '_blank'
      ..style.display = 'none';
    html.document.body?.children.add(anchor);
    anchor.click();
    anchor.remove();
  }

  @override
  Future<void> openPreview({
    required Uint8List bytes,
    String? mimeType,
    String? filename,
  }) async {
    final blob = html.Blob([bytes], mimeType ?? 'application/octet-stream');
    final url = html.Url.createObjectUrlFromBlob(blob);
    html.window.open(url, '_blank');
  }
}

final FileService platformFileService = _WebFileService();
