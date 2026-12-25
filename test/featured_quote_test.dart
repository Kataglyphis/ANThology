import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:anthology/Media/featured_quote.dart';

const List<({String text, String author})> _quotes = [
  (text: '»Eins«', author: 'Ada'),
  (text: '»Zwei«', author: 'Blaise'),
  (text: '»Drei«', author: 'Carl'),
];

final DateTime _day = DateTime(2026, 3, 1);

Future<void> _pump(WidgetTester tester, {required DateTime day}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: FeaturedQuote(quotes: _quotes, day: day),
      ),
    ),
  );
}

String _shown(int index) => _quotes[index].text;

void main() {
  test('the pick is the same all day and moves on the next one', () {
    final int morning = FeaturedQuote.indexFor(DateTime(2026, 3, 1, 0, 1), 149);
    expect(FeaturedQuote.indexFor(DateTime(2026, 3, 1, 23, 59), 149), morning);
    expect(FeaturedQuote.indexFor(DateTime(2026, 3, 2), 149), isNot(morning));
  });

  test('pressing on visits every quote before one repeats', () {
    final Set<int> seen = <int>{
      for (var step = 0; step < 149; step++)
        FeaturedQuote.indexFor(_day, 149, step),
    };
    expect(seen.length, 149);
  });

  testWidgets('shows the day’s quote and another one on request', (
    tester,
  ) async {
    await _pump(tester, day: _day);
    final int first = FeaturedQuote.indexFor(_day, _quotes.length);
    expect(find.text(_shown(first)), findsOneWidget);
    expect(find.text('— ${_quotes[first].author}'), findsOneWidget);
    expect(find.text('Quote of the day'), findsOneWidget);

    await tester.tap(find.byTooltip('Another quote'));
    await tester.pumpAndSettle();
    final int next = FeaturedQuote.indexFor(_day, _quotes.length, 1);
    expect(find.text(_shown(next)), findsOneWidget);
    expect(find.text(_shown(first)), findsNothing);
    expect(find.text('Quote of the day'), findsNothing);
  });

  testWidgets('copies the quote with its author', (tester) async {
    final List<String?> copied = <String?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (MethodCall call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add(
            (call.arguments as Map<dynamic, dynamic>)['text'] as String?,
          );
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await _pump(tester, day: _day);
    await tester.tap(find.byTooltip('Copy the quote'));
    await tester.pump();
    final int first = FeaturedQuote.indexFor(_day, _quotes.length);
    expect(copied, ['${_quotes[first].text} — ${_quotes[first].author}']);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('its buttons are large enough to tap', (tester) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await _pump(tester, day: _day);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('an empty list shows no card', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: FeaturedQuote(quotes: [])),
      ),
    );
    expect(find.byType(Card), findsNothing);
  });
}
