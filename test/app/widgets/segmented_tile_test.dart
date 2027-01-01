import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:segmented_list/segmented_list.dart';

Future<void> _pump(WidgetTester tester, List<AbstractSegmentedTile> tiles) =>
    tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: SegmentedSection(tiles: tiles)),
      ),
    );

BorderRadius _corners(WidgetTester tester, String title) =>
    tester
            .widget<Material>(
              find
                  .ancestor(
                    of: find.text(title),
                    matching: find.byType(Material),
                  )
                  .first,
            )
            .borderRadius!
        as BorderRadius;

void main() {
  testWidgets('inner corners round while a tile is pressed', (tester) async {
    await _pump(tester, [
      SegmentedTile(title: const Text('top'), onPressed: (_) {}),
      SegmentedTile(title: const Text('middle'), onPressed: (_) {}),
      SegmentedTile(title: const Text('static')),
    ]);
    expect(_corners(tester, 'middle').topLeft.x, 4);
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('middle')),
    );
    await tester.pump(kPressTimeout);
    await tester.pump();
    expect(_corners(tester, 'middle'), BorderRadius.circular(16));
    expect(_corners(tester, 'top').bottomLeft.x, 4);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(_corners(tester, 'middle').topLeft.x, 4);

    final still = await tester.startGesture(
      tester.getCenter(find.text('static')),
    );
    await tester.pump(kPressTimeout);
    await tester.pump();
    expect(_corners(tester, 'static').topLeft.x, 4);
    await still.up();
    await tester.pumpAndSettle();
  });

  testWidgets('disabling a pressed tile restores its corners', (tester) async {
    List<AbstractSegmentedTile> tiles(bool enabled) => [
      SegmentedTile(title: const Text('top')),
      SegmentedTile(
        title: const Text('last'),
        enabled: enabled,
        onPressed: (_) {},
      ),
    ];
    await _pump(tester, tiles(true));
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('last')),
    );
    await tester.pump(kPressTimeout);
    await tester.pump();
    expect(_corners(tester, 'last').topLeft.x, 16);
    await _pump(tester, tiles(false));
    await tester.pumpAndSettle();
    expect(_corners(tester, 'last').topLeft.x, 4);
    await gesture.up();
    expect(tester.takeException(), isNull);
  });

  testWidgets('the selected radio tile stays rounded', (tester) async {
    await _pump(tester, [
      for (final value in [1, 2, 3])
        SegmentedTile<int>.radioTile(
          title: Text('$value'),
          radioValue: value,
          groupValue: 2,
          onChanged: (_) {},
        ),
    ]);
    expect(_corners(tester, '2'), BorderRadius.circular(16));
    expect(_corners(tester, '3').topLeft.x, 4);
  });
}
