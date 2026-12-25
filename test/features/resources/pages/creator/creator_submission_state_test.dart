import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/app_localizations_delegates.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/features/accounts/application/host_accounts.dart';
import 'package:oronbox/src/features/resources/application/creator/creator_workspace_controller.dart';
import 'package:oronbox/src/features/resources/domain/creator_workspace.dart';
import 'package:oronbox/src/features/resources/pages/creator/creator_editor_page.dart';
import 'package:oronbox/src/features/resources/pages/creator/creator_resource_list.dart';

const workspace = CreatorWorkspace(
  resource: CreatorResource(
    id: 'resource',
    slug: 'resource',
    draftName: 'Original',
    kind: CreatorResourceKind.quickApp,
  ),
  preparedSubmission: {
    'row': {
      'repo_owner': 'owner',
      'repo_name': 'repo',
      'repo_commit_hash': 'commit',
    },
  },
);

class _Controller extends CreatorWorkspaceController {
  var submissions = 0;
  @override
  CreatorWorkspaceState build() =>
      const CreatorWorkspaceState(selected: workspace);
  @override
  Future<void> submitPrepared() async {
    submissions++;
  }
}

class _Accounts extends HostAccountsNotifier {
  @override
  HostAccountsState build() => const HostAccountsState();
}

Future<void> _mountEditor(
  WidgetTester tester,
  _Controller controller, {
  CreatorWorkspaceState state = const CreatorWorkspaceState(
    selected: workspace,
  ),
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        hostAccountsProvider.overrideWith(_Accounts.new),
        creatorWorkspaceProvider.overrideWith(() => controller),
      ],
      child: MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Consumer(
            builder: (_, ref, _) {
              ref.watch(creatorWorkspaceProvider);
              return CreatorEditorView(
                workspace: workspace,
                state: state,
                controller: controller,
                ref: ref,
              );
            },
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'editing an uploaded resource requires another upload before review',
    (tester) async {
      final controller = _Controller();
      await _mountEditor(tester, controller);
      await tester.tap(find.widgetWithText(ChoiceChip, '编辑信息'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Changed');
      await tester.tap(find.widgetWithText(ChoiceChip, '提交'));
      await tester.pumpAndSettle();
      expect(find.text('内容已修改\n请重新上传后再提交审核'), findsOneWidget);
      expect(find.widgetWithText(ChoiceChip, '发布配置'), findsOneWidget);
      final chip = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, '发布配置'),
      );
      expect(chip.selected, isTrue);
      expect(controller.submissions, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('unchanged uploaded content still submits after confirmation', (
    tester,
  ) async {
    final controller = _Controller();
    await _mountEditor(tester, controller);
    await tester.tap(find.text('提交').last);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(find.text('提交').last);
    await tester.pumpAndSettle();
    expect(controller.submissions, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('upload progress has a single indicator', (tester) async {
    final controller = _Controller();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [hostAccountsProvider.overrideWith(_Accounts.new)],
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Consumer(
              builder: (_, ref, _) => CreatorEditorView(
                workspace: workspace,
                state: const CreatorWorkspaceState(
                  loading: true,
                  operation: CreatorOperation.publishing,
                  publishProgress: .5,
                ),
                controller: controller,
                ref: ref,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'refresh failure retains existing resources and reports the error',
    (tester) async {
      final state = ValueNotifier(
        const CreatorWorkspaceState(resources: [workspace], loading: true),
      );
      addTearDown(state.dispose);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ValueListenableBuilder(
              valueListenable: state,
              builder: (_, value, _) => CreatorResourceList(
                state: value,
                controller: _Controller(),
                onRefresh: () async {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      state.value = const CreatorWorkspaceState(
        resources: [workspace],
        error: 'Refresh failed',
      );
      await tester.pumpAndSettle();
      expect(find.text('Original'), findsOneWidget);
      expect(find.byType(SnackBar), findsOneWidget);

      expect(tester.takeException(), isNull);
    },
  );
}
