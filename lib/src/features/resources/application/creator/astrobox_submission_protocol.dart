import 'dart:convert';

import 'package:crypto/crypto.dart';

const astroBoxCatalogColumns = [
  'id',
  'name',
  'restype',
  'repo_owner',
  'repo_name',
  'repo_commit_hash',
  'icon',
  'cover',
  'tags',
  'device_vendors',
  'devices',
  'paid_type',
];

String astroBoxCatalogRow(Map<String, dynamic> entry) => astroBoxCatalogColumns
    .map((key) {
      final value = entry[key]?.toString() ?? '';
      if (RegExp('[,\r\n\u0000]').hasMatch(value)) {
        throw FormatException('Invalid catalog field: $key');
      }
      return key == 'paid_type' && value.toLowerCase() == 'free' ? '' : value;
    })
    .join(',');

String astroBoxCatalogDigest(Map<String, dynamic> entry) =>
    sha256.convert(utf8.encode(astroBoxCatalogRow(entry))).toString();

Map<String, dynamic> astroBoxSubmissionRequest({
  required String mode,
  Map<String, dynamic>? original,
  String? catalogCommit,
}) {
  if (!const {'create', 'edit', 'delete'}.contains(mode)) {
    throw ArgumentError.value(mode);
  }
  if (mode != 'create' &&
      (original == null || catalogCommit == null || catalogCommit.isEmpty)) {
    throw StateError('Missing published catalog baseline');
  }
  return {
    'schema_version': 1,
    'mode': mode,
    'original_id': mode == 'create' ? null : original!['id'],
    'base_entry_digest': mode == 'create'
        ? null
        : astroBoxCatalogDigest(original!),
    'base_catalog_commit': mode == 'create' ? null : catalogCommit,
    'client': null,
  };
}

Map<String, dynamic> mergeAstroBoxManifest(
  Map<String, dynamic> original,
  Map<String, dynamic> changes,
) {
  final result = <String, dynamic>{...original, ...changes};
  result['ext'] = {
    ...((original['ext'] as Map?)?.cast<String, dynamic>() ?? const {}),
    ...((changes['ext'] as Map?)?.cast<String, dynamic>() ?? const {}),
  };
  return result;
}

List<Map<String, dynamic>> parseAstroBoxCatalog(String csv) {
  final lines = const LineSplitter().convert(csv);
  if (lines.isEmpty) return [];
  final columns = lines.first.replaceFirst('\ufeff', '').split(',');
  return [
    for (final line in lines.skip(1))
      if (line.trim().isNotEmpty)
        () {
          final values = line.split(',');
          if (values.length != columns.length) {
            throw const FormatException('Invalid catalog row');
          }
          return <String, dynamic>{
            for (var i = 0; i < columns.length; i++)
              columns[i].trim(): values[i].trim(),
          };
        }(),
  ];
}

Map<String, dynamic> deriveAstroBoxReview(Iterable<String> bodies) {
  final entries = <String, Map<String, dynamic>>{};
  final pattern = RegExp(
    r'^\s*\[ABCC_(NEEDFIX|FIXED|CLOSE|REOPEN|REFUSE)(?:_([^\]]+))?\]\s*([\s\S]*)$',
    caseSensitive: false,
  );
  for (final body in bodies) {
    final match = pattern.firstMatch(body);
    if (match == null) continue;
    final id = match[2]?.trim() ?? '';
    if (match[1]!.toUpperCase() == 'NEEDFIX') {
      entries[id] = {'id': id, 'message': match[3]!.trim(), 'fixed': false};
    }
    if (match[1]!.toUpperCase() == 'FIXED' && entries.containsKey(id)) {
      entries[id]!['fixed'] = true;
    }
  }
  return {
    'review_state': entries.isEmpty
        ? 'waiting_review'
        : entries.values.any((item) => item['fixed'] != true)
        ? 'changes_requested'
        : 'fixed_waiting',
    'review_items': entries.values.toList(),
  };
}
