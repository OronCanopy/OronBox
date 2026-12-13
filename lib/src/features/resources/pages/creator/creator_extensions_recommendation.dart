part of 'creator_extensions_editor.dart';

extension _CreatorExtensionsRecommendation on _CreatorExtensionsEditorState {
  Future<void> _recommendation() async {
    final l10n = AppLocalizations.of(context)!;
    final selected = <String, Map>{};
    var plugin = false, required = false;
    String query = '';
    Object? error;
    List<Map> resources = [], plugins = [];
    final host = ref.read(applicationHostProvider);
    try {
      final result = await host.execute(
        const OronBoxCommand(method: 'creator.catalog'),
      );
      if (!result.ok) throw result.error!;
      resources = (result.value as List).cast<Map>();
      final catalog = await host.execute(
        const OronBoxCommand(
          method: 'plugin.repository.catalog',
          params: {'source': 'astrobox_ng'},
        ),
      );
      if (catalog.ok) plugins = (catalog.value as List).cast<Map>();
    } catch (value) {
      error = value;
    }
    if (!mounted) return;
    final accepted = await OronBoxDialog.show<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          title: Text(l10n.creatorAddRecommendation),
          content: SizedBox(
            width: 440,
            height: MediaQuery.sizeOf(context).height * .55,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SegmentedButton<bool>(
                  segments: [
                    ButtonSegment(value: false, label: Text(l10n.resources)),
                    ButtonSegment(value: true, label: Text(l10n.pluginsTab)),
                  ],
                  selected: {plugin},
                  onSelectionChanged: (value) =>
                      update(() => plugin = value.single),
                ),
                const SizedBox(height: 12),
                SegmentedButton<bool>(
                  segments: [
                    ButtonSegment(
                      value: false,
                      label: Text(l10n.resourceRecommendations),
                    ),
                    ButtonSegment(
                      value: true,
                      label: Text(l10n.resourceRequiredInstall),
                    ),
                  ],
                  selected: {required},
                  onSelectionChanged: (value) =>
                      update(() => required = value.single),
                ),
                const SizedBox(height: 12),
                TextField(
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: l10n.search,
                  ),
                  onChanged: (value) =>
                      update(() => query = value.toLowerCase()),
                ),
                if (error != null) Text(localizedErrorMessage(l10n, error)),
                Expanded(
                  child: ListView(
                    children: [
                      for (final row in (plugin ? plugins : resources).where(
                        (row) => '${row['name']} ${row['id']}'
                            .toLowerCase()
                            .contains(query),
                      ))
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(row['name'].toString()),
                          value: selected.containsKey('$plugin:${row['id']}'),
                          onChanged: (checked) => update(() {
                            final key = '$plugin:${row['id']}';
                            if (checked == true) {
                              selected[key] = {
                                'type': plugin ? 'plugin' : 'resource',
                                'name': row['name'],
                                'id': plugin ? row['name'] : row['id'],
                                'required': required,
                              };
                            } else {
                              selected.remove(key);
                            }
                          }),
                        ),
                    ],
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
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.add),
            ),
          ],
        ),
      ),
    );
    if (accepted != true || !mounted) return;
    final bundle = _map(widget.value['bundledResources']);
    for (final row in selected.values) {
      final key = row['required'] == true ? 'required' : 'recommended';
      final value = Map<String, dynamic>.from(row)..remove('required');
      final items = [...(bundle[key] as List? ?? [])];
      if (!items.any((item) => jsonEncode(item) == jsonEncode(value))) {
        items.add(value);
      }
      bundle[key] = items;
    }
    _set('bundledResources', bundle);
  }
}
