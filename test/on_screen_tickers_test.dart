import 'package:anthology/Widgets/Scroll/on_screen_tickers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  bool tickersOf(WidgetTester tester, String label) => TickerMode.valuesOf(
    tester.element(find.text(label, skipOffstage: false)),
  ).enabled;

  testWidgets('an item built past the edge pauses until it scrolls in', (
    WidgetTester tester,
  ) async {
    final ScrollController controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            height: 400,
            child: ListView(
              controller: controller,
              children: <Widget>[
                for (int i = 0; i < 12; i++)
                  OnScreenTickers(
                    child: SizedBox(height: 100, child: Text('item $i')),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tickersOf(tester, 'item 0'), isTrue);
    expect(tickersOf(tester, 'item 3'), isTrue);
    // Built, as the list builds 250 px beyond the screen, but not shown.
    expect(tickersOf(tester, 'item 5'), isFalse);

    controller.jumpTo(300);
    await tester.pump();
    expect(tickersOf(tester, 'item 5'), isTrue);
    expect(tickersOf(tester, 'item 3'), isTrue);

    controller.jumpTo(700);
    await tester.pump();
    expect(tickersOf(tester, 'item 5'), isFalse);
  });

  testWidgets('onChanged tells when the child leaves and comes back', (
    WidgetTester tester,
  ) async {
    final ScrollController controller = ScrollController();
    addTearDown(controller.dispose);
    final List<bool> seen = <bool>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            height: 400,
            child: ListView(
              controller: controller,
              children: <Widget>[
                OnScreenTickers(
                  onChanged: seen.add,
                  child: const SizedBox(height: 300, child: Text('canvas')),
                ),
                const SizedBox(height: 1000),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(seen, isEmpty);
    controller.jumpTo(500);
    await tester.pump();
    controller.jumpTo(0);
    await tester.pump();
    expect(seen, <bool>[false, true]);
  });

  testWidgets('without a scrollable the child runs as usual', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: OnScreenTickers(child: Text('alone'))),
    );
    await tester.pump();
    expect(tickersOf(tester, 'alone'), isTrue);
  });
}
