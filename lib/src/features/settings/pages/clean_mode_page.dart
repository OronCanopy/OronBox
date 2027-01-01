import 'package:segmented_list/segmented_list.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/widgets/sys_app_bar.dart';
import 'package:oronbox/src/app/widgets/page_container.dart';
import 'package:oronbox/src/core/constants/style_constants.dart';
import 'package:oronbox/src/core/providers/app_settings_providers.dart';
import 'package:oronbox/src/data/community/community_source.dart';
import 'package:oronbox/src/features/resources/widgets/community_source_icon.dart';

class CleanModePage extends ConsumerWidget {
  const CleanModePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final value = ref.watch(appSettingsProvider).clean;
    final notifier = ref.read(appSettingsProvider.notifier);

    Future<void> update(CleanSettings next) => notifier.setClean(next);
    final exploreOn = value.exploreEnabled;
    final libraryOn = value.resourceLibraryEnabled;

    return Scaffold(
      appBar: SysAppBar(secondary: true, title: Text(l10n.cleanMode)),
      body: SegmentedList(
        maxWidth: StyleConstants.pageMaxWidth,
        contentPadding: EdgeInsets.only(
          top: 8,
          bottom: bottomContentPadding(context, extra: 16),
        ),
        sections: [
          SegmentedSection(
            title: Text(l10n.cleanNavigationGroup),
            tiles: [
              _switch(l10n.cleanExploreEntry, value.exploreEntry, (enabled) {
                var next = value.copyWith(exploreEntry: enabled);
                if (enabled && !value.creator && !value.explore) {
                  next = next.copyWith(explore: true);
                }
                update(next);
              }, icon: Icons.apps_outlined),
              _switch(
                l10n.cleanPluginsEntry,
                value.pluginsEntry,
                (enabled) => update(value.copyWith(pluginsEntry: enabled)),
                icon: Icons.extension_outlined,
              ),
            ],
          ),
          SegmentedSection(
            title: Text(l10n.cleanExploreContentGroup),
            tiles: [
              _switch(
                l10n.cleanExplore,
                exploreOn && value.explore,
                (enabled) => update(value.copyWith(explore: enabled)),
                enabled: exploreOn,
                icon: Icons.library_books_outlined,
              ),
              _switch(
                l10n.cleanCreator,
                exploreOn && value.creator,
                (enabled) => update(value.copyWith(creator: enabled)),
                enabled: exploreOn,
                icon: Icons.create_outlined,
              ),
            ],
          ),
          SegmentedSection(
            title: Text(l10n.cleanResourceSourcesGroup),
            tiles: [
              _sourceSwitch(
                l10n.cleanSourceBandBbs,
                value.bandBbs,
                libraryOn,
                (enabled) => update(value.copyWith(bandBbs: enabled)),
                CommunitySourceId.bandbbs,
              ),
              _sourceSwitch(
                l10n.cleanSourceAstroBox,
                value.astroBox,
                libraryOn,
                (enabled) => update(value.copyWith(astroBox: enabled)),
                CommunitySourceId.astroboxRepo,
              ),
              _sourceSwitch(
                l10n.cleanSourceHuamiAppStore,
                value.huamiAppStore,
                libraryOn,
                (enabled) => update(value.copyWith(huamiAppStore: enabled)),
                CommunitySourceId.huamiAppStore,
              ),
            ],
          ),
          SegmentedSection(
            title: Text(l10n.cleanCommunityGroup),
            tiles: [
              _switch(
                l10n.cleanAnnouncements,
                value.announcements,
                (enabled) => update(value.copyWith(announcements: enabled)),
                icon: Icons.campaign_outlined,
              ),
              _switch(
                l10n.cleanBandBbsLogin,
                value.bandBbsLogin,
                (enabled) => update(value.copyWith(bandBbsLogin: enabled)),
                icon: Icons.login,
              ),
            ],
          ),
          SegmentedSection(
            title: Text(l10n.cleanUpdateGroup),
            tiles: [
              _switch(
                l10n.cleanCheckUpdates,
                ref.watch(appSettingsProvider).checkUpdateOnLaunch,
                (enabled) => ref
                    .read(appSettingsProvider.notifier)
                    .setCheckUpdateOnLaunch(enabled),
                icon: Icons.system_update_outlined,
              ),
            ],
          ),
        ],
      ),
    );
  }

  AbstractSegmentedTile _sourceSwitch(
    String title,
    bool storedValue,
    bool libraryOn,
    ValueChanged<bool> onChanged,
    CommunitySourceId source,
  ) => _switch(
    title,
    libraryOn && storedValue,
    onChanged,
    enabled: libraryOn,
    leading: CommunitySourceIcon(source),
  );

  AbstractSegmentedTile _switch(
    String title,
    bool value,
    ValueChanged<bool> onChanged, {
    bool enabled = true,
    IconData? icon,
    Widget? leading,
  }) => SegmentedTile.switchTile(
    onToggle: enabled ? (next) => onChanged(next ?? false) : null,
    initialValue: value,
    leading: leading ?? Icon(icon),
    title: Text(title),
  );
}
