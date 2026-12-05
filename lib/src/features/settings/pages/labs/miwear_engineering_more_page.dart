import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:segmented_list/segmented_list.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/widgets/page_container.dart';
import 'package:oronbox/src/app/widgets/sys_app_bar.dart';
import 'package:oronbox/src/core/constants/style_constants.dart';
import 'package:oronbox/src/device/xiaomi/engineering/engineering_operations.dart';
import 'package:oronbox/src/features/settings/application/engineering_operation_labels.dart';
import 'package:oronbox/src/features/settings/application/engineering_tools_controller.dart';

class MiWearEngineeringMorePage extends ConsumerStatefulWidget {
  const MiWearEngineeringMorePage({super.key});
  @override
  ConsumerState<MiWearEngineeringMorePage> createState() =>
      _MiWearEngineeringMorePageState();
}

class _MiWearEngineeringMorePageState
    extends ConsumerState<MiWearEngineeringMorePage> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(engineeringToolsProvider);
    final groups = engineeringOperations
        .map((operation) => operation.group)
        .toSet();
    final query = _search.toLowerCase();
    final filtered = engineeringOperations
        .where(
          (operation) =>
              '${engineeringOperationTitle(l10n, operation)} ${operation.command} ${engineeringGroupTitle(l10n, operation.group)}'
                  .toLowerCase()
                  .contains(query),
        )
        .toList();
    final families = <String, EngineeringOperation>{};
    for (final operation in filtered) {
      families.putIfAbsent(operation.family, () => operation);
    }
    final matches = families.values.toList();
    final showFiles = '${l10n.engineeringFiles} AT^LS'.toLowerCase().contains(
      query,
    );
    return Scaffold(
      appBar: SysAppBar(
        secondary: true,
        title: Text(l10n.engineeringMoreActions),
      ),
      body: SegmentedList(
        maxWidth: StyleConstants.pageMaxWidth,
        contentPadding: EdgeInsets.only(
          top: 8,
          bottom: bottomContentPadding(context, extra: 16),
        ),
        sections: [
          CustomSegmentedSection(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    decoration: InputDecoration(
                      hintText: l10n.search,
                      prefixIcon: const Icon(Icons.search),
                    ),
                    onChanged: (value) => setState(() => _search = value),
                  ),
                  if (!state.connected) ...[
                    const SizedBox(height: 8),
                    Text(l10n.engineeringConnectionError),
                  ],
                ],
              ),
            ),
          ),
          for (final group in groups)
            if (matches.any((operation) => operation.group == group) ||
                (group == 'files' && showFiles))
              SegmentedSection(
                title: Text(engineeringGroupTitle(l10n, group)),
                tiles: [
                  if (group == 'files' && showFiles)
                    SegmentedTile(
                      title: Text(l10n.engineeringFiles),
                      onPressed: (_) => context.push(
                        '/settings/labs/miwear-engineering/more/files',
                      ),
                    ),
                  for (final operation in matches.where(
                    (operation) =>
                        operation.group == group &&
                        operation.command != 'AT^LS',
                  ))
                    SegmentedTile(
                      title: Text(engineeringFamilyTitle(l10n, operation)),
                      description: Text(
                        [
                          operation.command,
                          ...operation.related.map(
                            (related) => related.command,
                          ),
                        ].join(' · '),
                      ),
                      onPressed: (_) => context.push(
                        '/settings/labs/miwear-engineering/more/operations/${Uri.encodeComponent(operation.id)}',
                      ),
                    ),
                ],
              ),
          if (matches.isEmpty && !showFiles)
            SegmentedSection(
              tiles: [SegmentedTile(title: Text(l10n.engineeringNoMatches))],
            ),
        ],
      ),
    );
  }
}
