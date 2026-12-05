import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/data/astrobox/astrobox_repo_description.dart';
import 'package:oronbox/src/data/community/description_markdown.dart';

void main() {
  test('converts HTML formatting without losing paragraphs and links', () {
    final result = normalizeAstroBoxRepoDescription(
      '<p>First<br/><span style="font-weight: 700">bold</span></p>'
      '<p><a href="https://example.com">Link</a></p>',
    );
    expect(result.value, contains('**bold**'));
    expect(result.value, contains('[Link](https://example.com)'));
    expect(result.value, contains('\n\n'));
    expect(result.value, isNot(contains('<span')));
  });

  test('preserves existing Markdown', () {
    expect(
      normalizeAstroBoxRepoDescription('**bold** & text').value,
      '**bold** & text',
    );
  });

  test('preserves Markdown inside HTML formatting', () {
    const link = '[安装文档](https://abox.run/docs/usage/canopus/install)';
    final result = descriptionMarkdown(
      '介绍<br/><span style="font-weight: 700">请阅读（$link）再安装</span>'
      '<p>![封面](https://example.com/cover.png) 与 `file[name]`</p>'
      '<p>[另一个链接][docs]</p>\n\n[docs]: https://example.com/docs'
      '<p>`<tag>[value]</tag>`</p>\n```html\n<div>code</div>\n```'
      '<p><https://example.com/autolink></p>',
    );
    expect(result, contains(link));
    expect(result, contains('![封面](https://example.com/cover.png)'));
    expect(result, contains('`file[name]`'));
    expect(result, contains('[另一个链接][docs]'));
    expect(result, contains('[docs]: https://example.com/docs'));
    expect(result, contains('`<tag>[value]</tag>`'));
    expect(result, contains('```html\n<div>code</div>\n```'));
    expect(result, contains('<https://example.com/autolink>'));
    expect(result, isNot(contains(r'\[安装文档\]')));
  });

  test('resolves forum assets and removes executable content', () {
    final result = descriptionMarkdown(
      '<script>secret</script><p><img src="/a.png">'
      '<a href="javascript:alert(1)">unsafe</a></p>',
      baseUri: Uri.parse('https://www.bandbbs.cn/'),
    );
    expect(result, contains('https://www.bandbbs.cn/a.png'));
    expect(result, isNot(contains('secret')));
    expect(result, isNot(contains('javascript:')));
  });
}
