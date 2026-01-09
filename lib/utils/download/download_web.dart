import 'dart:typed_data';
import 'dart:js_interop';
import 'package:web/web.dart' as web;
Future<bool> downloadBytes(
  String filename,
  Uint8List bytes, {
  String mimeType = 'application/octet-stream',
}) async {
  final jsBytes = bytes.toJS;
  final parts = <web.BlobPart>[jsBytes].toJS;
  final blob = web.Blob(parts, web.BlobPropertyBag(type: mimeType));
  final url = web.URL.createObjectURL(blob);
  try {
    final a = web.HTMLAnchorElement()
      ..href = url
      ..download = filename
      ..style.display = 'none';
    web.document.body!.append(a);
    a.click();
    a.remove();
    return true;
  } finally {
    web.URL.revokeObjectURL(url);
  }
}
