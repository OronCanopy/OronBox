import 'dart:convert';

import 'package:cross_file/cross_file.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/widgets/app_scaffold_messenger.dart';
import 'package:oronbox/src/commands/command_protocol.dart';

import '../domain/plugin_package.dart';
import '../domain/plugin_permission.dart';

import 'plugin_icon.dart';
import 'plugin_summary.dart';

Future<bool> confirmPluginInstall({
  required BuildContext context,
  required String name,
  required List<String> permissions,
  required bool updating,
  String author = '',
  String version = '',
  String description = '',
  String? runtime,
  Widget? icon,
  bool installed = false,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final declared = permissions
      .where((permission) => !isRetiredPluginPermission(permission))
      .toList(growable: false);
  return await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: SizedBox(
            width: 420,
            child: PluginSummary(
              name: name,
              author: author,
              version: version,
              runtime: runtime,
              icon: icon ?? const Icon(Icons.extension_outlined, size: 56),
            ),
          ),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (description.trim().isNotEmpty) ...[
                    Text(description),
                    const SizedBox(height: 16),
                  ],
                  Text(
                    l10n.pluginDeclaredPermissions,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  if (declared.isEmpty)
                    Text(
                      l10n.pluginNoPermissions,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    )
                  else
                    ...declared.map(
                      (permission) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Text(permission),
                      ),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: installed && !updating
                  ? null
                  : () => Navigator.pop(context, true),
              child: Text(
                updating
                    ? l10n.update
                    : installed
                    ? l10n.pluginUpToDate
                    : l10n.install,
              ),
            ),
          ],
        ),
      ) ??
      false;
}

Future<bool> confirmLocalPluginInstall(
  BuildContext context,
  OronBoxCommandBus host,
  XFile file, {
  required bool allowResourceZip,
}) async {
  final bytes = await file.readAsBytes();
  late final PluginPackage package;
  try {
    package = const PluginPackageReader().read(bytes);
  } on PluginPackageInvalid {
    if (allowResourceZip) return false;
    rethrow;
  }
  final listResult = await host.execute(
    const OronBoxCommand(
      method: 'plugin.list',
      params: {'includeIcons': false},
    ),
  );
  if (!listResult.ok) {
    throw listResult.error!;
  }
  final manifest = package.manifest;
  final updating = (listResult.value as List? ?? const []).whereType<Map>().any(
    (plugin) => plugin['id']?.toString() == manifest.id,
  );
  if (!context.mounted ||
      !await confirmPluginInstall(
        context: context,
        name: manifest.name,
        author: manifest.author,
        version: manifest.version,
        description: manifest.description,
        runtime: manifest.runtime.manifestValue,
        icon: PluginIcon(
          base64: manifest.iconPath == null
              ? null
              : base64Encode(package.files[manifest.iconPath] ?? const []),
          size: 56,
        ),
        permissions: manifest.permissions,
        updating: updating,
      )) {
    return true;
  }
  final result = await host.execute(
    OronBoxCommand(
      method: 'plugin.install',
      params: {'bytes': base64Encode(bytes), 'includeIcon': false},
    ),
  );
  if (!result.ok) {
    throw result.error!;
  }
  if (context.mounted) {
    final l10n = AppLocalizations.of(context)!;
    appScaffoldMessengerOf(context).showSnackBar(
      SnackBar(content: Text('${manifest.name}: ${l10n.pluginInstalled}')),
    );
  }
  return true;
}
