import 'package:shared_preferences/shared_preferences.dart';
import 'package:oronbox/src/core/services/shared_prefs_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/app/app_localizations_delegates.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/features/resources/pages/creator/creator_create_wizard.dart';
import 'package:oronbox/src/features/resources/domain/creator_workspace.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await SharedPrefsService.instance.init();
  });
  testWidgets('creation offers resource kinds without retired import steps', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CreatorCreateWizard(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final selector = tester.widget<SegmentedButton<CreatorResourceKind>>(
      find.byType(SegmentedButton<CreatorResourceKind>),
    );
    expect(
      selector.segments.map((value) => value.value),
      containsAll(CreatorResourceKind.values),
    );
    Finder field(String label) => find.byWidgetPredicate(
      (widget) => widget is TextField && widget.decoration?.labelText == label,
    );
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    await tester.enterText(field('Resource name'), 'A resource');
    await tester.enterText(field('GitHub repository name'), 'a-resource');
    await tester.pump();
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNotNull,
    );
    expect(
      find.text('Import existing resources from other platforms'),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });
}
