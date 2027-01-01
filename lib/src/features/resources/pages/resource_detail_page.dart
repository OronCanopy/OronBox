import 'package:oronbox/src/features/resources/widgets/resource_recommendations.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/utils/error_localization.dart';
import 'package:oronbox/src/app/widgets/app_state_view.dart';
import 'package:oronbox/src/app/widgets/horizontal_scroller.dart';
import 'package:oronbox/src/app/widgets/network_img_layer.dart';
import 'package:oronbox/src/app/widgets/page_container.dart';
import 'package:oronbox/src/app/widgets/sys_app_bar.dart';
import 'package:oronbox/src/core/constants/style_constants.dart';
import 'package:oronbox/src/data/community/community_source.dart';
import 'package:oronbox/src/features/devices/controllers/device_manager.dart';
import 'package:oronbox/src/features/resources/application/resource_catalog_providers.dart';
import 'package:oronbox/src/features/resources/domain/community_resource.dart';
import 'package:oronbox/src/features/resources/services/download_queue_notifier.dart';
import 'package:oronbox/src/features/resources/widgets/community_html_content.dart';
import 'package:oronbox/src/features/resources/widgets/resource_detail_header.dart';
import 'package:oronbox/src/features/resources/widgets/resource_detail_actions.dart';
import 'package:oronbox/src/features/resources/widgets/resource_external_link.dart';

import 'package:oronbox/src/app/widgets/markdown_style_sheet.dart';

class ResourceDetailPage extends ConsumerStatefulWidget {
  const ResourceDetailPage({super.key, required this.resource});
  final CommunityResource resource;

  @override
  ConsumerState<ResourceDetailPage> createState() => _ResourceDetailPageState();
}

class _ResourceDetailPageState extends ConsumerState<ResourceDetailPage> {
  Animation<double>? _entryAnimation;
  bool _entered = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animation = ModalRoute.of(context)?.animation;
    if (identical(animation, _entryAnimation)) return;
    _entryAnimation?.removeStatusListener(_onEntryStatus);
    _entryAnimation = animation;
    _entered = animation == null || animation.isCompleted;
    animation?.addStatusListener(_onEntryStatus);
  }

  void _onEntryStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && !_entered) {
      setState(() => _entered = true);
    }
  }

  @override
  void dispose() {
    _entryAnimation?.removeStatusListener(_onEntryStatus);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final resource = widget.resource;
    final l10n = AppLocalizations.of(context)!;
    final detail = ref.watch(communityResourceDetailProvider(resource.ref));
    final visibleResource = _entered ? detail.value ?? resource : resource;
    return Scaffold(
      appBar: SysAppBar(secondary: true, title: Text(l10n.resourceDetails)),
      body: ListView(
        padding: EdgeInsets.only(
          bottom: bottomContentPadding(context, extra: 24),
        ),
        children: [
          ResourceDetailHeader(
            resource: visibleResource,
            mediaResource: resource.iconUrl != null || resource.coverUrl != null
                ? resource
                : visibleResource,
            animateCover: resource.coverUrl != null,
            animateIcon: resource.iconUrl != null,
          ),
          if (_entered)
            detail.when(
              loading: () => const PageContainer(
                padding: EdgeInsets.symmetric(
                  horizontal: StyleConstants.pagePadding,
                  vertical: 20,
                ),
                child: _DelayedLoadingIndicator(),
              ),
              error: (error, _) => PageContainer(
                padding: const EdgeInsets.all(StyleConstants.pagePadding),
                child: ErrorStateView(
                  message: localizedErrorMessage(l10n, error),
                  onRetry: () => ref.invalidate(
                    communityResourceDetailProvider(resource.ref),
                  ),
                ),
              ),
              data: (value) => _DetailContent(detail: value),
            ),
        ],
      ),
    );
  }
}

class _DelayedLoadingIndicator extends StatefulWidget {
  const _DelayedLoadingIndicator();

  @override
  State<_DelayedLoadingIndicator> createState() =>
      _DelayedLoadingIndicatorState();
}

class _DelayedLoadingIndicatorState extends State<_DelayedLoadingIndicator> {
  Timer? _timer;
  var _visible = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 500), () {
      if (mounted) setState(() => _visible = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: Durations.short4,
    child: _visible
        ? const LinearProgressIndicator(key: ValueKey('detail-progress'))
        : const SizedBox.shrink(key: ValueKey('detail-progress-delay')),
  );
}

class _DetailContent extends ConsumerStatefulWidget {
  const _DetailContent({required this.detail});
  final CommunityResourceDetail detail;

  @override
  ConsumerState<_DetailContent> createState() => _DetailContentState();
}

class _DetailContentState extends ConsumerState<_DetailContent> {
  bool _accessNoticeShowing = false;

  CommunityResourceDetail get detail => widget.detail;
  @override
  Widget build(BuildContext context) {
    ref.listen(downloadQueueProvider, (previous, next) {
      if (_accessNoticeShowing || ModalRoute.of(context)?.isCurrent == false) {
        return;
      }
      for (final task in next) {
        if (task.resource.ref != detail.ref ||
            task.status != ResourceTaskStatus.failed ||
            !isAstroBoxResourcePurchaseRequired(task.error)) {
          continue;
        }
        final old = previous?.where((item) => item.id == task.id).firstOrNull;
        if (old?.status == task.status && old?.error == task.error) continue;
        _accessNoticeShowing = true;
        unawaited(
          showAstroBoxResourcePurchaseDialog(
            context,
            detail.ref,
          ).whenComplete(() => _accessNoticeShowing = false),
        );
        break;
      }
    });
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final deviceNames = {
      for (final device
          in ref
                  .watch(
                    communityCatalogDevicesProviderForSource(detail.ref.source),
                  )
                  .value ??
              const <CommunityResourceDevice>[])
        device.codename: device.name,
    };
    final deviceState = ref.watch(deviceManagerProvider);
    final current = deviceState.currentDevice;
    final currentCodename = current?.codename ?? '';
    final isBandBbs = detail.ref.source == CommunitySourceId.bandbbs;
    final isHuami = detail.ref.source == CommunitySourceId.huamiAppStore;
    final deviceSource = isHuami
        ? ref.read(deviceManagerProvider.notifier).currentZeppOsDeviceSource
        : null;
    final previews = isBandBbs
        ? detail.previewImages
              .where(
                (image) => !detail.content.value.contains(image.url.toString()),
              )
              .toList()
        : detail.previewImages;
    return PageContainer(
      padding: const EdgeInsets.all(StyleConstants.pagePadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (detail.summary.isNotEmpty &&
              detail.summary != detail.content.value) ...[
            Text(
              detail.summary,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (!isBandBbs &&
              (isHuami
                  ? deviceSource != null
                  : currentCodename.isNotEmpty)) ...[
            ResourceCompatibility(
              detail: detail,
              codename: deviceSource?.toString() ?? currentCodename,
              currentKind: current?.profile.kind,
            ),
            const SizedBox(height: 12),
          ],
          ResourceDetailActions(
            detail: detail,
            currentCodename: currentCodename,
            currentKind: current?.profile.kind,
          ),
          if (detail.links.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final link in detail.links)
                  TextButton.icon(
                    onPressed: () =>
                        openResourceExternalLink(context, link.url),
                    icon: const Icon(Icons.link_outlined),
                    label: Text(link.title),
                  ),
              ],
            ),
          ],
          if (previews.isNotEmpty && !isBandBbs) ...[
            const SizedBox(height: 24),
            _PreviewGallery(previews: previews),
          ],
          if (detail.content.value.trim().isNotEmpty) ...[
            const SizedBox(height: 24),
            Text(
              AppLocalizations.of(context)!.description,
              style: theme.textTheme.titleMediumEmphasized,
            ),
            const SizedBox(height: 12),
            switch (detail.content.format) {
              ResourceContentFormat.markdown => MarkdownBody(
                data: detail.content.value,
                selectable: true,
                styleSheet: markdownStyleSheetFromTheme(theme).copyWith(
                  p: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                    height: 1.55,
                  ),
                ),
                onTapLink: (_, href, _) {
                  final uri = Uri.tryParse(href ?? '');
                  if (uri != null &&
                      (uri.scheme == 'https' || uri.scheme == 'http')) {
                    openResourceExternalLink(context, uri);
                  }
                },
              ),
              ResourceContentFormat.html => CommunityHtmlContent(
                html: detail.content.value,
                baseUri: detail.content.baseUri,
                onOpenLink: (uri) => openResourceExternalLink(context, uri),
              ),
              ResourceContentFormat.plainText => SelectableText(
                detail.content.value,
                style: theme.textTheme.bodyLarge,
              ),
            },
          ],
          if (previews.isNotEmpty && isBandBbs) ...[
            const SizedBox(height: 24),
            _PreviewGallery(previews: previews),
          ],
          if (detail.files.any((file) => file.updateLogs.isNotEmpty)) ...[
            const SizedBox(height: 24),
            Text(
              l10n.resourceUpdateLogs,
              style: theme.textTheme.titleMediumEmphasized,
            ),
            for (final file in detail.files.where(
              (file) => file.updateLogs.isNotEmpty,
            )) ...[
              const SizedBox(height: 12),
              Text(
                _resourceFileLabel(file, deviceNames),
                style: theme.textTheme.titleSmall,
              ),
              for (final entry in file.updateLogs) ...[
                const SizedBox(height: 8),
                if (entry.version.isNotEmpty)
                  Text(entry.version, style: theme.textTheme.labelLarge),
                if (entry.content.isNotEmpty) SelectableText(entry.content),
              ],
            ],
          ],
          ResourceRecommendations(
            key: ValueKey(detail.ref.key),
            extensions: detail.extensions,
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

String _resourceFileLabel(
  CommunityResourceFile file,
  Map<String, String> deviceNames,
) {
  final names = file.supportedDevices
      .map((codename) => deviceNames[codename])
      .whereType<String>()
      .where((name) => name.trim().isNotEmpty)
      .toSet()
      .toList(growable: false);
  if (names.isNotEmpty) return names.join('、');
  return file.label;
}

class _PreviewGallery extends StatelessWidget {
  const _PreviewGallery({required this.previews});
  final List<CommunityResourceImage> previews;

  static const _height = 240.0;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.preview,
          style: Theme.of(context).textTheme.titleMediumEmphasized,
        ),
        const SizedBox(height: 10),
        HorizontalScroller(
          height: _height,
          spacing: 12,
          children: [
            for (final image in previews)
              ClipRRect(
                borderRadius: BorderRadius.circular(StyleConstants.radiusSmall),
                child: _sized(image)
                    ? NetworkImgLayer(
                        src: image.url.toString(),
                        width: _height * _aspectOf(image),
                        height: _height,
                        fit: BoxFit.contain,
                      )
                    : NetworkImgAutoWidth(
                        src: image.url.toString(),
                        height: _height,
                      ),
              ),
          ],
        ),
      ],
    );
  }

  bool _sized(CommunityResourceImage image) =>
      image.width != null && image.height != null && image.height! > 0;

  double _aspectOf(CommunityResourceImage image) {
    final width = image.width;
    final height = image.height;
    if (width == null || height == null || height <= 0) return 3 / 2;
    return width / height;
  }
}
