import 'package:oronbox/src/app/widgets/network_img_layer.dart';
import 'package:oronbox/src/features/devices/controllers/device_manager.dart';
import 'package:oronbox/src/features/resources/domain/community_resource.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/app_localizations_delegates.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/features/resources/application/resource_catalog_providers.dart';
import 'package:oronbox/src/features/resources/widgets/resource_recommendations.dart';

void main() {
  for (final count in [1, 12]) {
    testWidgets(
      'recommendations fit content and Continue never requires installing ($count)',
      (tester) async {
        tester.view.physicalSize = const Size(420, 760);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              deviceManagerProvider.overrideWith(_Devices.new),
              communityResourceDetailProvider.overrideWith(
                (ref, key) async => CommunityResourceDetail(
                  ref: key,
                  name: key.id,
                  type: CommunityResourceType.quickApp,
                  paidType: CommunityPaidType.free,
                  authors: const [],
                  supportedDevices: const {},
                  content: const CommunityResourceContent(
                    format: ResourceContentFormat.plainText,
                    value: '',
                  ),
                  files: const [],
                  version: '1.0',
                  iconUrl: Uri.parse('https://example.invalid/icon.png'),
                ),
              ),
            ],
            child: MaterialApp(
              locale: const Locale('zh'),
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: ResourceRecommendations(
                  extensions: {
                    'bundledResources': {
                      'recommended': [
                        for (var i = 0; i < count; i++)
                          {'type': 'resource', 'id': 'recommendation-$i'},
                      ],
                      'required': [
                        {'type': 'resource', 'id': 'requirement'},
                      ],
                    },
                  },
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);
        expect(find.text('此资源的作者配置了需要您同时安装以下资源'), findsOneWidget);
        expect(find.text('强制安装'), findsOneWidget);
        expect(find.byType(SingleChildScrollView), findsOneWidget);
        expect(find.byType(FilledButton), findsOneWidget);
        expect(
          tester.getSize(find.byType(SingleChildScrollView)).height,
          count == 1 ? lessThan(400) : lessThanOrEqualTo(400),
        );
        expect(find.byType(Divider), findsNothing);
        expect(
          tester
              .widgetList<NetworkImgLayer>(find.byType(NetworkImgLayer))
              .every(
                (image) =>
                    image.src == 'https://example.invalid/icon.png' &&
                    image.width == 40 &&
                    image.height == 40,
              ),
          isTrue,
        );
        expect(tester.takeException(), isNull);
        await tester.tap(find.text('继续'));
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsNothing);
      },
    );
  }
}

class _Devices extends LocalDeviceManager {
  @override
  DeviceManagerState build() => const DeviceManagerState();
}
