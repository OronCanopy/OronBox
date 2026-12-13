import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/app_localizations_delegates.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/widgets/dialog_helper.dart';
import 'package:oronbox/src/features/resources/services/install_queue_notifier.dart';
import 'package:oronbox/src/features/resources/widgets/canopus_queue_feedback.dart';

class _Queue extends InstallQueueNotifier {
  @override
  InstallQueueState build() => const InstallQueueState(loaded: true);
  void publish(InstallTask task) =>
      state = InstallQueueState(loaded: true, tasks: [task]);
}

void main() {
  InstallTask task(
    ResourceTaskStatus status, {
    String? error,
    Map<String, Object?>? result,
  }) => InstallTask(
    id: 'task',
    name: 'local.canopus',
    description: '',
    type: LocalDeviceInstallType.canopus,
    filePath: 'unused',
    status: status,
    errorCode: error,
    canopusResult: result,
  );
  Future<void> mount(WidgetTester tester, _Queue queue) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [installQueueProvider.overrideWith(() => queue)],
        child: MaterialApp(
          navigatorObservers: [OronBoxDialog.observer],
          locale: const Locale('zh'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: const Scaffold(body: CanopusQueueFeedback(child: SizedBox())),
        ),
      ),
    );
    queue.publish(task(ResourceTaskStatus.installing));
    await tester.pumpAndSettle();
  }

  testWidgets('completed task asks how to enable exactly once', (tester) async {
    final queue = _Queue();
    await mount(tester, queue);
    queue.publish(
      task(
        ResourceTaskStatus.completed,
        result: {'moduleId': 'music', 'rebootRequired': false},
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('模块已安装'), findsOneWidget);
    expect(find.text('启用并立即激活'), findsOneWidget);
    await tester.tap(find.text('稍后'));
    await tester.pumpAndSettle();
    queue.publish(
      task(ResourceTaskStatus.completed, result: {'moduleId': 'music'}),
    );
    await tester.pumpAndSettle();
    expect(find.text('模块已安装'), findsNothing);
  });
  testWidgets(
    'manager timeout remains pending and uses Install Canopus wording',
    (tester) async {
      final queue = _Queue();
      await mount(tester, queue);
      queue.publish(
        task(ResourceTaskStatus.pending, error: 'canopus_manager_unresponsive'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Canopus 管理器未响应'), findsOneWidget);
      expect(find.textContaining('点击 安装 Canopus'), findsOneWidget);
      await tester.tap(find.text('取消'));
      await tester.pumpAndSettle();
      expect(queue.state.tasks.single.status, ResourceTaskStatus.pending);
    },
  );
}
