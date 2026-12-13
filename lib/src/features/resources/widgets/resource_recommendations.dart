import 'package:oronbox/src/app/widgets/network_img_layer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/utils/error_localization.dart';
import 'package:oronbox/src/app/widgets/dialog_helper.dart';
import 'package:oronbox/src/commands/command_protocol.dart';
import 'package:oronbox/src/data/astrobox/models/astrobox_manifest_extensions.dart';
import 'package:oronbox/src/data/community/community_source.dart';
import 'package:oronbox/src/features/devices/controllers/device_manager.dart';
import 'package:oronbox/src/device/xiaomi/xiaomi_device_catalog.dart';
import 'package:oronbox/src/features/resources/application/resource_catalog_providers.dart';
import 'package:oronbox/src/features/resources/domain/community_resource.dart';
import 'package:oronbox/src/features/resources/services/download_queue_notifier.dart';
import 'package:oronbox/src/host/application_host_provider.dart';

import 'resource_detail_actions.dart';
import 'resource_external_link.dart';

class ResourceRecommendations extends StatefulWidget {
  const ResourceRecommendations({super.key, required this.extensions});
  final Map<String, dynamic> extensions;
  @override
  State<ResourceRecommendations> createState() =>
      _ResourceRecommendationsState();
}

class _ResourceRecommendationsState extends State<ResourceRecommendations> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final entries = AstroBoxManifestExtensions(widget.extensions)
          .recommendations;
      if (entries.isEmpty) return;
      final l10n = AppLocalizations.of(context)!;
      OronBoxDialog.show<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.resourceRecommendations),
          content: SizedBox(
            width: 420,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 400),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.resourceRecommendationsMessage),
                    for (final required in [false, true])
                      if (entries.any(
                        (entry) => entry.required == required,
                      )) ...[
                        const SizedBox(height: 16),
                        Text(
                          required
                              ? l10n.resourceRequiredInstall
                              : l10n.resourceRecommendations,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 4),
                        for (final entry in entries.where(
                          (entry) => entry.required == required,
                        ))
                          _RecommendationRow(
                            key: ValueKey(entry),
                            entry: entry,
                          ),
                      ],
                  ],
                ),
              ),
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.resourceContinue),
            ),
          ],
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

class _RecommendationRow extends ConsumerStatefulWidget {
  const _RecommendationRow({super.key, required this.entry});
  final AstroBoxRecommendation entry;
  @override
  ConsumerState<_RecommendationRow> createState() => _RecommendationRowState();
}

class _RecommendationRowState extends ConsumerState<_RecommendationRow> {
  CommunityResourceDetail? _detail;
  Map? _plugin;
  Object? _error;
  bool _loading = true, _busy = false, _installed = false, _queued = false;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      if (widget.entry.isPlugin) {
        final result = await ref
            .read(applicationHostProvider)
            .execute(
              const OronBoxCommand(
                method: 'plugin.repository.catalog',
                params: {'source': 'astrobox_ng'},
              ),
            );
        if (!result.ok) throw result.error!;
        _plugin = (result.value as List)
            .whereType<Map>()
            .where(
              (item) =>
                  item['name'] == widget.entry.id ||
                  item['id'] == widget.entry.id,
            )
            .firstOrNull;
        if (_plugin == null) {
          throw const FormatException('Plugin is unavailable');
        }
        _installed = _plugin!['installed'] == true;
      } else {
        _detail = await ref.read(
          communityResourceDetailProvider(
            ResourceRef(
              source: CommunitySourceId.astroboxRepo,
              id: widget.entry.id,
            ),
          ).future,
        );
        final device = ref.read(deviceManagerProvider);
        _installed =
            device.watchfaces.any((face) => face.id == widget.entry.id) ||
            device.apps.any((app) => app.packageName == widget.entry.id);
      }
    } catch (error) {
      _error = error;
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _install() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (_plugin != null) {
        final result = await ref
            .read(applicationHostProvider)
            .execute(
              OronBoxCommand(
                method: 'plugin.repository.install',
                params: {
                  'source': 'astrobox_ng',
                  'id': _plugin!['id'],
                  'expectedVersion': _plugin!['version'],
                },
              ),
            );
        if (!result.ok) throw result.error!;
        if (mounted) setState(() => _installed = true);
      } else if (_detail case final detail?) {
        final codename = normalizeXiaomiWearableCodename(
          ref.read(deviceManagerProvider).currentDevice?.codename,
        );
        final choice = preferredResourceInstallChoice(
          detail,
          buildResourceInstallChoices(
            detail,
            locale: Localizations.localeOf(context),
          ),
          codename,
        );
        if (choice == null) {
          throw const FormatException('No compatible device file');
        }
        if (choice.file.purchaseRequired) {
          await showAstroBoxResourcePurchaseDialog(context, detail.ref);
          return;
        }
        ref
            .read(downloadQueueProvider.notifier)
            .enqueue(
              resource: detail,
              file: choice.file,
              codename: choice.codename.isEmpty ? codename : choice.codename,
            );
        if (mounted) setState(() => _queued = true);
      }
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: NetworkImgLayer(
        src: _detail?.iconUrl?.toString() ?? _plugin?['iconUrl']?.toString(),
        width: 40,
        height: 40,
      ),
      title: Text(
        _detail?.name ?? _plugin?['name']?.toString() ?? widget.entry.id,
      ),
      subtitle: _error == null
          ? Text(_detail?.version ?? _plugin?['version']?.toString() ?? '')
          : Text(
              localizedErrorMessage(l10n, _error!),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
      trailing: _loading || _busy
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : TextButton(
              onPressed:
                  _queued || _installed || (_detail == null && _plugin == null)
                  ? null
                  : _install,
              child: Text(
                _installed
                    ? l10n.pluginInstalled
                    : _queued
                    ? l10n.productInQueue
                    : l10n.install,
              ),
            ),
    );
  }
}
