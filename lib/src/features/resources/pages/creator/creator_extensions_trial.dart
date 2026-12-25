part of 'creator_extensions_editor.dart';

extension _CreatorExtensionsTrial on _CreatorExtensionsEditorState {
  Future<void> _trial([String? existing]) async {
    final l10n = AppLocalizations.of(context)!;
    final downloads = _map(widget.value['trialDownloads']);
    final devices = {
      for (final item in widget.devices)
        if (item.astroBoxId.isNotEmpty) item.astroBoxId: item,
    };
    if (devices.isEmpty && existing == null) return;
    var device = existing ?? devices.keys.first;
    var changedFile = false;
    var previous = _map(downloads[device]);
    var updateLogs = (previous['updatelogs'] as List? ?? const [])
        .whereType<Map>()
        .map(ResourceUpdateLog.fromJson)
        .toList();
    String? path = previous['file_name']?.toString();
    String? displayName = previous['displayName']?.toString();
    String? digest;
    String fileLabel() {
      if (displayName?.isNotEmpty == true) return displayName!;
      final name = path?.split('/').last ?? '';
      return name.isEmpty || RegExp(r'^[a-f0-9]{64}\.').hasMatch(name)
          ? l10n.creatorTrialFileSelected
          : name;
    }

    final version = TextEditingController(
      text: previous['version']?.toString(),
    );
    void selectDevice(String value) {
      device = value;
      previous = _map(downloads[value]);
      path = previous['file_name']?.toString();
      displayName = previous['displayName']?.toString();
      version.text = previous['version']?.toString() ?? '';
      updateLogs = (previous['updatelogs'] as List? ?? const [])
          .whereType<Map>()
          .map(ResourceUpdateLog.fromJson)
          .toList();
      changedFile = false;
      digest = null;
    }

    TransitionRoute<dynamic>? dialogRoute;
    try {
      final accepted = await OronBoxDialog.show<bool>(
        context: context,
        builder: (context) {
          dialogRoute = ModalRoute.of(context) as TransitionRoute<dynamic>?;
          return StatefulBuilder(
            builder: (context, update) => AlertDialog(
              title: Text(l10n.creatorTrialFiles),
              scrollable: true,
              content: SizedBox(
                width: 420,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: device,
                      items: [
                        for (final id in {
                          ...devices.keys,
                          if (existing != null) existing,
                        })
                          DropdownMenuItem(
                            value: id,
                            child: Text(devices[id]?.name ?? id),
                          ),
                      ],
                      onChanged: existing == null
                          ? (value) => update(() => selectDevice(value!))
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: version,
                      decoration: InputDecoration(labelText: l10n.version),
                    ),
                    TextButton.icon(
                      onPressed: () async {
                        final targetDevice = device;
                        final entries = await showResourceUpdateLogsEditor(
                          context,
                          updateLogs,
                        );
                        if (entries != null &&
                            context.mounted &&
                            device == targetDevice) {
                          update(() => updateLogs = entries);
                        }
                      },
                      icon: const Icon(Icons.notes_outlined),
                      label: Text(l10n.resourceUpdateLogs),
                    ),
                    TextButton.icon(
                      onPressed: () async {
                        final targetDevice = device;
                        final picked = await pickFileData(loadBytes: true);
                        if (picked == null ||
                            !context.mounted ||
                            device != targetDevice) {
                          return;
                        }
                        final bytes = await picked.readAsBytes();
                        if (bytes == null ||
                            !context.mounted ||
                            device != targetDevice) {
                          return;
                        }
                        if (!_validateTrialPackage(bytes, picked.name)) {
                          widget.onInvalidPackage();
                          return;
                        }
                        var extension = picked.name
                            .split('.')
                            .last
                            .toLowerCase();
                        if (!RegExp(r'^[a-z0-9]+$').hasMatch(extension)) {
                          extension = 'bin';
                        }
                        final selected =
                            'extensions/${sha256.convert(bytes)}.$extension';
                        widget.onAsset(selected, bytes);
                        update(() {
                          path = selected;
                          displayName = picked.name;
                          digest = sha256.convert(bytes).toString();
                          changedFile = true;
                        });
                      },
                      icon: const Icon(Icons.upload_file_outlined),
                      label: Text(
                        path == null && previous['url'] == null
                            ? l10n.creatorAddArtifact
                            : fileLabel(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(l10n.cancel),
                ),
                FilledButton(
                  onPressed: path == null && previous['url'] == null
                      ? null
                      : () => Navigator.pop(context, true),
                  child: Text(l10n.save),
                ),
              ],
            ),
          );
        },
      );
      if (accepted == true && mounted) {
        downloads[device] = {
          ...previous,
          if (path != null) 'file_name': path,
          if (changedFile) ...{
            'url': null,
            'displayName': displayName,
            'sha256': digest,
          },
          'version': version.text.trim(),
          'updatelogs': updateLogs.map((entry) => entry.toJson()).toList(),
        };
        _set('trialDownloads', downloads);
      }
    } finally {
      await dialogRoute?.completed;
      version.dispose();
    }
  }
}
