import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/app_localizations_delegates.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/commands/command_protocol.dart';
import 'package:oronbox/src/features/resources/pages/creator/creator_overview_page.dart';
import 'package:oronbox/src/features/resources/pages/creator/creator_review_list_page.dart';
import 'package:oronbox/src/host/application_host_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:oronbox/src/core/services/shared_prefs_service.dart';

class _Host implements OronBoxCommandBus {
  final overview = Completer<CommandResult>();

  @override
  Stream<CommandEvent> get events => const Stream.empty();

  @override
  Future<CommandResult> execute(OronBoxCommand command) async =>
      switch (command.method) {
        'creator.overview' => overview.future,
        'creator.reviews' => CommandResult.success({'items': []}),
        'creator.list' => CommandResult.success({'resources': []}),
        _ => CommandResult.success(<String, Object?>{}),
      };

  @override
  Future<void> close() async {}
}

void main() {
  testWidgets(
    'overview and reviews align their filters and use a centered initial loader',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      await SharedPrefsService.instance.init();
      final host = _Host();
      final tab = ValueNotifier<Widget>(const CreatorOverviewPage());
      addTearDown(tab.dispose);
      tester.view.physicalSize = const Size(360, 690);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [applicationHostProvider.overrideWithValue(host)],
          child: MaterialApp(
            locale: const Locale('zh'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              appBar: AppBar(title: const Text('创作者中心')),
              body: ValueListenableBuilder(
                valueListenable: tab,
                builder: (_, child, _) => child,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(LinearProgressIndicator), findsNothing);
      final loading = find.byType(CircularProgressIndicator);
      expect(loading, findsOneWidget);
      expect(tester.getCenter(loading).dx, 180);
      host.overview.complete(
        CommandResult.success({
          'overview': {'todayDownloads': 34, 'weekDownloads': 35},
          'topDownloads': {
            'topResource': {'name': 'Sample'},
          },
          'distributionsAccessible': true,
          'distributions': {
            'resources': [
              {'name': 'Sample', 'downloads': 2, 'percentage': 100},
            ],
          },
        }),
      );
      await tester.pumpAndSettle();
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(find.byType(DropdownButton<String>), findsNothing);
      final overviewStart = tester.getTopLeft(find.byType(FilterChip).first);
      tab.value = const CreatorReviewListPage(embedded: true);
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.byType(FilterChip).first), overviewStart);
      expect(find.text('暂无审核'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
