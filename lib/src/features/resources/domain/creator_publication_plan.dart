import 'package:oronbox/src/device/xiaomi/xiaomi_device_catalog.dart';
import 'package:oronbox/src/features/resources/domain/creator_workspace.dart';

class CreatorBandBbsTarget {
  const CreatorBandBbsTarget({
    required this.categoryId,
    required this.categoryName,
    required this.prefixId,
    required this.packageId,
    required this.packageName,
    required this.deviceNames,
    this.deviceIds = const [],
    required this.fileId,
    required this.version,
  });

  final int categoryId;
  final String categoryName;
  final int prefixId;
  final String packageId;
  final String packageName;
  final List<String> deviceNames;
  final List<String> deviceIds;
  final String fileId;
  final String version;

  Map<String, Object?> toJson() => {
    'category_id': categoryId,
    'prefix_id': prefixId,
    'package_id': packageId,
    'file_id': fileId,
    'device_ids': deviceIds,
  };
}

class CreatorPublicationPlan {
  const CreatorPublicationPlan({
    required this.deviceNames,
    required this.astroBoxDeviceIds,
    this.bandBbsTargets = const [],
    this.bandBbsProblem,
    this.unmappedDeviceNames = const [],
    this.bandBbsChoices = const {},
  });

  final List<String> deviceNames;
  final List<String> astroBoxDeviceIds;
  final List<CreatorBandBbsTarget> bandBbsTargets;
  final CreatorBandBbsPlanProblem? bandBbsProblem;
  final List<String> unmappedDeviceNames;
  final Map<int, List<CreatorBandBbsTarget>> bandBbsChoices;

  bool get canPublishToBandBbs =>
      bandBbsTargets.isNotEmpty && bandBbsProblem == null;
}

enum CreatorBandBbsPlanProblem {
  noDevices,
  unmappedDevices,
  sharedCategoryArtifacts,
}

CreatorPublicationPlan buildCreatorPublicationPlan({
  required CreatorWorkspace workspace,
  required List<CreatorDevice> devices,
  required List<Map<String, Object?>> bandBbsCategories,
  Map<String, Object?>? publicationOptions,
  Map<int, String> selectedFiles = const {},
}) {
  final categories = _flattenCategories(bandBbsCategories);
  final titles = {
    for (final category in _flattenCategories(
      bandBbsCategories,
      leavesOnly: false,
    ))
      category.id: category.title,
  };
  final mappings = publicationOptions?['bandbbs'] as Map? ?? const {};
  final prefixes = publicationOptions?['resource_prefixes'] as Map? ?? const {};
  final kind = switch (workspace.resource.kind) {
    CreatorResourceKind.quickApp => 'quickapp',
    CreatorResourceKind.resPack => 'res_pack',
    CreatorResourceKind.watchface => 'watchface',
    CreatorResourceKind.canopus => 'canopus',
  };
  final prefix = publicationOptions == null
      ? (workspace.resource.kind == CreatorResourceKind.quickApp ? 82 : 81)
      : (prefixes[kind] as num?)?.toInt() ?? 0;
  final byId = {for (final device in devices) device.id: device};
  final groups =
      <
        int,
        Map<String, ({CreatorArtifact file, List<CreatorDevice> devices})>
      >{};
  final names = <String>{}, astroIds = <String>{}, unresolved = <String>{};
  for (final file in workspace.artifacts) {
    for (final id in file.devices) {
      final device = byId[id];
      if (device == null) {
        unresolved.add(id);
        continue;
      }
      names.add(device.name);
      if (device.astroBoxId.isNotEmpty) astroIds.add(device.astroBoxId);
      int? category;
      if (publicationOptions != null) {
        final mapping = mappings[device.codename];
        category = mapping is Map
            ? (mapping['category_id'] as num?)?.toInt()
            : null;
      } else {
        final codename = normalizeXiaomiWearableCodename(device.codename);
        final exact = categories.where(
          (value) =>
              xiaomiWearableCodenamesForTitle(value.title).contains(codename),
        );
        category =
            (exact.isNotEmpty
                    ? exact
                    : categories.where(
                        (value) => xiaomiWearableTitleCoversVariant(
                          value.title,
                          codename,
                        ),
                      ))
                .firstOrNull
                ?.id;
      }
      if (category == null || category <= 0 || prefix <= 0) {
        unresolved.add(device.name);
        continue;
      }
      final files = groups.putIfAbsent(category, () => {});
      final match = files.putIfAbsent(file.id, () => (file: file, devices: []));
      match.devices.add(device);
    }
  }
  final choices = <int, List<CreatorBandBbsTarget>>{
    for (final group in groups.entries)
      group.key: [
        for (final candidate in group.value.values)
          CreatorBandBbsTarget(
            categoryId: group.key,
            categoryName:
                titles[group.key] ??
                candidate.devices.map((d) => d.name).join(' / '),
            prefixId: prefix,
            packageId: candidate.file.packageId,
            packageName: candidate.file.name,
            fileId:
                candidate.devices
                    .map((device) => device.astroBoxId)
                    .where((id) => id.isNotEmpty)
                    .firstOrNull ??
                candidate.file.id,
            version: candidate.file.version,
            deviceNames: candidate.devices.map((d) => d.name).toList(),
            deviceIds: candidate.devices
                .where((d) => d.astroBoxId.isNotEmpty)
                .map((d) => d.astroBoxId)
                .toList(),
          ),
      ],
  };
  final selected = <CreatorBandBbsTarget>[];
  var ambiguous = false;
  for (final group in choices.entries) {
    final chosen = group.value
        .where((file) => file.fileId == selectedFiles[group.key])
        .firstOrNull;
    if (chosen != null) {
      selected.add(chosen);
    } else if (group.value.length == 1) {
      selected.add(group.value.single);
    } else {
      ambiguous = true;
    }
  }
  return CreatorPublicationPlan(
    deviceNames: names.toList(),
    astroBoxDeviceIds: astroIds.toList(),
    bandBbsTargets: unresolved.isEmpty ? selected : const [],
    bandBbsChoices: choices,
    unmappedDeviceNames: unresolved.toList(),
    bandBbsProblem: unresolved.isNotEmpty
        ? CreatorBandBbsPlanProblem.unmappedDevices
        : ambiguous
        ? CreatorBandBbsPlanProblem.sharedCategoryArtifacts
        : selected.isEmpty
        ? CreatorBandBbsPlanProblem.noDevices
        : null,
  );
}

List<({int id, String title})> _flattenCategories(
  List<Map<String, Object?>> roots, {
  bool leavesOnly = true,
}) {
  final result = <({int id, String title})>[];
  void visit(Map<String, Object?> node) {
    final id = (node['id'] as num?)?.toInt() ?? 0;
    final title = node['title']?.toString().trim() ?? '';
    final children = (node['children'] as List? ?? const []);
    if (id > 0 && title.isNotEmpty && (!leavesOnly || children.isEmpty)) {
      result.add((id: id, title: title));
    }
    for (final child in children) {
      if (child is Map) visit(child.cast<String, Object?>());
    }
  }

  for (final root in roots) {
    visit(root);
  }
  return result;
}
