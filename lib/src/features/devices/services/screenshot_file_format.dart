import 'dart:typed_data';

String screenshotFileExtension(Uint8List bytes) =>
    _isJpeg(bytes) ? 'jpeg' : 'png';

String screenshotMimeType(Uint8List bytes) =>
    _isJpeg(bytes) ? 'image/jpeg' : 'image/png';

bool _isJpeg(Uint8List bytes) =>
    bytes.length >= 3 &&
    bytes[0] == 0xff &&
    bytes[1] == 0xd8 &&
    bytes[2] == 0xff;
