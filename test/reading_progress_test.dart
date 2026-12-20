import 'package:anthology/Widgets/Scroll/reading_progress.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _host(int rows) => MaterialApp(
  home: Scaffold(
    body: ReadingProgress(
      child: ListView(
        children: <Widget>[
          for (int i = 0; i < rows; i++)
            SizedBox(height: 100, child: Text('$i')),
        ],
      ),
    ),
  ),
);

double? _fill(WidgetTester tester) {
  final Finder bar = find.byWidgetPredicate(
    (Widget w) => w is Transform && w.child is ColoredBox,
  );
  if (bar.evaluate().isEmpty) return null;
  return tester.widget<Transform>(bar.first).transform.storage[0];
}

void main() {
  testWidgets('a long page fills the bar as the reader goes down', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_host(40));
    await tester.pump();
    expect(_fill(tester), 0);

    final double max = 40 * 100 - 600;
    await tester.drag(find.byType(ListView), Offset(0, -max / 2));
    await tester.pumpAndSettle();
    expect(_fill(tester), closeTo(0.5, 0.05));

    await tester.drag(find.byType(ListView), const Offset(0, -10000));
    await tester.pumpAndSettle();
    expect(_fill(tester), 1);
  });

  testWidgets('a page shorter than a screen and a half shows no bar', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_host(8));
    await tester.pump();
    expect(_fill(tester), isNull);
  });
}
