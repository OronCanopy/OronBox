import 'dart:async';

import 'package:cross_file/cross_file.dart';
import 'package:file_picker/file_picker.dart';
import 'package:oronbox/src/features/resources/services/resource_payload_analyzer.dart';

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/app_localizations_delegates.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/features/resources/domain/creator_workspace.dart';
import 'package:oronbox/src/features/resources/pages/creator/creator_extensions_editor.dart';

Future<void> mount(
  WidgetTester tester,
  Map<String, dynamic> value,
  ValueChanged<Map<String, dynamic>> changed, {
  Future<Uint8List?> Function(String)? loadAsset,
}) => tester.pumpWidget(
  ProviderScope(
    child: MaterialApp(
      locale: const Locale('zh'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          child: CreatorExtensionsEditor(
            value: value,
            loadAsset: loadAsset,
            devices: const [
              CreatorDevice(
                id: 'a',
                codename: 'a',
                name: 'Device A',
                astroBoxId: 'a',
              ),
              CreatorDevice(
                id: 'b',
                codename: 'b',
                name: 'Device B',
                astroBoxId: 'b',
              ),
            ],
            resourceKind: CreatorResourceKind.quickApp,
            analyzePayload: ({required bytes, required fileName}) =>
                ResourcePayloadAnalysis(
                  type: LocalDeviceInstallType.app,
                  platform: ResourcePlatform.vela,
                  packageKind: ResourcePackageKind.rawPayload,
                  payload: bytes,
                  evidence: const [],
                ),
            onInvalidPackage: () {},
            onChanged: changed,
            onAsset: (_, _) {},
          ),
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets(
    'late file reads do not overwrite another device and preserve picked names',
    (tester) async {
      final previousPicker = FilePickerPlatform.instance;
      addTearDown(() => FilePickerPlatform.instance = previousPicker);
      final file = _PendingFile('chosen-A.rpk');
      FilePickerPlatform.instance = _Picker(Future.value(file));
      Map<String, dynamic>? saved;
      final trials = {
        'a': {'version': '1', 'file_name': 'downloads/a.rpk'},
        'b': {'version': '2', 'file_name': 'downloads/b.rpk'},
      };
      await mount(tester, {'trialDownloads': trials}, (value) => saved = value);
      await tester.tap(find.byIcon(Icons.add).at(2));
      await tester.pumpAndSettle();
      await tester.tap(find.text('a.rpk'));
      await tester.pump();
      expect(file.readStarted, isTrue);
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Device B').last);
      await tester.pumpAndSettle();
      file.contents.complete(Uint8List.fromList([1, 2, 3]));
      await tester.pumpAndSettle();
      expect(find.text('b.rpk'), findsOneWidget);
      expect(find.text('chosen-A.rpk'), findsNothing);
      await tester.tap(find.text('b.rpk'));
      await tester.pumpAndSettle();
      expect(find.text('chosen-A.rpk'), findsOneWidget);
      await tester.tap(find.text('保存'));
      await tester.pumpAndSettle();
      expect(saved?['trialDownloads']['a'], trials['a']);
      expect(saved?['trialDownloads']['b']['displayName'], 'chosen-A.rpk');
      expect(saved?['trialDownloads']['b']['version'], '2');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('image selection locks sibling preview edits until it finishes', (
    tester,
  ) async {
    final previousPicker = FilePickerPlatform.instance;
    addTearDown(() => FilePickerPlatform.instance = previousPicker);
    final picker = Completer<PlatformFile?>();
    FilePickerPlatform.instance = _Picker(picker.future);
    final bytes = (await tester.runAsync(() async {
      final image = await createTestImage(cache: false);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      return Uint8List.sublistView(data!);
    }))!;
    Map<String, dynamic>? saved;
    await mount(
      tester,
      const {
        'i18n': {
          'en': {
            'name': 'English',
            'preview': ['first.webp', 'second.webp'],
          },
        },
      },
      (value) => saved = value,
      loadAsset: (_) async => bytes,
    );
    await tester.tap(find.text('en'));
    await tester.pumpAndSettle();
    final replace = find.widgetWithText(TextButton, '更换').last;
    await tester.ensureVisible(replace);
    await tester.tap(replace);
    await tester.pump();
    for (final button in tester.widgetList<TextButton>(
      find.widgetWithText(TextButton, '删除'),
    )) {
      expect(button.onPressed, isNull);
    }
    picker.complete(null);
    await tester.pumpAndSettle();
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    expect(saved?['i18n']['en']['preview'], ['first.webp', 'second.webp']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('translation media previews support individual deletion', (
    tester,
  ) async {
    final bytes = (await tester.runAsync(() async {
      final image = await createTestImage(cache: false);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      return Uint8List.sublistView(data!);
    }))!;
    Map<String, dynamic>? saved;
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: CreatorExtensionsEditor(
              value: const {
                'i18n': {
                  'en': {
                    'name': 'English',
                    'preview': ['first.webp', 'second.webp'],
                  },
                },
              },
              devices: const [],
              resourceKind: CreatorResourceKind.quickApp,
              analyzePayload: ({required bytes, required fileName}) => null,
              onInvalidPackage: () {},
              onChanged: (value) => saved = value,
              onAsset: (_, _) {},
              loadAsset: (_) async => bytes,
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('en'));
    await tester.pumpAndSettle();
    final delete = find.widgetWithText(TextButton, '删除').first;
    await tester.ensureVisible(delete);
    await tester.tap(delete);
    await tester.pumpAndSettle();
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    expect(saved?['i18n']['en']['preview'], ['second.webp']);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'changing translation language loads its own fields and preserves other languages',
    (tester) async {
      Map<String, dynamic>? saved;
      await mount(tester, const {
        'i18n': {
          'en': {'name': 'English', 'description': 'English description'},
          'ru': {'name': 'Russian', 'description': 'Russian description'},
        },
      }, (value) => saved = value);
      await tester.tap(find.byIcon(Icons.add).at(1));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField).first).controller?.text,
        'English',
      );
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ru').last);
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField).first).controller?.text,
        'Russian',
      );
      expect(
        tester.widget<TextField>(find.byType(TextField).last).controller?.text,
        'Russian description',
      );
      await tester.tap(find.text('保存'));
      await tester.pumpAndSettle();
      expect(saved?['i18n']['en']['name'], 'English');
      expect(saved?['i18n']['ru']['name'], 'Russian');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('changing trial device reloads file, version, and update notes', (
    tester,
  ) async {
    Map<String, dynamic>? saved;
    final trials = {
      'a': {
        'version': '1',
        'file_name': 'downloads/a.rpk',
        'updatelogs': [
          {'version': '1', 'content': 'A notes'},
        ],
      },
      'b': {
        'version': '2',
        'file_name': 'downloads/b.rpk',
        'updatelogs': [
          {'version': '2', 'content': 'B notes'},
        ],
      },
    };
    await mount(tester, {'trialDownloads': trials}, (value) => saved = value);
    await tester.tap(find.byIcon(Icons.add).at(2));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Device B').last);
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller?.text,
      '2',
    );
    expect(find.text('b.rpk'), findsOneWidget);
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    expect(saved?['trialDownloads'], trials);
    expect(tester.takeException(), isNull);
  });
}

class _Picker extends FilePickerPlatform {
  _Picker(this.result);
  final Future<PlatformFile?> result;
  @override
  Future<PlatformFile?> pickFile({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) => result;
}

final class _PendingFile extends PlatformFile {
  _PendingFile(this.name);
  final contents = Completer<Uint8List>();
  bool readStarted = false;
  @override
  final String name;
  @override
  Uri get uri => Uri.parse('memory:$name');
  @override
  XFile get xFile => XFile.fromData(Uint8List(0), name: name);
  @override
  int? lengthSync() => null;
  @override
  Future<int?> length() async => (await contents.future).length;
  @override
  Future<Uint8List> readAsBytes() {
    readStarted = true;
    return contents.future;
  }

  @override
  Stream<Uint8List> readAsByteStream() async* {
    yield await readAsBytes();
  }
}
