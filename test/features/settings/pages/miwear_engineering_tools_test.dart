import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:oronbox/src/core/services/shared_prefs_service.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/app_localizations_delegates.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/commands/command_protocol.dart';
import 'package:oronbox/src/features/settings/pages/labs/miwear_engineering_more_page.dart';
import 'package:oronbox/src/features/settings/pages/labs/miwear_engineering_files_page.dart';
import 'package:oronbox/src/features/settings/pages/labs/miwear_engineering_operation_page.dart';
import 'package:oronbox/src/host/application_host_provider.dart';

import '../application/engineering_tools_controller_test.dart'
    show EngineeringTestHost;

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SharedPrefsService.instance.init();
  });
  Widget app(EngineeringTestHost host, GoRouter router) => ProviderScope(
    overrides: [applicationHostProvider.overrideWithValue(host)],
    child: MaterialApp.router(
      routerConfig: router,
      locale: const Locale('zh'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
  GoRouter routes(String initial) => GoRouter(
    initialLocation: initial,
    routes: [
      GoRoute(
        path: '/more',
        builder: (_, _) => const MiWearEngineeringMorePage(),
      ),
      GoRoute(
        path: '/settings/labs/miwear-engineering/more/files',
        builder: (_, state) => MiWearEngineeringFilesPage(
          initialPath: state.uri.queryParameters['path'] ?? '/data',
        ),
      ),
      GoRoute(
        path: '/settings/labs/miwear-engineering/more/operations/:id',
        builder: (_, state) => MiWearEngineeringOperationPage(
          operationId: state.pathParameters['id']!,
        ),
      ),
    ],
  );

  testWidgets(
    'more page searches human names and opens an operation directly',
    (tester) async {
      final host = EngineeringTestHost();
      final router = routes('/more');
      addTearDown(host.close);
      addTearDown(router.dispose);
      await tester.pumpWidget(app(host, router));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '组件版本');
      await tester.pumpAndSettle();
      expect(find.text('查询组件版本'), findsOneWidget);
      await tester.tap(find.text('查询组件版本'));
      await tester.pumpAndSettle();
      expect(find.byType(MiWearEngineeringOperationPage), findsOneWidget);
      expect(find.text('APP'), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'operation forwards editable parameters and wait settings, then shows a readable value',
    (tester) async {
      final host = EngineeringTestHost();
      host.onExecute = (_) => const CommandResult.success({
        'reply': 'SWVER=OK,1.2.3',
        'value': '1.2.3',
      });
      final router = routes(
        '/settings/labs/miwear-engineering/more/operations/swver',
      );
      addTearDown(host.close);
      addTearDown(router.dispose);
      await tester.pumpWidget(app(host, router));
      await tester.pumpAndSettle();
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'CUSTOM');
      await tester.enterText(fields.at(1), '0');
      await tester.ensureVisible(find.text('执行'));
      await tester.tap(find.text('执行'));
      await tester.pumpAndSettle();
      final command = host.commands.lastWhere(
        (command) => command.method == 'miwear.engineering.at',
      );
      expect(command.params['command'], 'AT^SWVER=CUSTOM');
      expect(command.params['timeoutSeconds'], 0);
      expect(find.text('1.2.3'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('directory errors do not become an empty directory', (
    tester,
  ) async {
    final host = EngineeringTestHost();
    host.onExecute = (_) => const CommandResult.failure(
      CommandError(
        'engineering_response',
        'engineering_response',
        details: 'LS=ERROR',
      ),
    );
    final router = routes('/settings/labs/miwear-engineering/more/files');
    addTearDown(host.close);
    addTearDown(router.dispose);
    await tester.pumpWidget(app(host, router));
    await tester.pumpAndSettle();
    expect(find.text('目录为空'), findsNothing);
    expect(find.text('设备拒绝了请求或返回了异常响应'), findsOneWidget);
    expect(find.text('重试'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('failed navigation keeps the previous directory and entries', (
    tester,
  ) async {
    final host = EngineeringTestHost();
    host.onExecute = (command) => command.params['path'] == '/data'
        ? const CommandResult.success({
            'entries': [
              {'name': 'node', 'path': '/data/node', 'type': 'unknown'},
            ],
          })
        : const CommandResult.failure(
            CommandError('engineering_response', 'engineering_response'),
          );
    final router = routes('/settings/labs/miwear-engineering/more/files');
    addTearDown(host.close);
    addTearDown(router.dispose);
    await tester.pumpWidget(app(host, router));
    await tester.pumpAndSettle();
    await tester.tap(find.text('node'));
    await tester.pumpAndSettle();
    expect(find.text('/data'), findsOneWidget);
    expect(find.text('node'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
