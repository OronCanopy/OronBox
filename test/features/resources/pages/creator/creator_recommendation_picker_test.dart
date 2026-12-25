import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/app_localizations_delegates.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/features/resources/pages/creator/creator_recommendation_picker.dart';

Future<void> openPicker(
  WidgetTester tester,
  Future<List<Map<String, dynamic>>> Function(bool) load, {
  ValueChanged<List<Map<String, dynamic>>?>? onResult,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('zh'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              final result = await showDialog<List<Map<String, dynamic>>>(
                context: context,
                builder: (_) => CreatorRecommendationPicker(load: load),
              );
              onResult?.call(result);
            },
            child: const Text('Open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  testWidgets(
    'opens immediately, retries failed catalogs, and shrinks to content',
    (tester) async {
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final pending = Completer<List<Map<String, dynamic>>>();
      var attempts = 0;
      await openPicker(tester, (plugins) async {
        if (plugins) {
          return [
            for (var i = 0; i < 20; i++) {'id': '$i', 'name': 'Plugin $i'},
          ];
        }
        if (attempts++ == 0) return pending.future;
        return [
          {'id': 'resource', 'name': 'Resource'},
        ];
      });
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      pending.completeError(StateError('Catalog unavailable'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('重试'));
      await tester.pumpAndSettle();
      expect(find.text('Resource'), findsOneWidget);
      final shortHeight = tester
          .getSize(
            find.byWidgetPredicate(
              (widget) => widget is SizedBox && widget.width == 440,
            ),
          )
          .height;
      await tester.tap(find.text('插件'));
      await tester.pumpAndSettle();
      expect(
        tester
            .getSize(
              find.byWidgetPredicate(
                (widget) => widget is SizedBox && widget.width == 440,
              ),
            )
            .height,
        greaterThan(shortHeight),
      );
      tester.view.viewInsets = const FakeViewPadding(bottom: 360);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('recommended and required selections stay independent', (
    tester,
  ) async {
    List<Map<String, dynamic>>? result;
    await openPicker(
      tester,
      (_) async => [
        {'id': 'r', 'name': 'Resource'},
      ],
      onResult: (value) => result = value,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Resource'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('强制安装'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
      isFalse,
    );
    await tester.tap(find.text('Resource'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('添加'));
    await tester.pumpAndSettle();
    expect(result?.map((row) => row['required']), [false, true]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('closing a loading picker ignores late catalog results', (
    tester,
  ) async {
    final pending = Completer<List<Map<String, dynamic>>>();
    await openPicker(tester, (_) => pending.future);
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    pending.complete([]);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
