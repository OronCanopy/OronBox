import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/utils/error_localization.dart';
import 'package:oronbox/src/app/widgets/app_scaffold_messenger.dart';
import 'package:oronbox/src/app/widgets/network_img_layer.dart';

class CreatorExtensionMediaCard extends StatefulWidget {
  const CreatorExtensionMediaCard({
    super.key,
    required this.title,
    required this.path,
    required this.load,
    required this.imageUrl,
    required this.onPick,
    required this.onRemove,
    this.enabled = true,
  });
  final bool enabled;
  final String title;
  final String? path;
  final Future<Uint8List?> Function(String path) load;
  final String Function(String path) imageUrl;
  final Future<void> Function() onPick;
  final VoidCallback? onRemove;

  @override
  State<CreatorExtensionMediaCard> createState() =>
      _CreatorExtensionMediaCardState();
}

class _CreatorExtensionMediaCardState extends State<CreatorExtensionMediaCard> {
  Future<Uint8List?>? _bytes;
  bool _picking = false;
  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant CreatorExtensionMediaCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path != widget.path) _load();
  }

  void _load() =>
      _bytes = widget.path == null ? null : widget.load(widget.path!);

  Future<void> _pick() async {
    if (_picking || !widget.enabled) return;
    setState(() => _picking = true);
    try {
      await widget.onPick();
    } catch (error) {
      if (mounted) {
        appScaffoldMessengerOf(context).showSnackBar(
          SnackBar(
            content: Text(
              localizedErrorMessage(AppLocalizations.of(context)!, error),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 112,
              child: FutureBuilder<Uint8List?>(
                future: _bytes,
                builder: (context, snapshot) {
                  final bytes = snapshot.data;
                  if (bytes != null) {
                    return Image.memory(
                      bytes,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) =>
                          const Icon(Icons.broken_image_outlined),
                    );
                  }
                  if (_picking ||
                      snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  return NetworkImgLayer(
                    src: widget.path == null
                        ? ''
                        : widget.imageUrl(widget.path!),
                    height: 112,
                    fit: BoxFit.cover,
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(widget.title, style: Theme.of(context).textTheme.titleSmall),
          Wrap(
            spacing: 8,
            children: [
              TextButton.icon(
                onPressed: _picking || !widget.enabled ? null : _pick,
                icon: const Icon(Icons.file_upload_outlined, size: 18),
                label: Text(widget.path == null ? l10n.add : l10n.replace),
              ),
              if (widget.onRemove != null)
                TextButton.icon(
                  onPressed: _picking || !widget.enabled
                      ? null
                      : widget.onRemove,
                  style: TextButton.styleFrom(foregroundColor: colors.error),
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: Text(l10n.delete),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
