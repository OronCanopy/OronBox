class AstroBoxRecommendation {
  const AstroBoxRecommendation({
    required this.id,
    required this.isPlugin,
    this.required = false,
  });
  final String id;
  final bool isPlugin;
  final bool required;
}

class AstroBoxPluginInstall {
  const AstroBoxPluginInstall({
    required this.plugin,
    required this.data,
    required this.fallbackToDownload,
  });
  final String plugin;
  final Object? data;
  final bool fallbackToDownload;
}

/// Keeps the author's complete extension object while exposing supported behavior.
class AstroBoxManifestExtensions {
  const AstroBoxManifestExtensions(this.raw);
  final Map<String, dynamic> raw;

  bool get usesCreatorFeatures => raw['enableAstroBoxCreatorFeatures'] == true;
  Map<String, dynamic> get trialDownloads => _map(raw['trialDownloads']);

  AstroBoxPluginInstall? get pluginInstall {
    final value = _map(raw['pluginInstall']);
    final name = value['plugin']?.toString() ?? '';
    if (name.isEmpty) return null;
    return AstroBoxPluginInstall(
      plugin: name,
      data: value['data'],
      fallbackToDownload: value['fallback'] == 'download',
    );
  }

  List<AstroBoxRecommendation> get recommendations {
    final value = _map(raw['bundledResources']);
    final seen = <String>{};
    final result = <AstroBoxRecommendation>[];
    for (final key in ['required', 'recommended']) {
      final entries = value[key];
      if (entries is! List) continue;
      for (final entry in entries) {
        final item = _map(entry);
        final plugin = item['type'] == 'plugin';
        final id =
            (plugin ? item['id'] ?? item['name'] : item['id'])
                ?.toString()
                .trim() ??
            '';
        if (id.isEmpty || !seen.add('${plugin ? 'plugin' : 'resource'}:$id')) {
          continue;
        }
        result.add(
          AstroBoxRecommendation(
            id: id,
            isPlugin: plugin,
            required: key == 'required',
          ),
        );
      }
    }
    return result;
  }

  Map<String, dynamic> translation(String languageTag) {
    final translations = _map(raw['i18n']);
    final normalized = languageTag.replaceAll('_', '-').toLowerCase();
    final candidates = [normalized, normalized.split('-').first];
    for (final candidate in candidates) {
      for (final entry in translations.entries) {
        if (entry.key.replaceAll('_', '-').toLowerCase() == candidate) {
          return _map(entry.value);
        }
      }
    }
    return const {};
  }

  static Map<String, dynamic> _map(Object? value) =>
      value is Map ? value.cast<String, dynamic>() : const {};
}
