import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/data/astrobox/models/astrobox_manifest_extensions.dart';
import 'package:oronbox/src/features/resources/domain/community_resource_codec.dart';

void main() {
  test('required bundles become deduplicated recommendations without a blocking flag', () {
    final ext = AstroBoxManifestExtensions({
      'bundledResources': {
        'required': [
          {'type': 'resource', 'id': 'music'},
          {'type': 'plugin', 'id': 'Importer'},
        ],
        'recommended': [
          {'type': 'resource', 'id': 'music'},
        ],
      },
    });
    expect(ext.recommendations.map((item) => item.id), ['music', 'Importer']);
    expect(ext.recommendations.last.isPlugin, isTrue);
  });

  test('unsupported and unknown extensions survive the host codec', () {
    final json = <String, Object?>{
      'ref': 'astrobox-repo:sample',
      'name': 'Sample',
      'type': 'watchface',
      'paidType': 'free',
      'extensions': {
        'forceUpdate': {'strategy': 'silent'},
        'canopusManager': {'minVersion': '2.0.0'},
        'custom': {
          'nested': [0, false, null],
        },
      },
      'content': {'format': 'plainText', 'value': ''},
      'files': [],
      'authors': [],
      'devices': [],
      'trialFiles': [
        {
          'id': 'trial:band',
          'fileName': 'preview.bin',
          'version': '1',
          'devices': ['band'],
        },
      ],
    };
    final resource = communityResourceDetailFromJson(json);
    final restored = communityResourceDetailToJson(resource);
    expect(restored['extensions'], json['extensions']);
    expect(resource.trialFiles.single.id, 'trial:band');
  });
}
