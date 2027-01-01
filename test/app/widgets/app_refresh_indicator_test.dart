import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/widgets/app_refresh_indicator.dart';

void main() {
  late int refreshes;
  late Completer<void> pending;
  late GlobalKey<RefreshIndicatorState> refreshKey;

  setUp(() {
    refreshes = 0;
    refreshKey = GlobalKey<RefreshIndicatorState>();
  });

  Future<void> pumpList(WidgetTester tester) {
    pending = Completer<void>();
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppRefreshIndicator(
            refreshKey: refreshKey,
            onRefresh: () {
              refreshes++;
              return pending.future;
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [SizedBox(height: 80, child: Text('Row'))],
            ),
          ),
        ),
      ),
    );
  }

  final indicator = find.byType(LoadingIndicator);

  testWidgets('a full pull refreshes and shows progress until it is done', (
    tester,
  ) async {
    await pumpList(tester);
    expect(indicator, findsNothing);

    await tester.fling(find.text('Row'), const Offset(0, 400), 1000);
    // Scroll settling, then the snap animation, run on separate frames.
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(refreshes, 1);
    expect(indicator, findsOneWidget);

    pending.complete();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(indicator, findsNothing);
  });

  testWidgets('letting go of a short pull does not refresh', (tester) async {
    await pumpList(tester);
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Row')),
    );
    await gesture.moveBy(const Offset(0, 30));
    await gesture.moveBy(const Offset(0, 30));
    await tester.pump();
    expect(indicator, findsOneWidget);

    await gesture.up();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(refreshes, 0);
    expect(indicator, findsNothing);

    // The next pull starts over instead of resuming the abandoned one.
    final next = await tester.startGesture(tester.getCenter(find.text('Row')));
    await next.moveBy(const Offset(0, 30));
    await next.moveBy(const Offset(0, 10));
    await tester.pump();
    expect(tester.widget<LoadingIndicator>(indicator).value, lessThan(0.5));
    await next.up();
    await tester.pumpAndSettle();
  });

  testWidgets('a refresh can be started from the key', (tester) async {
    await pumpList(tester);
    unawaited(refreshKey.currentState!.show());
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(refreshes, 1);
    expect(indicator, findsOneWidget);
    pending.complete();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  });
}
