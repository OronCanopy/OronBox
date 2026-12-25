import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/app_localizations_delegates.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/commands/command_protocol.dart';
import 'package:oronbox/src/core/services/shared_prefs_service.dart';
import 'package:oronbox/src/core/services/webview_storage.dart';
import 'package:oronbox/src/core/storage/app_storage_paths_io.dart';
import 'package:oronbox/src/features/settings/pages/app_data_page.dart';
import 'package:oronbox/src/features/settings/pages/app_storage_summary.dart';
import 'package:oronbox/src/features/settings/application/app_data_inventory.dart';
import 'package:oronbox/src/host/application_host_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_all/webview_all.dart';

import '../../../support/test_webview_platform.dart';

class _Host implements OronBoxCommandBus {
  @override
  Stream<CommandEvent> get events => const Stream.empty();
  @override
  Future<CommandResult> execute(OronBoxCommand command) async =>
      CommandResult.success(
        command.method.endsWith('.begin') ? 'fixture-lease' : true,
      );
  @override
  Future<void> close() async {}
}

Future<void> _waitFor(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 100 && finder.evaluate().isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
  expect(finder, findsWidgets);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  late TestWebViewPlatform platform;
  setUp(() async {
    root = await Directory.systemTemp.createTemp('oronbox-webview-ui-');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => root.path,
        );
    SharedPreferences.setMockInitialValues({});
    await SharedPrefsService.instance.init();
    await SharedPrefsService.instance.reload();
    platform = TestWebViewPlatform()..recordsAvailable = false;
    WebViewPlatform.instance = platform;
  });
  tearDown(() async {
    debugDefaultTargetPlatformOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(appStorageChannel, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          null,
        );
    await root.delete(recursive: true);
  });

  testWidgets('storage tones stay distinct and legends follow theme changes', (
    tester,
  ) async {
    final themes = [
      ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.grey)),
      ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.purple,
          brightness: Brightness.dark,
        ),
      ),
    ];
    final theme = ValueNotifier(themes.first);
    addTearDown(theme.dispose);
    await tester.pumpWidget(
      ValueListenableBuilder<ThemeData>(
        valueListenable: theme,
        builder: (context, value, _) => MaterialApp(
          theme: value,
          locale: const Locale('zh'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: AppStorageSummarySection(
              summary: const AppStorageSummary(app: 10, data: 30, cache: 20),
              formatSize: (bytes) => '$bytes B',
            ),
          ),
        ),
      ),
    );
    for (final value in themes) {
      theme.value = value;
      await tester.pumpAndSettle();
      final colors = <Color>[];
      for (final label in ['应用大小', '用户数据', '缓存']) {
        final color = tester
            .widget<LinearProgressIndicator>(
              find.byKey(ValueKey('storage-$label')),
            )
            .color!;
        colors.add(color);
        expect(
          tester
              .widget<ColoredBox>(find.byKey(ValueKey('storage-legend-$label')))
              .color,
          color,
        );
        expect(
          HSLColor.fromColor(color).hue,
          closeTo(HSLColor.fromColor(value.colorScheme.primary).hue, 1),
        );
      }
      for (var i = 1; i < colors.length; i++) {
        final contrast =
            (colors[i].computeLuminance() + 0.05) /
            (colors[i - 1].computeLuminance() + 0.05);
        expect(contrast, greaterThan(2));
      }
    }
  });

  testWidgets(
    'storage segments exclude duplicate cache and dialogs preserve two-line consequences',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(900, 5000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            appStorageChannel,
            (call) async => call.method == 'summary'
                ? {'app': 1024, 'data': 8192, 'cache': 2048}
                : {
                    'roots': [root.path],
                    'webviews': ['${root.path}/app_webview'],
                    'runtimeCaches': ['${root.path}/code_cache'],
                  },
          );
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (call) async => switch (call.method) {
              'getApplicationCacheDirectory' => '${root.path}/cache',
              'getTemporaryDirectory' => '${root.path}/temp',
              'getLibraryDirectory' => '${root.path}/library',
              _ => root.path,
            },
          );
      await tester.runAsync(() async {
        for (final path in [
          'health/raw/fixture',
          'creator/fixture',
          'plugins/fixture',
          'zeppos/fixture',
          'ai/models/fixture',
          'private/state.json',
          'storage/restore/fixture',
          'tasks/state.json',
          'logs/fixture',
          'cache/plugins/fixture/cache',
          'cache/wasm/compiled/fixture',
          'code_cache/flutter.impeller.vkcache',
          'temp/oronbox/images/fixture',
          'cache/documents/legal/fixture',
          'app_webview/fixture',
        ]) {
          final file = File('${root.path}/$path');
          await file.parent.create(recursive: true);
          await file.writeAsBytes(
            path == 'tasks/state.json' ? [91, 93] : [1, 2, 3],
          );
        }
      });
      await tester.runAsync(() async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [applicationHostProvider.overrideWithValue(_Host())],
            child: MaterialApp(
              locale: const Locale('zh'),
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const AppDataPage(),
            ),
          ),
        );
      });
      await _waitFor(tester, find.text('应用大小'));
      expect(find.text('6.0 KB'), findsOneWidget);
      final appWidth = tester
          .getSize(find.byKey(const ValueKey('storage-应用大小')))
          .width;
      final dataWidth = tester
          .getSize(find.byKey(const ValueKey('storage-用户数据')))
          .width;
      final cacheWidth = tester
          .getSize(find.byKey(const ValueKey('storage-缓存')))
          .width;
      expect(dataWidth / appWidth, closeTo(6, 0.01));
      expect(cacheWidth / appWidth, closeTo(2, 0.01));
      expect(find.text('资源和更新下载'), findsNothing);
      final l10n = AppLocalizations.of(
        tester.element(find.byType(AppDataPage)),
      )!;
      final labels = [
        l10n.creatorLocalDrafts,
        l10n.appDataHealth,
        l10n.appDataPlugins,
        l10n.appDataZeppos,
        l10n.appDataModels,
        l10n.appDataConfiguration,
        l10n.appDataRecovery,
        l10n.appDataPluginCache,
        l10n.appDataCompilationCache,
        l10n.appDataRuntimeCache,
        l10n.appDataImageCache,
        l10n.appDataDocuments,
        l10n.appDataWebViewCache,
        l10n.settingsAboutLogs,
      ];
      var previous = -1.0;
      for (final label in labels) {
        final finder = find.text(label);
        expect(finder, findsWidgets, reason: label);
        final y = tester.getTopLeft(finder.first).dy;
        expect(y, greaterThan(previous), reason: label);
        previous = y;
      }
      for (final (label, notice) in [
        (l10n.appDataConfiguration, l10n.appDataConfigurationNotice),
        (l10n.appDataRuntimeCache, l10n.appDataRuntimeNotice),
        (l10n.appDataRecovery, l10n.appDataRecoveryNotice),
      ]) {
        await tester.ensureVisible(find.text(label));
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(find.text(notice), findsOneWidget);
        expect(find.text('取消'), findsNothing);
        expect(find.text('确定'), findsOneWidget);
        await tester.tap(find.text('确定'));
        await tester.pumpAndSettle();
      }
      expect(find.textContaining('未发布的修改无法恢复'), findsNothing);
      for (final label in [l10n.creatorLocalDrafts, l10n.appDataPlugins]) {
        await tester.ensureVisible(find.text(label).first);
        await tester.tap(find.text(label).first);
        await tester.pumpAndSettle();
        final dialog = tester.widget<AlertDialog>(find.byType(AlertDialog));
        expect(
          (dialog.content as Text).data!.split('\n'),
          hasLength(2),
          reason: label,
        );
        expect(find.text('确定'), findsOneWidget);
        await tester.tap(find.text('取消'));
        await tester.pumpAndSettle();
      }
      await tester.ensureVisible(find.text(l10n.appDataClearCache));
      await tester.tap(find.text(l10n.appDataClearCache));
      await tester.pumpAndSettle();
      expect(find.text(l10n.appDataClearAllCacheNotice), findsOneWidget);
      await tester.tap(find.text(l10n.cancel));
      await tester.pumpAndSettle();
      debugDefaultTargetPlatformOverride = null;
    },
  );

  testWidgets(
    'one unknown-size cache row clears all environments and reports deferral',
    (tester) async {
      for (final scope in [
        'account:oplus',
        'account:xiaomi',
        'plugin:fixture',
      ]) {
        final profile = await WebViewStorage.open(scope);
        await profile.close();
      }
      platform.profiles.outcome = WebViewProfileDeletionStatus.requiresRestart;
      await tester.runAsync(() async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [applicationHostProvider.overrideWithValue(_Host())],
            child: MaterialApp(
              locale: const Locale('zh'),
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const AppDataPage(),
            ),
          ),
        );
      });
      await _waitFor(tester, find.text('WebView 缓存'));
      expect(find.text('—'), findsOneWidget);
      await tester.ensureVisible(find.text('WebView 缓存'));
      await tester.tap(find.text('WebView 缓存'));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(find.text('确定'));
      });
      await _waitFor(tester, find.text('部分 WebView 缓存将在下次启动时清理'));
      expect(platform.profiles.deletions.toSet(), hasLength(3));
    },
  );
}
