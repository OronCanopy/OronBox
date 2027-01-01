import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/utils/error_localization.dart';
import 'package:oronbox/src/app/widgets/app_scaffold_messenger.dart';
import 'package:oronbox/src/app/widgets/app_state_view.dart';
import 'package:oronbox/src/app/widgets/page_container.dart';
import 'package:oronbox/src/app/widgets/page_section_switch.dart';
import 'package:oronbox/src/commands/command_protocol.dart';
import 'package:oronbox/src/core/constants/style_constants.dart';
import 'package:oronbox/src/data/community/community_source.dart';
import 'package:oronbox/src/host/application_host_provider.dart';

import '../../widgets/community_source_icon.dart';
import '../../widgets/resource_filter_row.dart';
import 'creator_astrobox_login_dialog.dart';
import 'creator_tab_body.dart';

final _filters =
    NotifierProvider.autoDispose<_OverviewFilters, (String, String)>(
      _OverviewFilters.new,
    );

class _OverviewFilters extends Notifier<(String, String)> {
  @override
  (String, String) build() => ('all', '');
  void select(String period, String resource) => state = (period, resource);
}

final _overview = FutureProvider.autoDispose<Map<String, dynamic>>((ref) async {
  final (period, resource) = ref.watch(_filters);
  final result = await ref
      .watch(applicationHostProvider)
      .execute(
        OronBoxCommand(
          method: 'creator.overview',
          params: {'period': period, 'resourceId': resource},
        ),
      );
  if (result.error?.code == 'astrobox_creator_login_required') {
    return {'loginRequired': true};
  }
  if (!result.ok) throw result.error!;
  return (result.value as Map).cast<String, dynamic>();
}, retry: (_, _) => null);

void _showError(BuildContext context, Object error) {
  appScaffoldMessengerOf(context).showSnackBar(
    SnackBar(
      content: Text(
        localizedErrorMessage(AppLocalizations.of(context)!, error),
      ),
    ),
  );
}

class CreatorOverviewActions extends ConsumerWidget {
  const CreatorOverviewActions({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(_overview);
    final data = state.value;
    if (data?['loginRequired'] == true || data == null && !state.hasError) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context)!;
    final name = data?['accountName'] as String?;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: l10n.refresh,
          icon: const Icon(Icons.refresh),
          onPressed: state.isLoading ? null : () => ref.invalidate(_overview),
        ),
        PopupMenuButton<void>(
          tooltip: l10n.creatorAstroBoxAccount,
          icon: const Icon(Icons.account_circle_outlined),
          itemBuilder: (_) => [
            if (name != null && name.isNotEmpty)
              PopupMenuItem(enabled: false, child: Text(name)),
            PopupMenuItem(
              onTap: () async {
                final result = await ref
                    .read(applicationHostProvider)
                    .execute(
                      const OronBoxCommand(
                        method: 'creator.astrobox.disconnect',
                      ),
                    );
                if (!context.mounted) return;
                if (!result.ok) {
                  _showError(context, result.error!);
                  return;
                }
                ref.invalidate(_filters);
                ref.invalidate(_overview);
              },
              child: Text(l10n.creatorAstroBoxLogout),
            ),
          ],
        ),
      ],
    );
  }
}

class CreatorOverviewPage extends ConsumerStatefulWidget {
  const CreatorOverviewPage({super.key});

  @override
  ConsumerState<CreatorOverviewPage> createState() =>
      _CreatorOverviewPageState();
}

class _CreatorOverviewPageState extends ConsumerState<CreatorOverviewPage> {
  bool _signingIn = false;

  Future<void> _login() async {
    if (_signingIn) return;
    setState(() => _signingIn = true);
    try {
      if (await showCreatorAstroBoxLogin(context) == true && mounted) {
        ref.invalidate(_filters);
        ref.invalidate(_overview);
      }
    } catch (error) {
      if (mounted) _showError(context, error);
    } finally {
      if (mounted) setState(() => _signingIn = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(_overview);
    final (period, resource) = ref.watch(_filters);
    final data = state.value ?? const <String, dynamic>{};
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
    final status = state.isLoading && (!state.hasValue || loginRequired)
        ? const Center(child: LoadingIndicator())
        : state.hasError
        ? ErrorStateView(
            message: localizedErrorMessage(l10n, state.error),
            onRetry: () => ref.invalidate(_overview),
          )
        : loginRequired
        ? EmptyStateView(
            badgeIcon: const CommunitySourceIcon(
              CommunitySourceId.astroboxRepo,
            ),
            title: l10n.creatorOverviewLogin,
            action: FilledButton.tonal(
              onPressed: _signingIn ? null : _login,
              child: _signingIn
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: StyleConstants.cardSpace,
                      children: [
                        const SizedBox.square(
                          dimension: 18,
                          child: LoadingIndicator(),
                        ),
                        Flexible(child: Text(l10n.creatorAstroBoxSigningIn)),
                      ],
                    )
                  : Text(l10n.creatorAstroBoxLogin),
            ),
          )
        : null;
    return CreatorTabBody(
      onRefresh: () async {
        await AsyncValue.guard(() => ref.refresh(_overview.future));
      },
      status: status,
      header: state.hasError || !state.hasValue || loginRequired
          ? null
          : ResourceFilterRow(
              children: [
                _filter(
                  Icons.date_range_outlined,
                  periods,
                  period,
                  (value) =>
                      ref.read(_filters.notifier).select(value, resource),
                ),
                _filter(
                  Icons.library_books_outlined,
                  resourceOptions,
                  resource,
                  (value) => ref.read(_filters.notifier).select(period, value),
                ),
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
          SectionCard(
            margin: EdgeInsets.zero,
            child: Text(l10n.creatorStatisticsUnavailable),
          ),
      ],
    );
  }

  Widget _filter(
    IconData icon,
    Map<String, String> options,
    String selected,
    ValueChanged<String> onSelected,
  ) => MenuAnchor(
    alignmentOffset: const Offset(0, 4),
    menuChildren: [
      for (final entry in options.entries)
        MenuItemButton(
          trailingIcon: entry.key == selected
              ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
              : null,
          onPressed: () {
            if (entry.key != selected) onSelected(entry.key);
          },
          child: Text(entry.value),
        ),
    ],
    builder: (_, controller, _) => PageSourceButton(
      controller: controller,
      icon: Icon(icon),
      label: options[selected] ?? options.values.first,
      collapseLabel: false,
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
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLargeEmphasized,
                            ),
                          ],
                        ),
                      ),
                    ),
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
