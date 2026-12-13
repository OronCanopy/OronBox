import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/data/astrobox/canopus_download_validation.dart';
import 'package:oronbox/src/data/astrobox/astrobox_resource_access.dart';
import 'package:oronbox/src/data/astrobox/models/astrobox_models.dart';
import 'package:oronbox/src/features/resources/domain/community_resource.dart';
import 'package:oronbox/src/features/resources/domain/community_resource_codec.dart';

void main() {
  Uint8List package(String id) {
    final manifest = utf8.encode(
      jsonEncode({
        'schema': 1,
        'canopus_abi': '2',
        'module_id': id,
        'artifacts': [
          {'target_id': 'target'},
        ],
      }),
    );
    return Uint8List.fromList(
      TarEncoder().encode(
        Archive()
          ..addFile(ArchiveFile('manifest.json', manifest.length, manifest)),
      ),
    );
  }

  test('rejects HTML downloads and a valid package for a different module', () {
    expect(
      () => validateCanopusDownload(
        Uint8List.fromList(utf8.encode('<html>404</html>')),
        'music',
      ),
      throwsA(
        isA<AstroBoxResourceAccessError>().having(
          (e) => e.code,
          'code',
          'canopus_invalid_package',
        ),
      ),
    );
    expect(
      () => validateCanopusDownload(package('other'), 'music'),
      throwsA(
        isA<AstroBoxResourceAccessError>().having(
          (e) => e.code,
          'code',
          'canopus_module_mismatch',
        ),
      ),
    );
    validateCanopusDownload(package('music'), 'music');
  });
  test('download metadata survives source and task serialization', () {
    final download = AstroBoxManifestDownload.fromJson({
      'version': '1',
      'file_name': 'music.canopus',
      'canopus': {
        'abi': 2,
        'targets': ['target'],
        'minFramework': 3,
      },
    });
    final file = CommunityResourceFile(
      id: 'device',
      fileName: download.fileName,
      version: download.version,
      canopus: download.canopus,
    );
    final restored = communityResourceFileFromJson(
      communityResourceFileToJson(file),
    );
    expect(restored.canopus, download.canopus);
  });
}
