import 'dart:convert';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:oronbox/src/core/storage/data_archive.dart';

bool validGlyphixId(String id) =>
    id.length <= 255 &&
    RegExp(r'^[a-zA-Z0-9_-]+(?:\.[a-zA-Z0-9_-]+)*$').hasMatch(id);

typedef OPlusPackage = ({String id, String? facePackage});

({String id, String version, Uint8List? icon, Uint8List? server}) _readCr(
  Uint8List bytes,
) {
  if (bytes.length < 32) {
    throw const FormatException('Invalid Glyphix package header');
  }
  final view = ByteData.sublistView(bytes);
  final count = view.getUint32(4, Endian.little);
  if (count == 0 || count > (bytes.length - 32) ~/ 16) {
    throw const FormatException('Invalid Glyphix package directory');
  }
  var names = 32 + count * 16;
  var firstData = bytes.length;
  final entries = <String, Uint8List>{};
  Uint8List? manifest;
  for (var i = 0; i < count; i++) {
    final entry = 32 + i * 16;
    final offset = view.getUint32(entry + 4, Endian.little);
    final length = view.getUint32(entry + 8, Endian.little);
    final nameLength = view.getUint32(entry + 12, Endian.little);
    if (offset < names ||
        offset + length > bytes.length ||
        names + nameLength > bytes.length) {
      throw const FormatException('Invalid Glyphix package entry');
    }
    firstData = offset < firstData ? offset : firstData;
    final data = Uint8List.sublistView(bytes, offset, offset + length);
    final name = utf8.decode(
      Uint8List.sublistView(bytes, names, names + nameLength),
    );
    names += nameLength;
    if (name.isNotEmpty) {
      if (entries.containsKey(name)) {
        throw const FormatException('Duplicate Glyphix resource');
      }
      entries[name] = data;
    }
    if (name == 'manifest.json' ||
        name.isEmpty && view.getUint32(entry, Endian.little) == 0x704e7b48) {
      if (manifest != null) {
        throw const FormatException('Duplicate Glyphix manifest');
      }
      manifest = data;
    }
  }
  final m = manifest;
  if (names > firstData ||
      m == null ||
      m.length < 18 ||
      m[0] != 0xae ||
      m[1] != 0xb5 ||
      m[2] != 0x68 ||
      m[3] != 1) {
    throw const FormatException('Invalid compiled Glyphix manifest');
  }
  var position = 16;
  String readString() {
    if (position + 2 > m.length) {
      throw const FormatException('Short Glyphix manifest string');
    }
    final length = ByteData.sublistView(m).getUint16(position, Endian.little);
    position += 2;
    if (position + length > m.length) {
      throw const FormatException('Short Glyphix manifest string');
    }
    final value = utf8.decode(m.sublist(position, position + length));
    position += length;
    return value;
  }

  final id = readString();
  readString(); // display name
  final version = readString();
  if (!validGlyphixId(id) || version.isEmpty) {
    throw const FormatException('Invalid Glyphix application identity');
  }
  final path = position < m.length
      ? readString().replaceFirst(RegExp(r'^/'), '')
      : '';
  final icon = entries[path];
  return (
    id: id,
    version: version,
    icon: icon,
    server: entries['assets/server.jsc'],
  );
}

bool _png(Uint8List bytes) =>
    bytes.length >= 8 &&
    latin1.decode(bytes.sublist(0, 8)) == '\x89PNG\r\n\x1a\n';
bool _cr(Uint8List bytes) =>
    bytes.length >= 4 && ByteData.sublistView(bytes).getUint32(0) == 0x43520000;

OPlusPackage? parseOPlusPackage(Uint8List bytes) {
  if (_cr(bytes)) {
    final package = _readCr(bytes);
    return (id: package.id, facePackage: null);
  }
  if (bytes.length < 48) return null;
  if (bytes[0] == 0x30 && bytes[2] == 2 && bytes[1] >= 68 && bytes[1] <= 72) {
    final prefix = latin1.decode(
      Uint8List.sublistView(bytes, 0, bytes.length.clamp(0, 1024 * 1024)),
    );
    if (!prefix.contains('manifest.json')) return null;
    final id = RegExp(r'pkg://([a-zA-Z0-9_-]+(?:\.[a-zA-Z0-9_-]+)+)')
        .firstMatch(prefix)
        ?.group(1);
    return id == null ? null : (id: id, facePackage: null);
  }
  if (latin1.decode(Uint8List.sublistView(bytes, 0, 4)) != 'oppo') return null;
  final data = latin1.decode(bytes);
  final id = RegExp(r'OPPO_WF\x00{5}\x78\x56\x34\x12([0-9a-fA-F]{32})')
      .firstMatch(data)
      ?.group(1);
  final name = RegExp(r'com\.heytap\.wearable\.enginewf\.[a-zA-Z0-9_]+')
      .firstMatch(data)
      ?.group(0);
  if (id == null || name == null) return null;
  return (id: id, facePackage: name);
}

typedef OPlusBundle = ({
  String id,
  String? version,
  Uint8List package,
  Uint8List? icon,
  Uint8List? server,
});

OPlusBundle? parseOPlusBundle(Uint8List bytes) {
  if (_cr(bytes)) {
    final parsed = _readCr(bytes);
    return (
      id: parsed.id,
      version: parsed.version,
      package: bytes,
      icon: parsed.icon,
      server: parsed.server,
    );
  }
  if (bytes.length < 4 || bytes[0] != 80 || bytes[1] != 75) return null;
  final files = readDataArchive(bytes, maxFiles: 4);
  final packages = files.keys.where((key) => key.endsWith('.pkg'));
  final icons = files.keys.where((key) => key.endsWith('.png'));
  if (packages.length != 1 ||
      icons.length > 1 ||
      files.length != 1 + icons.length) {
    return null;
  }
  final package = files[packages.single]!;
  final embedded = _cr(package) ? _readCr(package) : null;
  final parsed = embedded == null ? parseOPlusPackage(package) : null;
  final id = embedded?.id ?? parsed?.id;
  if (id == null || parsed?.facePackage != null) return null;
  final icon = files[icons.firstOrNull];
  if (icon != null && !_png(icon)) {
    throw const FormatException('Invalid OPlus icon');
  }
  return (
    id: id,
    version: embedded?.version,
    package: package,
    icon: icon ?? embedded?.icon,
    server: embedded?.server,
  );
}

// Compiled resources can retain the .png name while containing indexed PGF.
Uint8List? glyphixDesktopIcon(Uint8List? bytes) {
  if (bytes == null || bytes.length < 24) return null;
  final header = ByteData.sublistView(bytes);
  img.Image? source;
  if (_png(bytes)) {
    final w = header.getUint32(16), h = header.getUint32(20);
    if (w == 0 || h == 0 || w > 2048 || h > 2048) return null;
    source = img.decodePng(bytes);
  } else if (bytes.length >= 42 && header.getUint32(0) == 0x50474600) {
    int field(int offset) => header.getUint16(offset, Endian.little);
    final width = field(28), height = field(30), stride = field(32);
    final colors = field(36);
    final palette = 42 + height * stride;
    if (field(34) != 6 ||
        field(24) != 28 ||
        width == 0 ||
        height == 0 ||
        width > 2048 ||
        height > 2048 ||
        stride < width ||
        colors == 0 ||
        colors > 256 ||
        palette + colors * 4 != bytes.length) {
      return null;
    }
    source = img.Image(width: width, height: height, numChannels: 4);
    for (final pixel in source) {
      final index = bytes[42 + pixel.y * stride + pixel.x];
      if (index >= colors) return null;
      final pos = palette + index * 4;
      final alpha = bytes[pos + 3];
      if (alpha == 0) continue;
      int channel(int i) =>
          ((bytes[pos + i] * 255 + alpha ~/ 2) ~/ alpha).clamp(0, 255);
      pixel.setRgba(channel(2), channel(1), channel(0), alpha);
    }
  }
  if (source == null || !source.any((p) => p.a > 0)) return null;
  if (source.width == 96 && source.height == 96 && _png(bytes)) return bytes;
  final icon = img.copyResize(
    source,
    width: 96,
    height: 96,
    maintainAspect: true,
    backgroundColor: img.ColorRgba8(0, 0, 0, 0),
    interpolation: img.Interpolation.linear,
  );
  return img.encodePng(icon);
}
