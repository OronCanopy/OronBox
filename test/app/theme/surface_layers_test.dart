import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/app/theme/app_theme.dart';

void main() {
  for (final theme in [
    AppTheme.buildLightTheme(),
    AppTheme.buildDarkTheme(),
    AppTheme.buildOledDarkTheme(),
  ]) {
    test('content is brighter than the ${theme.brightness.name} page '
        '${theme.scaffoldBackgroundColor}', () {
      final page = theme.scaffoldBackgroundColor;
      expect(theme.colorScheme.surface, page);
      final card = theme.cardTheme.color!;
      expect(card.computeLuminance(), greaterThan(page.computeLuminance()));
      expect(theme.dialogTheme.backgroundColor, card);
      // Fields are used on pages, cards and dialogs alike.
      final field = theme.inputDecorationTheme.fillColor;
      expect(field, isNot(card));
      expect(field, isNot(page));
    });
  }
}
