import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/app_localizations_delegates.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/features/resources/domain/community_resource.dart';
import 'package:oronbox/src/features/resources/domain/creator_workspace.dart';
import 'package:oronbox/src/features/resources/pages/creator/creator_extensions_editor.dart';
import 'package:oronbox/src/features/resources/services/resource_payload_analyzer.dart';
import 'package:oronbox/src/features/resources/widgets/resource_update_logs_editor.dart';

Widget _app(Widget home) => ProviderScope(
  child: MaterialApp(
    locale: const Locale('zh'),
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: home),
  ),
);

void main() {
  testWidgets('editing translations preserves unrelated manifest extensions', (
    tester,
  ) async {
    Map<String, dynamic>? changed;
    await tester.pumpWidget(
      _app(
        CreatorExtensionsEditor(
          value: const {
            'canopusManager': {'minVersion': '2.0.0'},
            'custom': {'flag': true},
            'i18n': {
              'en': {'name': 'Before', 'description': 'Description'},
            },
          },
          devices: const [],
          resourceKind: CreatorResourceKind.quickApp,
          analyzePayload: ({required fileName, required bytes}) => null,
          onInvalidPackage: () {},
          onChanged: (value) => changed = value,
          onAsset: (_, _) {},
        ),
      ),
    );
    await tester.tap(find.text('en'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'After');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    expect(changed?['canopusManager'], {'minVersion': '2.0.0'});
    expect(changed?['custom'], {'flag': true});
    expect((changed?['i18n'] as Map)['en']['name'], 'After');
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'update notes edit as version and text entries and support removal',
    (tester) async {
      List<ResourceUpdateLog>? saved;
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => TextButton(
              child: const Text('Open'),
              onPressed: () async =>
                  saved = await showResourceUpdateLogsEditor(context, const []),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byType(SingleChildScrollView)).height,
        lessThan(200),
      );
      await tester.tap(find.text('添加'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, '2.0');
      await tester.enterText(
        find.byType(TextField).last,
        'First line\nSecond line',
      );
      await tester.tap(find.text('保存'));
      await tester.pumpAndSettle();
      expect(saved?.single.toJson(), {
        'version': '2.0',
        'content': 'First line\nSecond line',
      });
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => TextButton(
              child: const Text('Remove'),
              onPressed: () async =>
                  saved = await showResourceUpdateLogsEditor(context, saved!),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();
      await tester.tap(find.text('保存'));
      await tester.pumpAndSettle();
      expect(saved, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );
}
