part of 'creator_extensions_editor.dart';

extension _CreatorExtensionsTranslation on _CreatorExtensionsEditorState {
  Future<void> _translation([String? existing]) async {
    final l10n = AppLocalizations.of(context)!;
    final translations = _map(widget.value['i18n']);
    var language = existing ?? 'en';
    final previous = _map(translations[language]);
    final name = TextEditingController(text: previous['name']?.toString());
    final description = TextEditingController(
      text: previous['description']?.toString(),
    );
    final media = Map<String, dynamic>.from(previous);
    TransitionRoute<dynamic>? dialogRoute;
    try {
      final accepted = await OronBoxDialog.show<bool>(
        context: context,
        builder: (context) {
          dialogRoute = ModalRoute.of(context) as TransitionRoute<dynamic>?;
          return StatefulBuilder(
            builder: (context, update) => AlertDialog(
              title: Text(l10n.creatorTranslations),
              scrollable: true,
              content: SizedBox(
                width: 420,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: language,
                      items: [
                        for (final code in {
                          ...translations.keys,
                          'en',
                          'zh-CN',
                          'zh-TW',
                          'ja',
                          'ru',
                          'ko',
                          'de',
                          'fr',
                          'es',
                          'pt',
                        })
                          DropdownMenuItem(value: code, child: Text(code)),
                      ],
                      onChanged: existing == null
                          ? (value) => update(() => language = value!)
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: name,
                      decoration: InputDecoration(
                        labelText: l10n.creatorResourceName,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: description,
                      minLines: 4,
                      maxLines: 10,
                      decoration: InputDecoration(labelText: l10n.description),
                    ),
                    for (final key in ['icon', 'cover'])
                      TextButton.icon(
                        icon: const Icon(Icons.image_outlined),
                        label: Text(
                          '${key == 'icon' ? l10n.creatorMediaIcon : l10n.creatorMediaCover} ${media[key] == null ? '' : '✓'}',
                        ),
                        onPressed: () async {
                          final path = await _pick(image: true);
                          if (path != null && context.mounted) {
                            update(() => media[key] = path);
                          }
                        },
                      ),
                    TextButton.icon(
                      icon: const Icon(Icons.add_photo_alternate_outlined),
                      label: Text(
                        '${l10n.previewImages} (${(media['preview'] as List? ?? []).length})',
                      ),
                      onPressed: () async {
                        final path = await _pick(image: true);
                        if (path != null && context.mounted) {
                          update(
                            () => media['preview'] = [
                              ...(media['preview'] as List? ?? []),
                              path,
                            ],
                          );
                        }
                      },
                    ),
                    if ((media['preview'] as List? ?? []).isNotEmpty)
                      TextButton(
                        onPressed: () => update(() => media.remove('preview')),
                        child: Text(l10n.clear),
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
                  child: Text(l10n.save),
                ),
              ],
            ),
          );
        },
      );
      if (accepted == true && mounted) {
        translations[language] = {
          ...media,
          'name': name.text.trim(),
          'description': description.text,
        };
        _set('i18n', translations);
      }
    } finally {
      await dialogRoute?.completed;
      name.dispose();
      description.dispose();
    }
  }
}
