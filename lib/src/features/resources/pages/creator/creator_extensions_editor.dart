import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/utils/picked_file.dart';
import 'package:oronbox/src/app/widgets/dialog_helper.dart';
import 'package:oronbox/src/commands/command_protocol.dart';
import 'package:oronbox/src/features/resources/domain/creator_workspace.dart';
import 'package:oronbox/src/features/resources/services/resource_image_processor.dart';
import 'package:oronbox/src/host/application_host_provider.dart';

import 'creator_shared.dart';
import 'creator_extension_media_card.dart';
import 'creator_recommendation_picker.dart';

import 'package:oronbox/src/features/resources/domain/community_resource.dart';
import 'package:oronbox/src/features/resources/services/resource_payload_analyzer.dart';
import 'package:oronbox/src/features/resources/widgets/resource_update_logs_editor.dart';

part 'creator_extensions_translation.dart';
part 'creator_extensions_trial.dart';
part 'creator_extensions_recommendation.dart';

class CreatorExtensionsEditor extends ConsumerStatefulWidget {
  const CreatorExtensionsEditor({
    super.key,
    required this.value,
    required this.devices,
    required this.resourceKind,
    required this.analyzePayload,
    required this.onInvalidPackage,
    required this.onChanged,
    required this.onAsset,
    this.loadAsset,
    this.assetBaseUrl = '',
  });
  final Map<String, dynamic> value;
  final List<CreatorDevice> devices;
  final CreatorResourceKind resourceKind;
  final ResourcePayloadAnalysis? Function({
    required String fileName,
    required Uint8List bytes,
  })
  analyzePayload;
  final VoidCallback onInvalidPackage;
  final ValueChanged<Map<String, dynamic>> onChanged;
  final void Function(String, Uint8List) onAsset;
  final Future<Uint8List?> Function(String path)? loadAsset;
  final String assetBaseUrl;
  @override
  ConsumerState<CreatorExtensionsEditor> createState() =>
      _CreatorExtensionsEditorState();
}

class _CreatorExtensionsEditorState
    extends ConsumerState<CreatorExtensionsEditor> {
  bool _choosingRecommendation = false;
  final _pickedImages = <String, Uint8List>{};
  void _set(String key, Object? value) {
    final next = {...widget.value};
    if (value == null || value is Map && value.isEmpty) {
      next.remove(key);
    } else {
      next[key] = value;
    }
    widget.onChanged(next);
  }

  Map<String, dynamic> _map(Object? value) =>
      value is Map ? Map<String, dynamic>.from(value) : {};
  Future<String?> _pick({bool image = false}) async {
    final picked = await pickFileData(loadBytes: true);
    if (picked == null) return null;
    var bytes = await picked.readAsBytes();
    if (bytes == null) return null;
    String extension = picked.name.split('.').last.toLowerCase();
    if (image) {
      final processed = await processResourceImage(
        bytes,
        maxDimension: creatorMediaMaxDimension,
      );
      if (processed == null) return null;
      bytes = processed.bytes;
      extension = 'webp';
    }
    if (!RegExp(r'^[a-z0-9]+$').hasMatch(extension)) extension = 'bin';
    final path = 'extensions/${sha256.convert(bytes)}.$extension';
    if (!mounted) return null;
    _pickedImages[path] = bytes;
    widget.onAsset(path, bytes);
    return path;
  }

  Future<Uint8List?> _loadImage(String path) async =>
      _pickedImages[path] ?? await widget.loadAsset?.call(path);

  String _imageUrl(String path) => widget.assetBaseUrl.isEmpty
      ? path
      : Uri.parse(widget.assetBaseUrl).resolve(path).toString();

  bool _validateTrialPackage(Uint8List bytes, String fileName) {
    final analysis = widget.analyzePayload(fileName: fileName, bytes: bytes);
    final expected = switch (widget.resourceKind) {
      CreatorResourceKind.quickApp => LocalDeviceInstallType.app,
      CreatorResourceKind.watchface => LocalDeviceInstallType.watchface,
      CreatorResourceKind.canopus => LocalDeviceInstallType.canopus,
      CreatorResourceKind.resPack => LocalDeviceInstallType.resPack,
    };
    return analysis != null &&
        analysis.platform == ResourcePlatform.vela &&
        analysis.type == expected;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bundles = _map(widget.value['bundledResources']);
    final translations = _map(widget.value['i18n']);
    final trials = _map(widget.value['trialDownloads']);
    Widget section(String title, VoidCallback add, List<Widget> rows) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: CreatorEditorCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    IconButton(
                      onPressed: add,
                      icon: const Icon(Icons.add),
                      tooltip: l10n.add,
                    ),
                  ],
                ),
                ...rows,
              ],
            ),
          ),
        );
    return Column(
      children: [
        section(l10n.resourceRecommendations, _recommendation, [
          for (final group in ['recommended', 'required'])
            for (final row in (bundles[group] as List? ?? []).whereType<Map>())
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  row['type'] == 'plugin'
                      ? Icons.extension_outlined
                      : Icons.apps_outlined,
                ),
                title: Text((row['name'] ?? row['id']).toString()),
                subtitle: Text(
                  group == 'required'
                      ? l10n.resourceRequiredInstall
                      : l10n.resourceRecommendations,
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: l10n.delete,
                  onPressed: () {
                    bundles[group] = [...bundles[group] as List]..remove(row);
                    _set('bundledResources', bundles);
                  },
                ),
              ),
        ]),
        section(l10n.creatorTranslations, _translation, [
          for (final language in translations.keys)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(language),
              subtitle: Text(
                _map(translations[language])['name']?.toString() ?? '',
              ),
              onTap: () => _translation(language),
              trailing: IconButton(
                icon: const Icon(Icons.close),
                tooltip: l10n.delete,
                onPressed: () {
                  translations.remove(language);
                  _set('i18n', translations);
                },
              ),
            ),
        ]),
        section(l10n.creatorTrialFiles, _trial, [
          for (final device in trials.keys)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                widget.devices
                        .where((item) => item.astroBoxId == device)
                        .firstOrNull
                        ?.name ??
                    device,
              ),
              subtitle: Text(_map(trials[device])['version']?.toString() ?? ''),
              onTap: () => _trial(device),
              trailing: IconButton(
                icon: const Icon(Icons.close),
                tooltip: l10n.delete,
                onPressed: () {
                  trials.remove(device);
                  _set('trialDownloads', trials);
                },
              ),
            ),
        ]),
      ],
    );
  }
}
