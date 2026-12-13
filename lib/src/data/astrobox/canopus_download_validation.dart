import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import 'astrobox_resource_access.dart';

void validateCanopusDownload(Uint8List bytes, String moduleId) {
  Object? manifest;
  try {
    final archive = TarDecoder().decodeBytes(bytes, verify: true);
    final file = archive.files.firstWhere(
      (file) => file.isFile && file.name == 'manifest.json',
    );
    manifest = jsonDecode(utf8.decode(file.content));
    if (manifest is! Map ||
        manifest['schema'] != 1 ||
        manifest['canopus_abi']?.toString() != '2' ||
        manifest['artifacts'] is! List ||
        (manifest['artifacts'] as List).isEmpty) {
      throw const FormatException('Invalid Canopus package');
    }
  } catch (_) {
    throw const AstroBoxResourceAccessError('canopus_invalid_package');
  }
  if (manifest['module_id'] != moduleId) {
    throw const AstroBoxResourceAccessError('canopus_module_mismatch');
  }
}
