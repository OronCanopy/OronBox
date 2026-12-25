import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'screenshot_file_format.dart';

Future<String?> saveDeviceScreenshot(Uint8List bytes) async {
  if (bytes.isEmpty) return null;
  final extension = screenshotFileExtension(bytes);
  final fileName = 'IMG_${DateTime.now().microsecondsSinceEpoch}.$extension';
  final blob = web.Blob(
    [bytes.toJS].toJS,
    web.BlobPropertyBag(type: screenshotMimeType(bytes)),
  );
  final url = web.URL.createObjectURL(blob);
  final anchor = web.HTMLAnchorElement()
    ..href = url
    ..download = fileName
    ..style.display = 'none';
  try {
    web.document.body!.appendChild(anchor);
    anchor.click();
    return fileName;
  } finally {
    anchor.remove();
    Timer(const Duration(minutes: 1), () => web.URL.revokeObjectURL(url));
  }
}
