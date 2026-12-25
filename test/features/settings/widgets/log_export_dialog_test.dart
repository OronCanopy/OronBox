import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/app_localizations_delegates.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/core/logging/file_log_sink.dart';
import 'package:oronbox/src/features/settings/widgets/log_export_dialog.dart';

void main() {
  testWidgets(
    'log export keeps the dialog open with platform actions',
    (tester) async {
      final export = Completer<PendingLogExport>();
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(),
        ),
      );
      final context = tester.element(find.byType(Scaffold));
      final closed = showDialog<void>(
        context: context,
        builder: (_) => LogExportDialog(export: export.future),
      );
      await tester.pump();
      final route = ModalRoute.of(tester.element(find.byType(AlertDialog)));
      expect(find.text('正在导出日志'), findsOneWidget);
      export.complete(PendingLogExport('export.zip', [1, 2, 3]));
      await tester.pumpAndSettle();
      expect(
        ModalRoute.of(tester.element(find.byType(AlertDialog))),
        same(route),
      );
      expect(find.byType(SnackBar), findsNothing);
      expect(find.textContaining('export.zip'), findsOneWidget);
      final sharing = Theme.of(context).platform == TargetPlatform.android;
      expect(
        find.widgetWithText(FilledButton, sharing ? '分享' : '保存并打开'),
        findsOneWidget,
      );
      expect(find.text('保存并打开'), findsOneWidget);
      if (!sharing) expect(find.text('分享'), findsNothing);
      await tester.tap(find.text('取消'));
      await tester.pumpAndSettle();
      await closed;
      expect(find.byType(AlertDialog), findsNothing);
    },
    variant: TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.linux,
    }),
  );
}
