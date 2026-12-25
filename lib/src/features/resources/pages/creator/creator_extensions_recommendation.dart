part of 'creator_extensions_editor.dart';

extension _CreatorExtensionsRecommendation on _CreatorExtensionsEditorState {
  Future<void> _recommendation() async {
    if (_choosingRecommendation) return;
    _choosingRecommendation = true;
    final host = ref.read(applicationHostProvider);
    try {
      final selected = await OronBoxDialog.show<List<Map<String, dynamic>>>(
        context: context,
        builder: (context) => CreatorRecommendationPicker(
          load: (plugins) async {
            final result = await host.execute(
              OronBoxCommand(
                method: plugins
                    ? 'plugin.repository.catalog'
                    : 'creator.catalog',
                params: plugins ? const {'source': 'astrobox_ng'} : const {},
              ),
            );
            if (!result.ok) throw result.error!;
            return (result.value as List)
                .whereType<Map>()
                .map((row) => row.cast<String, dynamic>())
                .toList();
          },
        ),
      );
      if (selected == null || !mounted) return;
      final bundle = _map(widget.value['bundledResources']);
      for (final row in selected) {
        final key = row['required'] == true ? 'required' : 'recommended';
        final value = Map<String, dynamic>.from(row)..remove('required');
        final items = [...(bundle[key] as List? ?? [])];
        if (!items.any(
          (item) =>
              item is Map &&
              item['type'] == value['type'] &&
              item['id'] == value['id'],
        )) {
          items.add(value);
        }
        bundle[key] = items;
      }
      _set('bundledResources', bundle);
    } finally {
      _choosingRecommendation = false;
    }
  }
}
