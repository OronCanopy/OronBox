import 'package:html/parser.dart' as html;
import 'package:html/dom.dart' as dom;
import 'package:html2md/html2md.dart' as html2md;

String descriptionMarkdown(String source, {Uri? baseUri}) {
  var prefix = 'oronboxmarkdown';
  while (source.contains(prefix)) {
    prefix += 'x';
  }
  final literals = <String, String>{};
  final protectedSource = source.replaceAllMapped(
    RegExp(
      r'(`+)([\s\S]*?)\1|(~{3,})([\s\S]*?)\3|<(?:https?://|mailto:)[^<>\s]+>',
    ),
    (match) {
      final token = '${prefix}literal${literals.length}end';
      literals[token] = match[0]!;
      return token;
    },
  );
  final fragment = html.parseFragment(protectedSource);
  if (fragment.children.isEmpty) return source;
  for (final element in fragment.querySelectorAll(
    'script, style, iframe, form, input, button',
  )) {
    element.remove();
  }
  for (final element in fragment.querySelectorAll('[href], [src]')) {
    for (final attribute in ['href', 'src']) {
      final value = element.attributes[attribute];
      if (value == null) continue;
      final uri = Uri.tryParse(value);
      final resolved = uri == null ? null : (baseUri?.resolveUri(uri) ?? uri);
      if (resolved == null ||
          (resolved.hasScheme &&
              resolved.scheme != 'https' &&
              resolved.scheme != 'http')) {
        element.attributes.remove(attribute);
      } else {
        element.attributes[attribute] = resolved.toString();
      }
    }
  }
  for (final element in fragment.querySelectorAll('span[style]')) {
    if (RegExp(r'font-weight\s*:\s*(?:bold|[6-9]00)')
        .hasMatch(element.attributes['style']!.toLowerCase())) {
      element.innerHtml = '<strong>${element.innerHtml}</strong>';
    }
  }
  // HTML conversion escapes Markdown in text nodes, including existing links.
  final text = <String, String>{};
  void preserveMarkdown(dom.Node node) {
    if (node is dom.Element &&
        (node.localName == 'pre' || node.localName == 'code')) {
      return;
    }
    if (node is dom.Text && node.text.trim().isNotEmpty) {
      final token = '$prefix${text.length}end';
      text[token] = node.text.trim();
      node.text = node.text.replaceFirst(node.text.trim(), token);
    } else {
      for (final child in node.nodes.toList()) {
        preserveMarkdown(child);
      }
    }
  }

  preserveMarkdown(fragment);
  final converted = html2md.convert(fragment.outerHtml).trim();
  return converted
      .replaceAllMapped(RegExp('$prefix[0-9]+end'), (match) => text[match[0]]!)
      .replaceAllMapped(
        RegExp('${prefix}literal[0-9]+end'),
        (match) => literals[match[0]]!,
      );
}
