import 'dart:typed_data';
import 'download_stub.dart' if (dart.library.js_interop) 'download_web.dart'
    as impl;
Future<bool> downloadBytes(
  String filename,
  Uint8List bytes, {
  String mimeType = 'application/octet-stream',
}) {
  return impl.downloadBytes(filename, bytes, mimeType: mimeType);
}
