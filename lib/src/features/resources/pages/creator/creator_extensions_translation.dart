part of 'creator_extensions_editor.dart';

extension _CreatorExtensionsTranslation on _CreatorExtensionsEditorState {
  Future<void> _translation([String? existing]) async {
    final l10n = AppLocalizations.of(context)!;
    final translations = _map(widget.value['i18n']);
    var language = existing ?? 'en';
    var picking = false;
    var media = _map(translations[language]);
    final name = TextEditingController(text: media['name']?.toString());
    final description = TextEditingController(
      text: media['description']?.toString(),
    );
    void selectLanguage(String value) {
      language = value;
      media = _map(translations[value]);
      name.text = media['name']?.toString() ?? '';
      description.text = media['description']?.toString() ?? '';
    }

    Future<void> selectImage(
      BuildContext dialogContext,
      StateSetter update,
      void Function(String) apply,
    ) async {
      if (picking) return;
      update(() => picking = true);
      final targetLanguage = language;
      try {
        final path = await _pick(image: true);
        if (path != null &&
            dialogContext.mounted &&
            language == targetLanguage) {
          update(() => apply(path));
        }
      } catch (error) {
        if (dialogContext.mounted) showCreatorFailure(dialogContext, error);
      } finally {
        if (dialogContext.mounted) update(() => picking = false);
      }
    }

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
                      onChanged: existing == null && !picking
                          ? (value) => update(() => selectLanguage(value!))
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
                    const SizedBox(height: 12),
                    for (final key in ['icon', 'cover'])
                      CreatorExtensionMediaCard(
                        enabled: !picking,
                        key: ValueKey('$language:$key'),
                        title: key == 'icon'
                            ? l10n.creatorMediaIcon
                            : l10n.creatorMediaCover,
                        path: media[key]?.toString(),
                        load: _loadImage,
                        imageUrl: _imageUrl,
                        onPick: () => selectImage(context, update, (path) {
                          media[key] = path;
                        }),
                        onRemove: media[key] == null
                            ? null
                            : () => update(() => media.remove(key)),
                      ),
                    Text(
                      l10n.previewImages,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    for (final entry
                        in (media['preview'] as List? ?? []).indexed)
                      CreatorExtensionMediaCard(
                        enabled: !picking,
                        key: ValueKey(
                          '$language:preview:${entry.$1}:${entry.$2}',
                        ),
                        title: l10n.previewImages,
                        path: entry.$2.toString(),
                        load: _loadImage,
                        imageUrl: _imageUrl,
                        onPick: () => selectImage(context, update, (path) {
                          final previews = [
                            ...(media['preview'] as List? ?? []),
                          ];
                          if (entry.$1 >= previews.length ||
                              previews[entry.$1] != entry.$2) {
                            return;
                          }
                          previews[entry.$1] = path;
                          media['preview'] = previews;
                        }),
                        onRemove: () => update(() {
                          if (picking) return;
                          final previews = [
                            ...(media['preview'] as List? ?? []),
                          ];
                          if (entry.$1 >= previews.length ||
                              previews[entry.$1] != entry.$2) {
                            return;
                          }
                          previews.removeAt(entry.$1);
                          if (previews.isEmpty) {
                            media.remove('preview');
                          } else {
                            media['preview'] = previews;
                          }
                        }),
                      ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        icon: const Icon(Icons.add_photo_alternate_outlined),
                        label: Text(l10n.add),
                        onPressed: picking
                            ? null
                            : () => selectImage(context, update, (path) {
                                media['preview'] = [
                                  ...(media['preview'] as List? ?? []),
                                  path,
                                ];
                              }),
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
                  onPressed: picking
                      ? null
                      : () => Navigator.pop(context, true),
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
