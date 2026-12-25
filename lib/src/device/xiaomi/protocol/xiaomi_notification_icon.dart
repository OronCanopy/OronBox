import 'dart:typed_data';

import 'package:image/image.dart' as image;

abstract final class XiaomiNotificationIcon {
  static Uint8List encode(Uint8List source, int format, int size) {
    final decoded = image.decodeImage(source);
    if (decoded == null || size <= 0) {
      throw const FormatException('Invalid notification icon');
    }
    final icon = image.copyResize(
      decoded,
      width: size,
      height: size,
      interpolation: image.Interpolation.linear,
    );
    if (format == 5) return image.encodeJpg(icon);
    if (format == 6) return image.encodePng(icon);
    final bytes = BytesBuilder(copy: false);
    for (final pixel in icon) {
      final r = pixel.r.toInt(),
          g = pixel.g.toInt(),
          b = pixel.b.toInt(),
          a = pixel.a.toInt();
      final rgb = ((r >> 3) << 11) | ((g >> 2) << 5) | (b >> 3);
      switch (format) {
        case 0 || 4:
          bytes.add([rgb & 255, rgb >> 8]);
        case 1:
          bytes.add([rgb >> 8, rgb & 255]);
        case 2 || 3:
          bytes.add([b, g, r, a]);
        case 7:
          bytes.add([rgb & 255, rgb >> 8, a]);
        case 8:
          bytes.add([rgb >> 8, rgb & 255, a]);
        default:
          throw UnsupportedError('Notification icon format $format');
      }
    }
    return bytes.takeBytes();
  }
}
