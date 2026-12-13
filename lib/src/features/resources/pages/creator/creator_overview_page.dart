import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/utils/error_localization.dart';
import 'package:oronbox/src/app/widgets/app_state_view.dart';
import 'package:oronbox/src/app/widgets/page_container.dart';
import 'package:oronbox/src/commands/command_protocol.dart';
import 'package:oronbox/src/host/application_host_provider.dart';

import 'creator_astrobox_login_dialog.dart';
import 'creator_shared.dart';
import 'creator_tab_body.dart';

import 'package:oronbox/src/core/constants/style_constants.dart';

class CreatorOverviewPage extends ConsumerStatefulWidget {
  const CreatorOverviewPage({super.key, this.refreshRevision = 0});
  final int refreshRevision;
  @override
  ConsumerState<CreatorOverviewPage> createState() =>
      _CreatorOverviewPageState();
}

class _CreatorOverviewPageState extends ConsumerState<CreatorOverviewPage> {
  final _refreshKey = GlobalKey<RefreshIndicatorState>();
  String _period = 'all', _resource = '';
  int _revision = 0;
  Map<String, dynamic>? _data;
  Object? _error;
  bool _loading = true;
  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant CreatorOverviewPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshRevision != widget.refreshRevision) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_loading) _refreshKey.currentState?.show();
      });
    }
  }

  Future<void> _load() async {
    final revision = ++_revision;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await ref
          .read(applicationHostProvider)
          .execute(
            OronBoxCommand(
              method: 'creator.overview',
              params: {'period': _period, 'resourceId': _resource},
            ),
          );
      if (!result.ok) throw result.error!;
      if (mounted && revision == _revision) {
        setState(() => _data = (result.value as Map).cast<String, dynamic>());
      }
    } catch (error) {
      if (mounted && revision == _revision) {
        setState(() {
          _error = error;
          _data = null;
        });
      }
    } finally {
      if (mounted && revision == _revision) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _revision++;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final data = _data ?? {};
    final overview = data['overview'] as Map? ?? {};
    final distributions = data['distributions'] as Map? ?? {};
    final top = data['topDownloads'] as Map? ?? {};
    final resources = (data['resources'] as List? ?? []).whereType<Map>();
    final loginRequired = data['loginRequired'] == true;
    final periods = {
      'all': l10n.creatorPeriodAll,
      '7d': l10n.creatorPeriod7,
      '30d': l10n.creatorPeriod30,
      '90d': l10n.creatorPeriod90,
    };
    final resourceOptions = {
      '': l10n.all,
      for (final row in resources) row['id'].toString(): row['name'].toString(),
    };
    final status = _loading && _data == null
        ? const Center(child: CircularProgressIndicator())
        : _error != null
        ? ErrorStateView(
            message: localizedErrorMessage(l10n, _error),
            onRetry: _load,
          )
        : loginRequired
        ? EmptyStateView(
            icon: Icons.account_circle_outlined,
            title: l10n.creatorOverviewLogin,
            action: FilledButton.tonal(
              onPressed: () async {
                try {
                  if (await showCreatorAstroBoxLogin(context) == true &&
                      mounted) {
                    await _load();
                  }
                } catch (error) {
                  if (context.mounted) showCreatorFailure(context, error);
                }
              },
              child: Text(l10n.creatorConnect),
            ),
          )
        : null;
    return CreatorTabBody(
      onRefresh: _load,
      refreshKey: _refreshKey,
      status: status,
      header: _data == null || loginRequired
          ? null
          : CreatorFilters(
              children: [
                _filter(periods, _period, (value) {
                  setState(() => _period = value);
                  _refreshKey.currentState?.show();
                }),
                _filter(resourceOptions, _resource, (value) {
                  setState(() => _resource = value);
                  _refreshKey.currentState?.show();
                }),
              ],
            ),
      sections: [
        _OverviewMetrics(
          values: {
            l10n.creatorTodayDownloads: overview['todayDownloads'],
            l10n.creatorWeekDownloads: overview['weekDownloads'],
            l10n.creatorDayChange:
                overview['dayOverDayChangeAccessible'] == true
                ? overview['dayOverDayChangeValue']
                : null,
            if (data['publishedCount'] != null)
              l10n.creatorPublishedCount: data['publishedCount'],
          },
        ),
        const SizedBox(height: StyleConstants.cardSpace),
        SectionCard(
          margin: const EdgeInsets.only(bottom: StyleConstants.cardSpace),
          child: Column(
            children: [
              _rank(l10n.creatorTopResource, top['topResource']),
              const SizedBox(height: StyleConstants.safeSpace),
              _rank(l10n.creatorTopDevice, top['topDevice']),
            ],
          ),
        ),
        if (data['distributionsAccessible'] == true) ...[
          _OverviewDistribution(
            title: l10n.creatorResourceDistribution,
            values: distributions['resources'],
          ),
          _OverviewDistribution(
            title: l10n.creatorDeviceDistribution,
            values: distributions['devices'],
          ),
        ] else
          SectionCard(child: Text(l10n.creatorStatisticsUnavailable)),
      ],
    );
  }

  Widget _filter(
    Map<String, String> options,
    String selected,
    ValueChanged<String> onSelected,
  ) => MenuAnchor(
    menuChildren: [
      for (final entry in options.entries)
        MenuItemButton(
          onPressed: () => onSelected(entry.key),
          child: Text(entry.value),
        ),
    ],
    builder: (context, controller, _) => FilterChip(
      selected: selected.isNotEmpty && selected != 'all',
      showCheckmark: false,
      avatar: const Icon(Icons.arrow_drop_down),
      label: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 160),
        child: Text(
          options[selected] ?? options.values.first,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      onSelected: _loading ? null : (_) => controller.open(),
    ),
  );

  Widget _rank(String label, Object? item) {
    final value = item as Map?;
    return Row(
      children: [
        Expanded(child: Text(label)),
        const SizedBox(width: StyleConstants.safeSpace),
        Expanded(
          child: Text(
            value?['name']?.toString() ?? '—',
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}

class _OverviewMetrics extends StatelessWidget {
  const _OverviewMetrics({required this.values});

  final Map<String, Object?> values;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final count =
          constraints.maxWidth >= 300 &&
              MediaQuery.textScalerOf(context).scale(14) <= 18
          ? 2
          : 1;
      final entries = values.entries.toList();
      return Column(
        spacing: StyleConstants.cardSpace,
        children: [
          for (var index = 0; index < entries.length; index += count)
            IntrinsicHeight(
              child: Row(
                spacing: StyleConstants.cardSpace,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final entry in entries.skip(index).take(count))
                    Expanded(
                      child: SectionCard(
                        margin: EdgeInsets.zero,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          spacing: StyleConstants.cardSpace,
                          children: [
                            Text(
                              entry.key,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            Text(
                              entry.value?.toString() ?? '—',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (count == 2 && entries.length - index == 1) const Spacer(),
                ],
              ),
            ),
        ],
      );
    },
  );
}

class _OverviewDistribution extends StatelessWidget {
  const _OverviewDistribution({required this.title, required this.values});

  final String title;
  final Object? values;

  @override
  Widget build(BuildContext context) {
    final rows = (values as List? ?? []).whereType<Map>().toList();
    final colors = Theme.of(context).colorScheme;
    return SectionCard(
      margin: const EdgeInsets.only(bottom: StyleConstants.cardSpace),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: StyleConstants.cardSpace,
        children: [
          SectionHeader(title: title),
          if (rows.isEmpty)
            Text(AppLocalizations.of(context)!.deviceHealthNoData),
          for (final row in rows)
            Column(
              spacing: StyleConstants.cardSpace,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(row['name']?.toString() ?? '—')),
                    const SizedBox(width: StyleConstants.cardSpace),
                    Text(row['downloads']?.toString() ?? '—'),
                  ],
                ),
                ClipRRect(
                  borderRadius: BorderRadius.circular(
                    StyleConstants.chipRadius,
                  ),
                  child: ColoredBox(
                    color: colors.surfaceContainerHighest,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FractionallySizedBox(
                        widthFactor: ((row['percentage'] as num? ?? 0) / 100)
                            .clamp(0, 1)
                            .toDouble(),
                        child: SizedBox(
                          height: 6,
                          child: ColoredBox(color: colors.primary),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
